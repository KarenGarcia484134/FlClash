import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/node_info.dart';
import 'package:fl_clash/features/features.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/dkly_ip.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/udp_probe.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

/// Reads the current profile's config, null when the Core cannot give it.
typedef NodeConfigLoader = Future<Map<String, dynamic>?> Function();

Future<void> showNodeInfo(
  BuildContext context,
  Proxy proxy, {
  String? testUrl,
}) {
  return showSheet<void>(
    context: context,
    builder: (sheetContext) => Scaffold(
      title: sheetContext.appLocalizations.nodeInfoTitle,
      body: NodeInfoView(proxy: proxy, testUrl: testUrl),
    ),
  );
}

class NodeInfoView extends ConsumerStatefulWidget {
  const NodeInfoView({
    super.key,
    required this.proxy,
    this.testUrl,
    this.loadConfig,
  });

  final Proxy proxy;
  final String? testUrl;
  final NodeConfigLoader? loadConfig;

  @override
  ConsumerState<NodeInfoView> createState() => _NodeInfoViewState();
}

typedef _ResolvedNode = ({
  Map<String, Object?> node,
  List<NodeField> fields,
  String yaml,
  String json,
});

class _NodeInfoViewState extends ConsumerState<NodeInfoView> {
  late final Future<_ResolvedNode?> _resolved = _loadResolvedNode().catchError(
    (_) => null,
  );

