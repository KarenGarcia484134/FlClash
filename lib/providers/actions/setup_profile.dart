import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/custom_profile_issues.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// A recipe and what the Core read it to make; [digest] is null when the
/// preview was refused, which the apply then reports.
typedef BuiltProfile = ({Recipe recipe, String? digest, ConfigCounts counts});

class SetupProfileBuilder {
  SetupProfileBuilder(this._readRef, this._core);

  final Ref Function() _readRef;
  final CoreController Function() _core;
  Future<void> _sourceWrite = Future.value();

  Ref get _ref => _readRef();

  Future<BuiltProfile> build({
    required SetupState setupState,
    required ConfigInputs inputs,
  }) async {
    final recipe = await recipeOf(setupState: setupState, inputs: inputs);
    final ProfilePreview preview;
    try {
      preview = await _core().previewProfile(recipe);
    } on CoreMethodException catch (error) {
      if (error.kind != 'rejected') rethrow;
      return (recipe: recipe, digest: null, counts: noConfigCounts);
    }
    return (
      recipe: recipe,
      digest: preview.digest,
      counts: (
        groups: preview.proxyGroups.length,
        proxies: preview.proxies.length,
        rules: preview.rules,
      ),
    );
  }

  Future<Recipe> recipeOf({
    required SetupState setupState,
    required ConfigInputs inputs,
  }) async {
    final profileId = setupState.profileId;
    final type = setupState.profileType;
    final isCustom = profileId == null || type == ProfileType.custom;
    final source = !isCustom
        ? await sourceRecipeOf(
            profileId: profileId,
            type: type,
            trustInbounds: setupState.trustInbounds,
            scriptId:
                setupState.script?.id ??
                _ref.read(profileProvider(profileId))?.scriptId,
          )
        : Recipe(source: await _writeSource(setupState));
    final developerBuild = _ref.read(isDeveloperBuildProvider);
    final tailscale = await inputs.tailscale.withDefaultHostname(
      () => _ref.read(tailnetDefaultHostnameProvider.future),
    );
    final context = await _inspectForkContext(
      source: source,
      setupState: setupState,
      inputs: inputs,
      isCustom: isCustom,
      developerBuild: developerBuild,
      tailscale: tailscale,
    );
    return source.withPatch(
      recipePatchOf(
        PatchInputs(
          patchConfig: inputs.patchConfig,
          overrides: setupState.overrides,
          bypassPrivateRoute: inputs.bypassPrivateRoute,
          appendSystemDns: inputs.appendSystemDns,
          addedRules: setupState.addedRules,
          customRoutings: setupState.customRoutings,
          dialerProxies: setupState.dialerProxies,
          listeners: setupState.listeners,
          safeMode: developerBuild,
          dialerGraph: context.dialerGraph,
          listenerContext: context.listenerContext,
          sourceListeners: context.sourceListeners,
          ruleProviders: context.ruleProviders,
          defaultUA: globalState.packageInfo.ua,
          authentication: inputs.authentication.credentials,
          exitTargets: setupState.exitTargets,
          mitmModules: setupState.mitmModules,
          tailscale: tailscale,
        ),
      ),
      hostEffects: !developerBuild,
    );
  }

