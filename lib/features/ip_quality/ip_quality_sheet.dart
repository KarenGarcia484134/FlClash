import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/dkly_ip.dart';
import 'package:fl_clash/common/ip_quality.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/dkly_ip.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';

import 'dkly_badge.dart';
import 'ip_quality_text.dart';
import 'labels.dart';

Future<void> showIpQualitySheet(BuildContext context, {required String ip}) {
  return showNestedSheet<void>(
    context,
    builder: (_) => _IpQualitySheet(ip: ip),
  );
}

class _IpQualitySheet extends ConsumerWidget {
  const _IpQualitySheet({required this.ip});

  final String ip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = context.appLocalizations;
    final isLoading = ref.watch(
      ipQualityProvider(ip).select((result) => result.isLoading),
    );
    final dklyActive = ref.watch(
      appSettingProvider.select((state) => state.isDklyIpActive),
    );
    final dklyLoading =
        dklyActive &&
        ref.watch(dklyIpInfoProvider(ip).select((result) => result.isLoading));
    return Scaffold(
      title: localizations.outboundIp,
      actions: [
        AppBarActionButton(
          data: IconButtonData(
            glyph: AppGlyphs.refresh,
            tooltip: localizations.ipQualityRetry,
            isLoading: isLoading || dklyLoading,
            onPressed: () {
              ref.invalidate(ipQualityProvider(ip));
              if (dklyActive) {
                ref.invalidate(dklyIpInfoProvider(ip));
              }
            },
          ),
        ),
      ],
      body: ListTextScope(
        scale: ListTextScale.compact,
        child: _IpQualityDetail(ip: ip),
      ),
    );
  }
}

class _HideIpItem extends ConsumerWidget {
  const _HideIpItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hideIp = ref.watch(
      appSettingProvider.select((state) => state.hideIp),
    );
    void update(bool value) => ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(hideIp: value));
    return DecorationListItem(
      title: Text(context.appLocalizations.hideIp),
      onPressed: () => update(!hideIp),
      trailing: Switch(value: hideIp, onChanged: update),
    );
  }
}

class _IpQualityDetail extends ConsumerWidget {
  const _IpQualityDetail({required this.ip});