  Future<_ResolvedNode?> _loadResolvedNode() async {
    final Map<String, Object?>? node;
    if (widget.loadConfig case final loadConfig?) {
      final config = await loadConfig();
      node = findNodeConfig(config, widget.proxy.name);
    } else if (ref.read(groupsProvider).getGroup(widget.proxy.name) != null) {
      return null;
    } else {
      final raw = await ref
          .read(coreHandlerProvider)
          .getProxyDefinition(widget.proxy.name);
      node = raw == null ? null : Map<String, Object?>.from(raw);
    }
    if (node == null) {
      return null;
    }
    return (
      node: node,
      fields: nodeFields(node),
      yaml: nodeConfigYaml(node),
      json: nodeConfigJson(node),
    );
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      dialogs.showBanner(context.appLocalizations.copySuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final proxy = widget.proxy;
    final groups = ref.watch(groupsProvider);
    final group = groups.getGroup(proxy.name);
    final memberOf = [
      for (final item in groups)
        if (item.all.any((member) => member.name == proxy.name)) item.name,
    ];
    final delay = ref.watch(
      delayProvider(proxyName: proxy.name, testUrl: widget.testUrl),
    );
    final delayText = switch (delay) {
      null => '-',
      final value when value < 0 => delayFailureText(value, appLocalizations),
      final value => '$value ms',
    };
    final isRunning = ref.watch(isStartProvider);
    final showOutboundIp =
        group == null &&
        isRunning &&
        ref.watch(appSettingProvider.select((state) => state.isDklyIpActive));
    final showUdpProbe = group == null && (!proxy.udp || isRunning);
    return FutureBuilder(
      future: _resolved,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final resolved = group == null ? snapshot.data : null;
        return AppBarClearance(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ).copyWith(bottom: 20 + context.bottomInset),
            children: [
              generateSection(
                title: appLocalizations.basicInfo,
                items: [
                  DetailRow.text(
                    title: appLocalizations.name,
                    value: proxy.name,
                    copyable: true,
                  ),
                  DetailRow.text(
                    title: appLocalizations.proxyType,
                    value: group?.type.name ?? proxy.type,
                  ),
                  if (group != null)
                    DetailRow.text(
                      title: appLocalizations.currentSelection,
                      value: group.now?.takeFirstValid([]) ?? '-',
                    ),
                  DetailRow.text(
                    title: appLocalizations.delay,
                    value: delayText,
                  ),
                  if (showUdpProbe) _NodeUdpRow(proxy: proxy),
                  if (showOutboundIp) _NodeOutboundIpRow(proxyName: proxy.name),
                  if (memberOf.isNotEmpty)
                    DetailRow.text(
                      title: appLocalizations.belongsToGroups,
                      value: memberOf.join(', '),
                    ),
                ],
              ),
              if (group != null)
                generateSection(
                  title: appLocalizations.groupMembers(group.all.length),
                  items: [
                    for (final member in group.all)
                      DetailRow(
                        key: ValueKey('node-member-${member.name}'),
                        title: member.name,
                        copyText: member.name,
                        value: Text(
                          member.name == group.now
                              ? '✓ ${member.type}'
                              : member.type,
                        ),
                      ),
                  ],
                )
              else if (loading)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(appLocalizations.loading)),
                )
              else if (resolved == null)
                Padding(
                  key: const ValueKey('node-config-missing'),
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    appLocalizations.nodeConfigMissing,
                    style: AppTextStyle.footnote.of(context).toLight,
                  ),
                )
              else ...[
                generateSection(
                  title: appLocalizations.nodeConfig,
                  items: [
                    for (final field in resolved.fields)
                      field.secret
                          ? _SecretRow(
                              key: ValueKey('node-field-${field.path}'),
                              field: field,
                              onCopy: _copy,
                            )
                          : DetailRow.text(
                              key: ValueKey('node-field-${field.path}'),
                              title: field.path,
                              value: field.value,
                              copyable: true,
                            ),
                  ],
                ),
                generateSection(
                  items: [
                    DetailRow(
                      key: const ValueKey('node-copy-yaml'),
                      title: appLocalizations.copyAsYaml,
                      value: const GlyphIcon(AppGlyphs.copy),
                      copyText: resolved.yaml,
                    ),
                    DetailRow(
                      key: const ValueKey('node-copy-json'),
                      title: appLocalizations.copyAsJson,
                      value: const GlyphIcon(AppGlyphs.copy),
                      copyText: resolved.json,
                    ),
                  ],
                  footer: appLocalizations.nodeConfigCopyTip,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SecretRow extends StatefulWidget {
  const _SecretRow({super.key, required this.field, required this.onCopy});

  final NodeField field;
  final Future<void> Function(String text) onCopy;

  @override
  State<_SecretRow> createState() => _SecretRowState();
}

class _SecretRowState extends State<_SecretRow> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final field = widget.field;
    return DetailRow(
      title: field.path,
      value: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: GestureDetector(
              onTap: () => setState(() => _revealed = !_revealed),
              child: Text(
                _revealed ? field.value : maskSecret(field.value),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          IconButton(
            tooltip: _revealed
                ? appLocalizations.hideSecret
                : appLocalizations.revealSecret,
            onPressed: () => setState(() => _revealed = !_revealed),
            icon: GlyphIcon(
              _revealed ? AppGlyphs.eyeOff : AppGlyphs.eye,
              size: 18,
            ),
          ),
          IconButton(
            tooltip: appLocalizations.copy,
            onPressed: () => widget.onCopy(field.value),
            icon: const GlyphIcon(AppGlyphs.copy, size: 18),
          ),
        ],
      ),
    );
  }
}

class _NodeOutboundIpRow extends ConsumerWidget {
  const _NodeOutboundIpRow({required this.proxyName});

  final String proxyName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final entry = ref.watch(
      outboundIpProbeProvider.select((state) => state.entryOf(proxyName)),
    );
    final info = entry.value;
    final probing = entry.phase == ProbePhase.probing;
    final dklyState = info != null
        ? ref.watch(dklyIpInfoProvider(info.ip))
        : null;
    final dkly = dklyState == null || dklyState.hasError
        ? null
        : dklyState.value;
    if (info != null) {
      final summary = dkly == null
          ? null
          : dklySecuritySummaryTag(context, dkly);
      final flag =
          dkly?.countryEmoji ??
          (info.countryCode.isEmpty ? null : info.countryCode.countryFlagEmoji);
      return DecorationListItem(
        title: Text(appLocalizations.outboundIp),
        onPressed: () => showIpQualitySheet(context, ip: info.ip),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (flag != null && flag.isNotEmpty)
              Text(
                flag,
                style: context.listValueStyle.copyWith(
                  fontFamily: FontFamily.twEmoji.value,
                ),
              ),
            Flexible(
              child: IpQualityText(
                ip: info.ip,
                style: context.listValueStyle.toTabular,
              ),
            ),
            if (summary != null)
              DklyBadge(
                label: summary.label,
                tone: summary.tone,
                dot: true,
                compact: true,
              ),
          ],
        ),
      );
    }
    return DecorationListItem(
      title: Text(appLocalizations.outboundIp),
      onPressed: probing
          ? null
          : () =>
                ref.read(outboundIpProbeProvider.notifier).refresh([proxyName]),
      trailing: probing
          ? const ActivityIndicator(size: 16)
          : Text(
              entry.phase == ProbePhase.failed
                  ? appLocalizations.retry
                  : appLocalizations.dklyIpCheckOutbound,
              style: context.listValueStyle.copyWith(
                color: context.colorScheme.primary,
              ),
            ),
    );
  }
}

class _NodeUdpRow extends ConsumerWidget {
  const _NodeUdpRow({required this.proxy});

  final Proxy proxy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    if (!proxy.udp) {
      return DetailRow.text(
        key: const ValueKey('node-udp-row'),
        title: 'UDP',
        value: appLocalizations.udpProbeDisabled,
      );
    }
    final entry = ref.watch(
      udpProbeProvider.select((state) => state[proxy.name]),
    );
    final probing = entry?.isProbing == true;
    final result = entry?.result;
    final onCheck = probing
        ? null
        : () => ref.read(udpProbeProvider.notifier).check(proxy.name);