  Future<
    ({
      DialerGraph? dialerGraph,
      ListenerContext? listenerContext,
      List<Object?>? sourceListeners,
      Set<String>? ruleProviders,
    })
  >
  _inspectForkContext({
    required Recipe source,
    required SetupState setupState,
    required ConfigInputs inputs,
    required bool isCustom,
    required bool developerBuild,
    required Tailscale tailscale,
  }) async {
    final hasDialers = setupState.dialerProxies.isNotEmpty;
    final hasListeners =
        !developerBuild &&
        setupState.listeners.enable &&
        setupState.listeners.items.isNotEmpty;
    final hasRuleSetRouting = setupState.customRoutings.any(
      (routing) =>
          routing.enabled &&
          routing.conditions.any(
            (condition) => condition.ruleAction == RuleAction.RULE_SET,
          ),
    );
    if (!hasDialers && !hasListeners && !hasRuleSetRouting) {
      return (
        dialerGraph: null,
        listenerContext: null,
        sourceListeners: null,
        ruleProviders: null,
      );
    }
    final appPorts = appInboundPorts(inputs.patchConfig);
    final extraOutbounds = {if (tailscale.enable) tailscaleOutbound};
    final linux = Platform.isLinux;
    if (isCustom) {
      return _customForkContext(
        setupState: setupState,
        appPorts: appPorts,
        extraOutbounds: extraOutbounds,
        linux: linux,
        hasDialers: hasDialers,
        hasListeners: hasListeners,
        hasRuleSetRouting: hasRuleSetRouting,
      );
    }
    final previewRecipe = source.withPatch(
      recipePatchOf(
        PatchInputs(
          patchConfig: inputs.patchConfig,
          overrides: setupState.overrides,
          bypassPrivateRoute: inputs.bypassPrivateRoute,
          appendSystemDns: inputs.appendSystemDns,
          addedRules: setupState.addedRules,
          safeMode: developerBuild,
          defaultUA: globalState.packageInfo.ua,
          authentication: inputs.authentication.credentials,
          exitTargets: setupState.exitTargets,
          mitmModules: setupState.mitmModules,
          tailscale: tailscale,
        ),
      ),
      hostEffects: false,
    );
    return _profileForkContext(
      source: previewRecipe,
      appPorts: appPorts,
      extraOutbounds: extraOutbounds,
      linux: linux,
      hasDialers: hasDialers,
      hasListeners: hasListeners,
      hasRuleSetRouting: hasRuleSetRouting,
    );
  }

  ({
    DialerGraph? dialerGraph,
    ListenerContext? listenerContext,
    List<Object?>? sourceListeners,
    Set<String>? ruleProviders,
  })
  _customForkContext({
    required SetupState setupState,
    required Set<int> appPorts,
    required Set<String> extraOutbounds,
    required bool linux,
    required bool hasDialers,
    required bool hasListeners,
    required bool hasRuleSetRouting,
  }) {
    final raw = {
      'proxies': appProxiesPayload(
        setupState.appProxies,
        dialers: setupState.proxyDialers,
        groups: setupState.proxyGroups,
      ),
      'proxy-groups': [
        for (final group in setupState.proxyGroups) group.definition,
      ],
    };
    return (
      dialerGraph: hasDialers ? DialerGraph.fromConfig(raw) : null,
      listenerContext: hasListeners
          ? ListenerContext.fromConfig(
              raw,
              appPorts: appPorts,
              extraOutbounds: extraOutbounds,
              linux: linux,
            )
          : null,
      sourceListeners: null,
      ruleProviders: hasRuleSetRouting
          ? {for (final provider in setupState.clashProviders) provider.label}
          : null,
    );
  }

  Future<
    ({
      DialerGraph? dialerGraph,
      ListenerContext? listenerContext,
      List<Object?>? sourceListeners,
      Set<String>? ruleProviders,
    })
  >
  _profileForkContext({
    required Recipe source,
    required Set<int> appPorts,
    required Set<String> extraOutbounds,
    required bool linux,
    required bool hasDialers,
    required bool hasListeners,
    required bool hasRuleSetRouting,
  }) async {
    final needsDocument =
        hasDialers || hasRuleSetRouting || (hasListeners && source.inbounds);
    final ProfilePreview preview;
    try {
      preview = await _core().previewProfile(source, document: needsDocument);
    } on CoreMethodException catch (error) {
      if (error.kind != 'rejected') rethrow;
      return (
        dialerGraph: hasDialers ? const DialerGraph() : null,
        listenerContext: hasListeners
            ? ListenerContext(
                appPorts: appPorts,
                outbounds: extraOutbounds,
                linux: linux,
              )
            : null,
        sourceListeners: null,
        ruleProviders: hasRuleSetRouting ? const <String>{} : null,
      );
    }
    if (preview.document case final document? when needsDocument) {
      final inspected = await inspectSourceDocumentTask(document);
      return (
        dialerGraph: hasDialers ? inspected.dialerGraph : null,
        listenerContext: hasListeners
            ? ListenerContext(
                appPorts: appPorts,
                outbounds: {
                  ...inspected.dialerGraph.proxies,
                  ...inspected.dialerGraph.groups.keys,
                  ...extraOutbounds,
                },
                subRules: inspected.subRules,
                linux: linux,
              )
            : null,
        sourceListeners: hasListeners && source.inbounds
            ? inspected.listeners
            : null,
        ruleProviders: hasRuleSetRouting ? inspected.ruleProviders : null,
      );
    }
    final fallbackGraph = DialerGraph(
      proxies: {for (final item in preview.proxies) item.name},
      groups: {for (final item in preview.proxyGroups) item.name: const []},
      existing: {
        for (final item in preview.proxies)
          if (item.dialerProxy case final via? when via.isNotEmpty)
            item.name: via,
      },
    );
    return (
      dialerGraph: hasDialers ? fallbackGraph : null,
      listenerContext: hasListeners
          ? ListenerContext(
              appPorts: appPorts,
              outbounds: {
                ...fallbackGraph.proxies,
                ...fallbackGraph.groups.keys,
                ...extraOutbounds,
              },
              subRules: preview.subRules.toSet(),
              linux: linux,
            )
          : null,
      sourceListeners: null,
      ruleProviders: hasRuleSetRouting ? const <String>{} : null,
    );
  }

