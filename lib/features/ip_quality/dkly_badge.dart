import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/dkly_ip.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';

enum DklyBadgeTone { emerald, sky, indigo, violet, teal, amber, rose, slate }

typedef _BadgePalette = ({
  Color background,
  Color foreground,
  Color dot,
  Color border,
});

_BadgePalette _paletteOf(DklyBadgeTone tone, Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return switch (tone) {
    DklyBadgeTone.emerald =>
      dark
          ? (
              background: const Color(0xFF0E3524),
              foreground: const Color(0xFF5EEAA8),
              dot: const Color(0xFF34D399),
              border: const Color(0xFF1A5B3E),
            )
          : (
              background: const Color(0xFFD9F7E6),
              foreground: const Color(0xFF0A6B3A),
              dot: const Color(0xFF10B981),
              border: const Color(0xFF8BE2B7),
            ),
    DklyBadgeTone.sky =>
      dark
          ? (
              background: const Color(0xFF0D2E46),
              foreground: const Color(0xFF67D1FF),
              dot: const Color(0xFF38BDF8),
              border: const Color(0xFF185178),
            )
          : (
              background: const Color(0xFFDDF1FF),
              foreground: const Color(0xFF075985),
              dot: const Color(0xFF0EA5E9),
              border: const Color(0xFF93D5FF),
            ),
    DklyBadgeTone.indigo =>
      dark
          ? (
              background: const Color(0xFF1E2252),
              foreground: const Color(0xFFA5B4FC),
              dot: const Color(0xFF818CF8),
              border: const Color(0xFF343B87),
            )
          : (
              background: const Color(0xFFE4E7FF),
              foreground: const Color(0xFF3730A3),
              dot: const Color(0xFF6366F1),
              border: const Color(0xFFB3BAFF),
            ),
    DklyBadgeTone.violet =>
      dark
          ? (
              background: const Color(0xFF2B1B52),
              foreground: const Color(0xFFC4B5FD),
              dot: const Color(0xFFA78BFA),
              border: const Color(0xFF492E8A),
            )
          : (
              background: const Color(0xFFEDE4FF),
              foreground: const Color(0xFF5B21B6),
              dot: const Color(0xFF8B5CF6),
              border: const Color(0xFFCBB6FF),
            ),
    DklyBadgeTone.teal =>
      dark
          ? (
              background: const Color(0xFF0D3532),
              foreground: const Color(0xFF5EEAD4),
              dot: const Color(0xFF2DD4BF),
              border: const Color(0xFF185954),
            )
          : (
              background: const Color(0xFFD6F7F4),
              foreground: const Color(0xFF0F665E),
              dot: const Color(0xFF14B8A6),
              border: const Color(0xFF8BE5DC),
            ),
    DklyBadgeTone.amber =>
      dark
          ? (
              background: const Color(0xFF422807),
              foreground: const Color(0xFFFCD34D),
              dot: const Color(0xFFFBBF24),
              border: const Color(0xFF6E430C),
            )
          : (
              background: const Color(0xFFFFEFC7),
              foreground: const Color(0xFF92400E),
              dot: const Color(0xFFF59E0B),
              border: const Color(0xFFFCD074),
            ),
    DklyBadgeTone.rose =>
      dark
          ? (
              background: const Color(0xFF4A1221),
              foreground: const Color(0xFFFDA4AF),
              dot: const Color(0xFFFB7185),
              border: const Color(0xFF7A1D36),
            )
          : (
              background: const Color(0xFFFFE0E6),
              foreground: const Color(0xFF9F1239),
              dot: const Color(0xFFF43F5E),
              border: const Color(0xFFFDA4B4),
            ),
    DklyBadgeTone.slate =>
      dark
          ? (
              background: const Color(0xFF222A36),
              foreground: const Color(0xFFCBD5E1),
              dot: const Color(0xFF94A3B8),
              border: const Color(0xFF394659),
            )
          : (
              background: const Color(0xFFE8ECF2),
              foreground: const Color(0xFF334155),
              dot: const Color(0xFF64748B),
              border: const Color(0xFFCBD5E1),
            ),
  };
}

class DklyBadge extends StatelessWidget {
  const DklyBadge({
    super.key,
    required this.label,
    required this.tone,
    this.leadingEmoji,
    this.dot = false,
    this.large = false,
    this.compact = false,
  });