    if (probing) {
      return const DecorationListItem(
        key: ValueKey('node-udp-row'),
        title: Text('UDP'),
        trailing: ActivityIndicator(size: 16),
      );
    }

    if (result == null) {
      return DecorationListItem(
        key: const ValueKey('node-udp-row'),
        title: const Text('UDP'),
        onPressed: onCheck,
        trailing: Text(
          appLocalizations.udpProbeCheck,
          style: context.listValueStyle.copyWith(color: colorScheme.primary),
        ),
      );
    }

    final (label, color) = switch (result.status) {
      'supported' => switch (result.natType) {
        'full-cone' => (appLocalizations.udpNatFullCone, colorScheme.success),
        'restricted-cone' => (
          appLocalizations.udpNatRestrictedCone,
          colorScheme.success,
        ),
        'port-restricted-cone' => (
          appLocalizations.udpNatPortRestrictedCone,
          colorScheme.success,
        ),
        'symmetric' => (appLocalizations.udpNatSymmetric, colorScheme.warning),
        _ => (appLocalizations.udpProbeSupported, colorScheme.success),
      },
      'disabled' => (
        appLocalizations.udpProbeDisabled,
        colorScheme.onSurfaceVariant,
      ),
      'timeout' => (appLocalizations.udpProbeTimeout, colorScheme.error),
      _ => (appLocalizations.udpProbeUnavailable, colorScheme.error),
    };

    final showDelay = result.status == 'supported' && result.delay > 0;
    final statusValue = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.listValueStyle.copyWith(color: color),
          ),
        ),
        if (showDelay)
          Text(
            '${result.delay} ms',
            style: context.listValueStyle.toTabular.copyWith(
              color: colorScheme.delayColor(result.delay),
            ),
          ),
      ],
    );

    if (result.status != 'supported') {
      return DecorationListItem(
        key: const ValueKey('node-udp-row'),
        title: const Text('UDP'),
        onPressed: result.status == 'disabled' ? null : onCheck,
        trailing: statusValue,
      );
    }

    return DecorationListItem(
      key: const ValueKey('node-udp-row'),
      onPressed: onCheck,
      title: Row(
        spacing: 12,
        children: [
          const Text('UDP'),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: statusValue),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            if (result.externalAddr.isNotEmpty)
              Text(
                result.externalAddr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.footnote
                    .of(context)
                    .toTabular
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
            _UdpScenarioChips(natType: result.natType),
          ],
        ),
      ),
    );
  }
}

enum _UdpSupportLevel { supported, limited, unsupported, unknown }

class _UdpScenarioChips extends StatelessWidget {
  const _UdpScenarioChips({required this.natType});

  final String natType;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final (voip, gaming, p2p) = switch (natType) {
      'full-cone' => (
        _UdpSupportLevel.supported,
        _UdpSupportLevel.supported,
        _UdpSupportLevel.supported,
      ),
      'restricted-cone' || 'port-restricted-cone' => (
        _UdpSupportLevel.supported,
        _UdpSupportLevel.supported,
        _UdpSupportLevel.limited,
      ),
      'symmetric' => (
        _UdpSupportLevel.limited,
        _UdpSupportLevel.limited,
        _UdpSupportLevel.unsupported,
      ),
      _ => (
        _UdpSupportLevel.supported,
        _UdpSupportLevel.unknown,
        _UdpSupportLevel.unknown,
      ),
    };
    final scenarios = [
      ('quic', appLocalizations.udpScenarioQuic, _UdpSupportLevel.supported),
      ('voip', appLocalizations.udpScenarioVoip, voip),
      ('gaming', appLocalizations.udpScenarioGaming, gaming),
      ('p2p', appLocalizations.udpScenarioP2p, p2p),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (id, label, level) in scenarios)
          _UdpScenarioChip(
            key: ValueKey('node-udp-scenario-$id-${level.name}'),
            label: label,
            level: level,
          ),
      ],
    );
  }
}

class _UdpScenarioChip extends StatelessWidget {
  const _UdpScenarioChip({super.key, required this.label, required this.level});

  final String label;
  final _UdpSupportLevel level;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final (background, foreground, glyph) = switch (level) {
      _UdpSupportLevel.supported => (
        colorScheme.successContainer,
        colorScheme.onSuccessContainer,
        AppGlyphs.check,
      ),
      _UdpSupportLevel.limited => (
        colorScheme.warningContainer,
        colorScheme.onWarningContainer,
        AppGlyphs.warning,
      ),
      _UdpSupportLevel.unsupported => (
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
        AppGlyphs.close,
      ),
      _UdpSupportLevel.unknown => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
        AppGlyphs.info,
      ),
    };
    return DecoratedBox(
      decoration: ShapeDecoration(color: background, shape: AppShape.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            GlyphIcon(glyph, size: 12, color: foreground),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.caption1
                  .of(context, emphasized: true)
                  .copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