  /// A custom profile's proxies, groups and rules, or nothing without a
  /// profile, as the trusted source of its recipe.
  Future<String> _writeSource(SetupState setupState) async {
    final path = await appPath.getProfileSourcePath(
      setupState.profileId?.toString() ?? emptySourceName,
    );
    final injected = await _resolveInjectedProviders(setupState);
    final text = await encodeYamlTask({
      'proxies': appProxiesPayload(
        setupState.appProxies,
        dialers: setupState.proxyDialers,
        groups: setupState.proxyGroups,
      ),
      if (setupState.proxyGroups.isNotEmpty)
        'proxy-groups': [
          for (final group in setupState.proxyGroups) group.definition,
        ],
      'rules': [for (final rule in setupState.rules) rule.rawValue],
      if (injected.proxies.isNotEmpty) 'proxy-providers': injected.proxies,
      if (injected.rules.isNotEmpty) 'rule-providers': injected.rules,
    });
    final write = _sourceWrite.then((_) async {
      final file = File(path);
      if (await file.exists() && await file.readAsString() == text) {
        return;
      }
      await file.writeAsStringAtomically(text);
    });
    _sourceWrite = write.then((_) {}, onError: (_) {});
    await write;
    return path;
  }

  /// Only what the custom profile actually references is injected, so an
  /// app-level provider costs nothing in the profiles that never name it.
  Future<({Map<String, dynamic> proxies, Map<String, dynamic> rules})>
  _resolveInjectedProviders(SetupState setupState) async {
    final usedProxyProviders = <String>{
      for (final proxyGroup in setupState.proxyGroups) ...?proxyGroup.use,
    };
    final usedRuleProviders = <String>{
      for (final rule in setupState.rules) ...rule.ruleSets,
      for (final routing in setupState.customRoutings)
        if (routing.enabled)
          for (final condition in routing.conditions)
            if (condition.ruleAction == RuleAction.RULE_SET)
              ...condition.cleanValues,
      if (setupState.profileType == ProfileType.custom)
        ...setupState.overrides.ruleSets,
    };
    if (usedProxyProviders.isEmpty && usedRuleProviders.isEmpty) {
      return (
        proxies: const <String, dynamic>{},
        rules: const <String, dynamic>{},
      );
    }
    final options = setupState.overrides.proxyProviders;
    final proxies = <String, dynamic>{};
    for (final entry in setupState.profileProviders.entries) {
      if (!usedProxyProviders.contains(entry.key)) {
        continue;
      }
      proxies[entry.key] = {
        'type': 'file',
        'path': await appPath.getProfilePath(entry.value.toString()),
        ...?options[entry.key]?.definition,
      };
    }
    final clashProvidersAction = _ref.read(
      clashProvidersActionProvider.notifier,
    );
    final ruleProviders = <String, dynamic>{};
    for (final provider in setupState.clashProviders) {
      if (!usedRuleProviders.contains(provider.label)) {
        continue;
      }
      final prepared = await clashProvidersAction.prepare(provider);
      ruleProviders[prepared.label] = prepared.definition(await prepared.path);
    }
    return (proxies: proxies, rules: ruleProviders);
  }
}