  final String ip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = context.appLocalizations;
    final result = ref.watch(ipQualityProvider(ip));
    final quality = result.value;
    final error = result.error;
    final failed = quality == null && !result.isLoading;
    final dklyActive = ref.watch(
      appSettingProvider.select((state) => state.isDklyIpActive),
    );
    final dklyResult = dklyActive ? ref.watch(dklyIpInfoProvider(ip)) : null;
    return ListView(
      shrinkWrap: true,
      padding: context.listInsets.page().copyWith(
        bottom: 20 + context.bottomInset,
        top: context.contentTopPadding,
      ),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.listInsets.leading,
          ).copyWith(top: infoSectionContentGap),
          child: Text(
            localizations.detectionTip,
            style: context.listCaptionStyle,
          ),
        ),
        generateSection(
          title: localizations.basicInfo,
          items: [
            DetailRow(
              title: localizations.ipAddress,
              copyText: ip,
              value: IpQualityText(ip: ip),
            ),
            if (failed)
              DetailRow(
                title: localizations.ipType,
                value: Text(
                  localizations.ipQualityFailed,
                  style: TextStyle(color: context.colorScheme.error),
                ),
              )
            else
              ..._qualityRows(context, quality),
          ],
        ),
        if (!failed)
          generateSection(
            title: localizations.network,
            items: _networkRows(context, quality),
          ),
        if (failed && error is IpQualityLookupException)
          generateSection(
            title: localizations.ipQualitySources,
            items: [
              for (final failure in error.failures)
                DetailRow(
                  title: failure.source.label,
                  value: Text(failure.status.label(context)),
                ),
            ],
          ),
        if (dklyActive && dklyResult != null)
          ..._dklySections(context, dklyResult),
        generateSection(
          title: localizations.other,
          items: const [_HideIpItem()],
        ),
      ],
    );
  }

  /// A lookup still running lays out every row it will fill, so the page
  /// keeps its height when the values arrive.
  List<Widget> _qualityRows(BuildContext context, IpQuality? quality) {
    final localizations = context.appLocalizations;
    if (quality == null) {
      return [
        DetailRow(
          title: localizations.ipQualityLevel,
          value: const SkeletonText(width: 40),
        ),
        DetailRow(
          title: localizations.ipType,
          value: const SkeletonText(width: 64),
        ),
        DetailRow(
          title: localizations.ipFlags,
          value: const SkeletonText(width: 40),
        ),
      ];
    }
    final flags = [
      if (quality.isTor) localizations.ipFlagTor,
      if (quality.isAbuser) localizations.ipFlagAbuser,
      if (quality.isVpn) localizations.ipFlagVpn,
      if (quality.isProxy) localizations.ipFlagProxy,
    ];
    return [
      DetailRow(
        title: localizations.ipQualityLevel,
        value: Text(
          quality.level.label(context),
          style: TextStyle(color: quality.level.color(context)),
        ),
      ),
      DetailRow(
        title: localizations.ipType,
        value: Text(quality.type.label(context)),
      ),
      DetailRow(
        title: localizations.ipFlags,
        value: flags.isEmpty
            ? Text(localizations.none)
            : Wrap(
                spacing: 6,
                runSpacing: 4,
                alignment: WrapAlignment.end,
                children: [for (final flag in flags) MetaChip(label: flag)],
              ),
      ),
    ];
  }

  List<Widget> _networkRows(BuildContext context, IpQuality? quality) {
    final localizations = context.appLocalizations;
    Widget valueOf(String? text, {required double width}) =>
        switch ((quality, text)) {
          (null, _) => SkeletonText(width: width),
          (_, final text?) => Text(text),
          _ => const Text('—'),
        };
    final organization = quality?.organization;
    final asn = switch (quality?.asn) {
      final asn? => 'AS$asn',
      null => null,
    };
    return [
      DetailRow(
        title: localizations.ipOrganization,
        copyText: organization,
        value: valueOf(organization, width: 120),
      ),
      DetailRow(
        title: localizations.ipAsn,
        copyText: asn,
        value: valueOf(asn, width: 56),
      ),
      DetailRow(
        title: localizations.ipQualitySource,
        value: valueOf(quality?.source.label, width: 72),
      ),
    ];
  }

  List<Widget> _dklySections(
    BuildContext context,
    AsyncValue<DklyIpInfo?> result,
  ) {
    final localizations = context.appLocalizations;
    if (result.isLoading && (!result.hasValue || result.hasError)) {
      return [
        generateSection(
          title: localizations.dklyIpSection,
          items: [
            DetailRow(
              title: localizations.dklyIpSecurity,
              value: const SkeletonText(width: 72),
            ),
            DetailRow(
              title: localizations.dklyIpLocation,
              value: const SkeletonText(width: 120),
            ),
            DetailRow(
              title: localizations.dklyIpTimeZone,
              value: const SkeletonText(width: 96),
            ),
          ],
        ),
      ];
    }
    if (result.hasError) {
      final error = result.error;
      final resolution = error is DklyIpException ? error.resolution : null;
      final reference = error is DklyIpException ? error.reference : null;
      final detail = [
        ?resolution,
        if (reference != null) '#$reference',
      ].join(' ');
      return [
        generateSection(
          title: localizations.dklyIpSection,
          items: [
            DecorationListItem(
              title: Row(
                spacing: 8,
                children: [
                  DklyBadge(
                    label: localizations.dklyIpErrorShort,
                    tone: DklyBadgeTone.rose,
                    dot: true,
                    compact: true,
                  ),
                  Expanded(
                    child: Text(
                      dklyErrorMessage(context, error),
                      style: TextStyle(color: context.colorScheme.error),
                    ),
                  ),
                ],
              ),
              subtitle: detail.isEmpty ? null : Text(detail),
            ),
            _DklyAttributionRow(label: localizations.dklyIpPoweredBy),
          ],
        ),
      ];
    }
    final info = result.value;
    if (info == null) {
      return const [];
    }

    final summaryTag = dklySecuritySummaryTag(context, info);
    final flagTags = dklySecurityFlagTags(context, info);
    final typeTag = switch (info.effectiveType) {
      final type? => dklyConnectionTypeTag(context, type),
      null => null,
    };
    final countryText = [
      if (info.countryEmoji != null) info.countryEmoji!,
      if (info.countryName != null) info.countryName!,
      if (info.countryCode != null) '(${info.countryCode})',
    ].join(' ');
    final timeZoneText = [
      if (info.timeZoneId != null) info.timeZoneId!,
      if (info.timeZoneAbbreviation != null) info.timeZoneAbbreviation!,
      if (info.formattedUtcOffset != null) '(${info.formattedUtcOffset})',
    ].join(' ');
    final companyDisplay = [
      if (info.companyName != null) info.companyName!,
      if (info.companyDomain != null) info.companyDomain!,
    ].join(' · ');
    final carrierDisplay = [
      if (info.carrierName != null) info.carrierName!,
      if (info.carrierMcc != null && info.carrierMnc != null)
        '${info.carrierMcc}/${info.carrierMnc}',
    ].join(' · ');
    final asnRoute = [
      if (info.asn != null) 'AS${info.asn}',
      if (info.route != null) info.route!,
    ].join(' · ');

    final overviewBadges = <Widget>[
      if (summaryTag != null)
        DklyBadge(
          label: summaryTag.label,
          tone: summaryTag.tone,
          dot: true,
          compact: true,
        ),
      if (typeTag != null)
        DklyBadge(label: typeTag.label, tone: typeTag.tone, compact: true),
      if (info.shortLocation != null)
        DklyBadge(
          label: info.shortLocation!,
          leadingEmoji: info.countryEmoji,
          tone: DklyBadgeTone.sky,
          compact: true,
        ),
      if (info.inEu)
        DklyBadge(
          label: localizations.dklyIpEu,
          tone: DklyBadgeTone.indigo,
          compact: true,
        ),
      if (info.ipType != null)
        DklyBadge(
          label: info.ipType!,
          tone: DklyBadgeTone.slate,
          compact: true,
        ),
      if (info.carrierName != null)
        DklyBadge(
          label: info.carrierName!,
          tone: DklyBadgeTone.teal,
          compact: true,
        ),
    ];

    final locationRows = <Widget>[
      if (countryText.isNotEmpty)
        DetailRow(
          title: localizations.country,
          copyText: info.countryName ?? info.countryCode,
          value: Text(countryText),
        ),
      if (info.regionName != null)
        DetailRow.text(
          title: localizations.dklyIpRegion,
          value: info.regionCode == null
              ? info.regionName!
              : '${info.regionName} (${info.regionCode})',
          copyable: true,
        ),
      if (info.city != null)
        DetailRow.text(
          title: localizations.dklyIpCity,
          value: info.city!,
          copyable: true,
        ),
      if (info.postal != null)
        DetailRow.text(
          title: localizations.dklyIpPostal,
          value: info.postal!,
          copyable: true,
        ),
      if (info.formattedCoordinates case final coords?)
        DetailRow.text(
          title: localizations.dklyIpCoordinates,
          value: coords,
          copyable: true,
        ),
      if (timeZoneText.isNotEmpty)
        DetailRow(
          title: localizations.dklyIpTimeZone,
          copyText: info.timeZoneId,
          value: Wrap(
            spacing: 6,
            runSpacing: 4,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(timeZoneText),
              if (info.inDaylightSaving)
                DklyBadge(
                  label: localizations.dklyIpDst,
                  tone: DklyBadgeTone.teal,
                  compact: true,
                ),
            ],
          ),
        ),
      if (info.formattedCurrency case final currency?)
        DetailRow.text(title: localizations.dklyIpCurrency, value: currency),
    ];

    return [
      generateSection(
        title: localizations.dklyIpSection,
        items: [
          if (overviewBadges.isNotEmpty)
            DecorationListItem(
              title: Wrap(spacing: 6, runSpacing: 6, children: overviewBadges),
            ),
          if (info.hasSecurityData)
            DetailRow(
              title: localizations.dklyIpSecurity,
              value: flagTags.isEmpty
                  ? DklyBadge(
                      label: localizations.dklyIpClean,
                      tone: DklyBadgeTone.emerald,
                      dot: true,
                      compact: true,
                    )
                  : Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      alignment: WrapAlignment.end,
                      children: [
                        for (final tag in flagTags)
                          DklyBadge(
                            label: tag.label,
                            tone: tag.tone,
                            dot: true,
                            compact: true,
                          ),
                      ],
                    ),
            ),
          if (info.organization != null)
            DetailRow.text(
              title: localizations.ipOrganization,
              value: info.organization!,
              copyable: true,
            ),
          if (companyDisplay.isNotEmpty &&
              info.companyName != info.organization)
            DetailRow.text(
              title: localizations.dklyIpCompany,
              value: companyDisplay,
              copyable: true,
            ),
          if (asnRoute.isNotEmpty)
            DetailRow.text(
              title: localizations.dklyIpRoute,
              value: asnRoute,
              copyable: true,
            ),
          if (info.hostname != null)
            DetailRow.text(
              title: localizations.hostname,
              value: info.hostname!,
              copyable: true,
            ),
          if (carrierDisplay.isNotEmpty)
            DetailRow.text(
              title: localizations.dklyIpCarrier,
              value: carrierDisplay,
              copyable: true,
            ),
        ],
      ),
      if (locationRows.isNotEmpty)
        generateSection(
          title: localizations.dklyIpLocation,
          items: [
            ...locationRows,
            _DklyAttributionRow(label: localizations.dklyIpPoweredBy),
          ],
        )
      else
        generateSection(
          items: [_DklyAttributionRow(label: localizations.dklyIpPoweredBy)],
        ),
    ];
  }
}

class _DklyAttributionRow extends StatelessWidget {
  const _DklyAttributionRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecorationListItem(
      title: Text(label, style: context.listCaptionStyle),
      trailing: const GlyphIcon(AppGlyphs.openExternal, size: 16),
      onPressed: () => dialogs.openUrl(dklyIpWebsiteUrl),
    );
  }
}
