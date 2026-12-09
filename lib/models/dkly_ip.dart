import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/dkly_ip.freezed.dart';
part 'generated/dkly_ip.g.dart';

@freezed
abstract class DklyIpInfo with _$DklyIpInfo {
  const factory DklyIpInfo({
    required String ip,
    String? ipType,
    String? hostname,
    int? asn,
    String? organization,
    String? connectionType,
    String? connectionDomain,
    String? route,
    String? companyName,
    String? companyDomain,
    String? companyType,
    String? carrierName,
    String? carrierMcc,
    String? carrierMnc,
    String? continentCode,
    String? continentName,
    String? countryCode,
    String? countryName,
    String? countryEmoji,
    String? regionCode,
    String? regionName,
    String? city,
    String? postal,
    double? latitude,
    double? longitude,
    @Default(false) bool inEu,
    String? timeZoneId,
    String? timeZoneAbbreviation,
    int? timeZoneOffset,
    @Default(false) bool inDaylightSaving,
    String? currencyCode,
    String? currencyName,
    String? currencySymbol,
    @Default(false) bool hasSecurityData,
    @Default(false) bool isVpn,
    @Default(false) bool isProxy,
    @Default(false) bool isTor,
    @Default(false) bool isTorExit,
    @Default(false) bool isRelay,
    @Default(false) bool isCloudProvider,
    @Default(false) bool isAbuser,
    @Default(false) bool isAttacker,
    @Default(false) bool isThreat,
    @Default(false) bool isAnonymous,
    @Default(false) bool isBogon,
  }) = _DklyIpInfo;

  factory DklyIpInfo.fromJson(Map<String, Object?> json) =>
      _$DklyIpInfoFromJson(json);
}

extension DklyIpInfoExt on DklyIpInfo {
  String? get effectiveType {
    final normalized = connectionType?.toLowerCase();
    if (normalized != null &&
        normalized.isNotEmpty &&
        normalized != 'unknown') {
      return normalized;
    }
    final fallback = companyType?.toLowerCase();
    if (fallback != null && fallback.isNotEmpty && fallback != 'unknown') {
      return fallback;
    }
    return normalized ?? fallback;
  }

  bool get hasThreat =>
      isThreat || isAttacker || isAbuser || isTor || isTorExit;

  bool get hasAnonymity => isAnonymous || isVpn || isProxy || isRelay;

  bool get isClean =>
      hasSecurityData && !hasThreat && !hasAnonymity && !isBogon;

  String? get shortLocation {
    for (final value in [city, regionName, countryName]) {
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  String? get formattedLocation {
    final parts = <String>[];
    for (final part in [city, regionName, countryName]) {
      if (part != null && part.isNotEmpty && !parts.contains(part)) {
        parts.add(part);
      }
    }
    return parts.isEmpty ? null : parts.join(', ');
  }

  String? get formattedUtcOffset {
    final offset = timeZoneOffset;
    if (offset == null) {
      return null;
    }
    final sign = offset < 0 ? '-' : '+';
    final totalMinutes = offset.abs() ~/ 60;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (minutes == 0) {
      return 'UTC$sign$hours';
    }
    final paddedMinutes = minutes.toString().padLeft(2, '0');
    return 'UTC$sign$hours:$paddedMinutes';
  }

  String? get formattedCoordinates {
    final lat = latitude;
    final lng = longitude;
    if (lat == null || lng == null) {
      return null;
    }
    return '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  }

  String? get formattedCurrency {
    final code = currencyCode;
    final name = currencyName;
    final symbol = currencySymbol;
    if (code == null && name == null && symbol == null) {
      return null;
    }
    final prefix = [
      if (symbol != null && symbol.isNotEmpty) symbol,
      if (code != null && code.isNotEmpty) code,
    ].join(' ');
    if (prefix.isEmpty) {
      return name;
    }
    if (name == null || name.isEmpty || name == code) {
      return prefix;
    }
    return '$prefix · $name';
  }

  String? get displayOrganization {
    if (organization != null && organization!.isNotEmpty) {
      return organization;
    }
    if (companyName != null && companyName!.isNotEmpty) {
      return companyName;
    }
    return null;
  }
}