  final String label;
  final DklyBadgeTone tone;
  final String? leadingEmoji;
  final bool dot;
  final bool large;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = _paletteOf(tone, context.colorScheme.brightness);
    final textStyle = (compact ? AppTextStyle.caption2 : AppTextStyle.caption1)
        .of(context, emphasized: true)
        .toTabular
        .copyWith(color: palette.foreground);
    final horizontal = compact ? 7.0 : (large ? 11.0 : 9.0);
    final vertical = compact ? 2.0 : 0.0;
    return Container(
      height: compact ? null : (large ? 28 : 24),
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
      decoration: ShapeDecoration(
        color: palette.background,
        shape: AppShape.full.copyWith(
          side: BorderSide(color: palette.border, width: 0.75),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (dot)
            DecoratedBox(
              decoration: ShapeDecoration(
                color: palette.dot,
                shape: AppShape.circle,
              ),
              child: const SizedBox.square(dimension: 6),
            ),
          if (leadingEmoji != null && leadingEmoji!.isNotEmpty)
            Text(
              leadingEmoji!,
              maxLines: 1,
              style: textStyle.copyWith(fontFamily: FontFamily.twEmoji.value),
            ),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle,
            ),
          ),
        ],
      ),
    );
  }
}

typedef DklyTag = ({String label, DklyBadgeTone tone});

DklyTag dklyConnectionTypeTag(BuildContext context, String type) {
  final l = context.appLocalizations;
  return switch (type.toLowerCase()) {
    'isp' => (label: l.dklyIpTypeIsp, tone: DklyBadgeTone.emerald),
    'business' => (label: l.dklyIpTypeBusiness, tone: DklyBadgeTone.sky),
    'hosting' => (label: l.dklyIpTypeHosting, tone: DklyBadgeTone.indigo),
    'education' => (label: l.dklyIpTypeEducation, tone: DklyBadgeTone.teal),
    'government' => (label: l.dklyIpTypeGovernment, tone: DklyBadgeTone.violet),
    _ => (label: l.unknown, tone: DklyBadgeTone.slate),
  };
}

DklyTag? dklySecuritySummaryTag(BuildContext context, DklyIpInfo info) {
  if (!info.hasSecurityData) {
    return null;
  }
  final l = context.appLocalizations;
  if (info.hasThreat) {
    return (label: l.dklyIpRisky, tone: DklyBadgeTone.rose);
  }
  if (info.isVpn) {
    return (label: l.ipFlagVpn, tone: DklyBadgeTone.violet);
  }
  if (info.isProxy) {
    return (label: l.ipFlagProxy, tone: DklyBadgeTone.amber);
  }
  if (info.isRelay) {
    return (label: l.dklyIpRelay, tone: DklyBadgeTone.violet);
  }
  if (info.isAnonymous) {
    return (label: l.dklyIpAnonymous, tone: DklyBadgeTone.amber);
  }
  if (info.isBogon) {
    return (label: l.dklyIpBogon, tone: DklyBadgeTone.slate);
  }
  return (label: l.dklyIpClean, tone: DklyBadgeTone.emerald);
}

List<DklyTag> dklySecurityFlagTags(BuildContext context, DklyIpInfo info) {
  final l = context.appLocalizations;
  return [
    if (info.isThreat) (label: l.dklyIpThreat, tone: DklyBadgeTone.rose),
    if (info.isAttacker) (label: l.dklyIpAttacker, tone: DklyBadgeTone.rose),
    if (info.isAbuser) (label: l.ipFlagAbuser, tone: DklyBadgeTone.rose),
    if (info.isTorExit) (label: l.dklyIpTorExit, tone: DklyBadgeTone.rose),
    if (info.isTor && !info.isTorExit)
      (label: l.ipFlagTor, tone: DklyBadgeTone.rose),
    if (info.isVpn) (label: l.ipFlagVpn, tone: DklyBadgeTone.violet),
    if (info.isProxy) (label: l.ipFlagProxy, tone: DklyBadgeTone.amber),
    if (info.isRelay) (label: l.dklyIpRelay, tone: DklyBadgeTone.violet),
    if (info.isAnonymous &&
        !info.isVpn &&
        !info.isProxy &&
        !info.isTor &&
        !info.isRelay)
      (label: l.dklyIpAnonymous, tone: DklyBadgeTone.amber),
    if (info.isCloudProvider)
      (label: l.dklyIpCloudProvider, tone: DklyBadgeTone.indigo),
    if (info.isBogon) (label: l.dklyIpBogon, tone: DklyBadgeTone.slate),
  ];
}

String dklyErrorMessage(BuildContext context, Object? error) {
  final l = context.appLocalizations;
  if (error is! DklyIpException) {
    return l.serviceFailed;
  }
  return switch (error.code) {
    DklyIpErrorCode.invalidApiKey => l.dklyIpErrorInvalidKey,
    DklyIpErrorCode.forbidden => l.dklyIpErrorForbidden,
    DklyIpErrorCode.rateLimited => l.dklyIpErrorRateLimited,
    DklyIpErrorCode.quotaExceeded => l.dklyIpErrorQuotaExceeded,
    DklyIpErrorCode.invalidIp => l.dklyIpErrorInvalidIp,
    DklyIpErrorCode.serviceUnavailable => l.dklyIpErrorUnavailable,
    DklyIpErrorCode.timeout => l.timeout,
    DklyIpErrorCode.network || DklyIpErrorCode.unknown => l.serviceFailed,
  };
}
