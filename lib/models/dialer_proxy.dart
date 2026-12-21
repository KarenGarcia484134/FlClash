import 'package:fl_clash/enum/enum.dart';

const dialerProxyDirect = 'DIRECT';

enum DialerProxyIssue { missingNode, missingTarget, cycle }

class DialerGraph {
  const DialerGraph({
    this.proxies = const {},
    this.groups = const {},
    this.existing = const {},
  });

  final Set<String> proxies;
  final Map<String, List<String>> groups;
  final Map<String, String> existing;

  factory DialerGraph.fromConfig(Map<dynamic, dynamic> config) {
    final proxies = <String>{};
    final existing = <String, String>{};
    final rawProxies = config['proxies'];
    if (rawProxies is List) {
      for (final item in rawProxies) {
        if (item is Map && item['name'] is String) {
          final name = item['name'] as String;
          proxies.add(name);
          final via = item['dialer-proxy'] ?? item['dialer_proxy'];
          if (via is String && via.isNotEmpty) {
            existing[name] = via;
          }
        }
      }
    }
    final groups = <String, List<String>>{};
    final rawGroups = config['proxy-groups'];
    if (rawGroups is List) {
      for (final item in rawGroups) {
        if (item is Map && item['name'] is String) {
          groups[item['name'] as String] = [
            if (item['proxies'] case final List members)
              ...members.whereType<String>(),
          ];
        }
      }
    }
    return DialerGraph(proxies: proxies, groups: groups, existing: existing);
  }

  DialerGraph withProxy(String? name, {String? dialerProxy}) {
    if (name == null) {
      return this;
    }
    final via = dialerProxy?.trim() ?? '';
    final nextProxies = proxies.contains(name) ? proxies : {...proxies, name};
    final nextExisting = via.isEmpty ? existing : {...existing, name: via};
    if (identical(nextProxies, proxies) && identical(nextExisting, existing)) {
      return this;
    }
    return DialerGraph(
      proxies: nextProxies,
      groups: groups,
      existing: nextExisting,
    );
  }

  bool hasTarget(String name) =>
      proxies.contains(name) || groups.containsKey(name);
}

/// Whether routing [node] through [target] would make a node dial through
/// itself, directly, through another node's dialer-proxy, or through a group
/// that can pick it. [dialers] is the dialer-proxy every node ends up with.
bool dialerProxyCreatesCycle(
  DialerGraph graph,
  Map<String, String> dialers,
  String node,
  String target,
) {
  final visited = <String>{};
  final pending = [target];
  while (pending.isNotEmpty) {
    final name = pending.removeLast();
    if (name == node) {
      return true;
    }
    if (!visited.add(name)) {
      continue;
    }
    if (graph.groups[name] case final members?) {
      pending.addAll(members);
    }
    if (dialers[name] case final via?) {
      pending.add(via);
    }
  }
  return false;
}

Map<String, String> effectiveDialers(
  DialerGraph graph,
  Map<String, String> settings,
) => {...graph.existing, ...settings};

DialerProxyIssue? dialerProxyIssue(
  DialerGraph graph,
  Map<String, String> settings,
  String node,
) {
  final target = settings[node];
  if (target == null) {
    return null;
  }
  if (!graph.proxies.contains(node)) {
    return DialerProxyIssue.missingNode;
  }
  if (target == dialerProxyDirect) {
    return null;
  }
  if (!graph.hasTarget(target)) {
    return DialerProxyIssue.missingTarget;
  }
  final others = effectiveDialers(graph, settings)
    ..remove(node)
    ..removeWhere((_, via) => via == dialerProxyDirect);
  if (dialerProxyCreatesCycle(graph, others, node, target)) {
    return DialerProxyIssue.cycle;
  }
  return null;
}

/// Resolves which dialer-proxy settings apply over [graph], skipping any whose
/// node or target is gone or that would loop.
({Map<String, String> applied, Map<String, DialerProxyIssue> skipped})
resolveDialerProxies(
  DialerGraph graph,
  Map<String, String> settings, {
  Map<String, String?> extraTargets = const {},
}) {
  if (settings.isEmpty) {
    return (applied: const {}, skipped: const {});
  }
  var resolvedGraph = graph;
  for (final MapEntry(key: name, value: via) in extraTargets.entries) {
    resolvedGraph = resolvedGraph.withProxy(name, dialerProxy: via);
  }
  final skipped = <String, DialerProxyIssue>{};
  final applied = <String, String>{};
  for (final MapEntry(key: node, value: target) in settings.entries) {
    if (target != dialerProxyDirect) {
      continue;
    }
    if (!resolvedGraph.proxies.contains(node)) {
      skipped[node] = DialerProxyIssue.missingNode;
      continue;
    }
    applied[node] = target;
  }
  final pending = <MapEntry<String, String>>[];
  for (final entry in settings.entries) {
    if (entry.value != dialerProxyDirect) {
      pending.add(entry);
    }
  }
  while (pending.isNotEmpty) {
    final deferred = <MapEntry<String, String>>[];
    var progressed = false;
    for (final entry in pending) {
      final issue = dialerProxyIssue(resolvedGraph, {
        ...applied,
        entry.key: entry.value,
      }, entry.key);
      if (issue == null) {
        applied[entry.key] = entry.value;
        progressed = true;
      } else if (issue == DialerProxyIssue.cycle) {
        deferred.add(entry);
      } else {
        skipped[entry.key] = issue;
      }
    }
    if (!progressed) {
      for (final entry in deferred) {
        skipped[entry.key] = DialerProxyIssue.cycle;
      }
      break;
    }
    pending
      ..clear()
      ..addAll(deferred);
  }
  return (applied: applied, skipped: skipped);
}

/// Writes the user's dialer-proxy settings into the nodes of [rawConfig],
/// skipping any whose node or target is gone or that would loop. Returns the
/// skipped nodes.
Map<String, DialerProxyIssue> injectDialerProxies(
  Map<dynamic, dynamic> rawConfig,
  Map<String, String> settings, {
  Map<String, String?> extraTargets = const {},
}) {
  if (settings.isEmpty) {
    return const {};
  }
  final (:applied, :skipped) = resolveDialerProxies(
    DialerGraph.fromConfig(rawConfig),
    settings,
    extraTargets: extraTargets,
  );
  final proxies = rawConfig['proxies'];
  if (proxies is List) {
    rawConfig['proxies'] = [
      for (final item in proxies)
        switch (item is Map ? applied[item['name']] : null) {
          dialerProxyDirect => {...item as Map}..remove('dialer-proxy'),
          final String via => {...item as Map, 'dialer-proxy': via},
          _ => item,
        },
    ];
  }
  return skipped;
}

bool isDialerTargetCandidate(String name, String node) =>
    name != node && !RuleTarget.ruleTargets.contains(name);
