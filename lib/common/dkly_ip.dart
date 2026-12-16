import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fl_clash/models/models.dart';

const dklyIpApiBaseUrl = 'https://ipinfo.dkly.net/api/';
const dklyIpWebsiteUrl = 'https://ipinfo.dkly.net/';
const dklyIpDocsUrl = 'https://ipinfo.dkly.net/zh/documentation/';

enum DklyIpErrorCode {
  invalidApiKey,
  forbidden,
  rateLimited,
  quotaExceeded,
  invalidIp,
  serviceUnavailable,
  timeout,
  network,
  unknown,
}

class DklyIpException implements Exception {
  const DklyIpException(
    this.code, {
    this.apiCode,
    this.message,
    this.resolution,
    this.reference,
    this.retryAfter,
  });

  final DklyIpErrorCode code;
  final String? apiCode;
  final String? message;
  final String? resolution;
  final String? reference;
  final Duration? retryAfter;

  bool get isTransient => switch (code) {
    DklyIpErrorCode.rateLimited ||
    DklyIpErrorCode.serviceUnavailable ||
    DklyIpErrorCode.timeout ||
    DklyIpErrorCode.network ||
    DklyIpErrorCode.unknown => true,
    DklyIpErrorCode.invalidApiKey ||
    DklyIpErrorCode.forbidden ||
    DklyIpErrorCode.quotaExceeded ||
    DklyIpErrorCode.invalidIp => false,
  };

  @override
  String toString() =>
      'DklyIpException(${code.name}, apiCode: $apiCode, message: $message)';
}

Future<DklyIpInfo> lookupDklyIp(
  Dio dio,
  String ip, {
  required String token,
  required CancelToken cancelToken,
  Duration timeout = const Duration(seconds: 8),
}) async {
  final trimmedToken = token.trim();
  if (trimmedToken.isEmpty) {
    throw const DklyIpException(DklyIpErrorCode.invalidApiKey);
  }
  final requestCancelToken = CancelToken();
  if (cancelToken.isCancelled) {
    requestCancelToken.cancel(cancelToken.cancelError);
  } else {
    unawaited(
      cancelToken.whenCancel.then((error) {
        if (!requestCancelToken.isCancelled) {
          requestCancelToken.cancel(error);
        }
      }),
    );
  }
  var timedOut = false;
  final Response<String> response;
  try {
    response = await dio
        .get<String>(
          dklyIpApiBaseUrl,
          queryParameters: {'ip': ip},
          cancelToken: requestCancelToken,
          options: Options(
            headers: {'X-API-Key': trimmedToken},
            followRedirects: false,
            receiveTimeout: timeout,
            responseType: ResponseType.plain,
            validateStatus: (_) => true,
          ),
        )
        .timeout(
          timeout,
          onTimeout: () {
            timedOut = true;
            if (!requestCancelToken.isCancelled) {
              requestCancelToken.cancel('timeout');
            }
            throw const DklyIpException(DklyIpErrorCode.timeout);
          },
        );
  } on DklyIpException {
    rethrow;
  } on TimeoutException {
    throw const DklyIpException(DklyIpErrorCode.timeout);
  } on DioException catch (error) {
    if (timedOut) {
      throw const DklyIpException(DklyIpErrorCode.timeout);
    }
    if (error.type == DioExceptionType.cancel) {
      rethrow;
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      throw const DklyIpException(DklyIpErrorCode.timeout);
    }
    throw DklyIpException(DklyIpErrorCode.network, message: error.message);
  }

  final raw = response.data ?? '';
  Map<String, dynamic>? payload;
  if (raw.isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        payload = decoded;
      }
    } on FormatException {
      payload = null;
    }
  }

  final statusCode = response.statusCode ?? 0;
  if (statusCode != HttpStatus.ok) {
    throw _parseError(
      statusCode,
      payload,
      retryAfterHeader: response.headers.value(HttpHeaders.retryAfterHeader),
    );
  }
  if (payload == null || _text(payload['ip']) == null) {
    throw const DklyIpException(DklyIpErrorCode.unknown);
  }
  return parseDklyIpInfo(payload, fallbackIp: ip);
}

DklyIpException _parseError(
  int statusCode,
  Map<String, dynamic>? payload, {
  String? retryAfterHeader,
}) {
  final apiCode = _text(payload?['code']);
  final message = _text(payload?['message']);
  final resolution = _text(payload?['resolution']);
  final reference = _text(payload?['reference']);
  final retrySeconds = int.tryParse(retryAfterHeader?.trim() ?? '');
  final retryAfter = retrySeconds != null && retrySeconds > 0
      ? Duration(seconds: retrySeconds)
      : null;
  final code = switch (apiCode) {
    'API_KEY_MISSING' ||
    'API_KEY_INVALID' ||
    'API_KEY_DISABLED' ||
    'API_KEY_EXPIRED' => DklyIpErrorCode.invalidApiKey,
    'IP_NOT_ALLOWED' || 'ORIGIN_NOT_ALLOWED' => DklyIpErrorCode.forbidden,
    'QUOTA_EXCEEDED' => DklyIpErrorCode.quotaExceeded,
    'RATE_LIMIT_EXCEEDED' => DklyIpErrorCode.rateLimited,
    'INVALID_IP' ||
    'BOGON_IP' ||
    'PRIVATE_ADDRESS' => DklyIpErrorCode.invalidIp,
    'INTERNAL_ERROR' ||
    'SERVICE_UNAVAILABLE' => DklyIpErrorCode.serviceUnavailable,
    _ => switch (statusCode) {
      HttpStatus.unauthorized => DklyIpErrorCode.invalidApiKey,
      HttpStatus.forbidden => DklyIpErrorCode.forbidden,
      HttpStatus.tooManyRequests => DklyIpErrorCode.rateLimited,
      HttpStatus.badRequest => DklyIpErrorCode.invalidIp,
      >= 500 => DklyIpErrorCode.serviceUnavailable,
      _ => DklyIpErrorCode.unknown,
    },
  };
  return DklyIpException(
    code,
    apiCode: apiCode,
    message: message,
    resolution: resolution,
    reference: reference,
    retryAfter: retryAfter,
  );
}

DklyIpInfo parseDklyIpInfo(
  Map<String, dynamic> json, {
  String fallbackIp = '',
}) {
  final connection = _object(json['connection']);
  final company = _object(json['company']);
  final carrier = _object(json['carrier']);
  final location = _object(json['location']);
  final continent = _object(location['continent']);
  final country = _object(location['country']);
  final flag = _object(country['flag']);
  final region = _object(location['region']);
  final timeZone = _object(json['time_zone']);
  final currency = _object(json['currency']);
  final security = _object(json['security']);

  return DklyIpInfo(
    ip: _text(json['ip']) ?? fallbackIp,
    ipType: _text(json['type']),
    hostname: _text(json['hostname']),
    asn: _intValue(connection['asn']),
    organization: _text(connection['organization']),
    connectionType: _text(connection['type']),
    connectionDomain: _text(connection['domain']),
    route: _text(connection['route']),
    companyName: _text(company['name']),
    companyDomain: _text(company['domain']),
    companyType: _text(company['type']),
    carrierName: _text(carrier['name']),
    carrierMcc: _text(carrier['mcc']),
    carrierMnc: _text(carrier['mnc']),
    continentCode: _code(continent['code']),
    continentName: _text(continent['name']),
    countryCode: _code(country['code']),
    countryName: _text(country['name']),
    countryEmoji: _text(flag['emoji']),
    regionCode: _text(region['code']),
    regionName: _text(region['name']),
    city: _text(location['city']),
    postal: _text(location['postal']),
    latitude: _doubleValue(location['latitude']),
    longitude: _doubleValue(location['longitude']),
    inEu: _flag(location['in_eu']),
    timeZoneId: _text(timeZone['id']),
    timeZoneAbbreviation: _text(timeZone['abbreviation']),
    timeZoneOffset: _intOrZero(timeZone['offset']),
    inDaylightSaving: _flag(timeZone['in_daylight_saving']),
    currencyCode: _text(currency['code']),
    currencyName: _text(currency['name']),
    currencySymbol: _text(currency['symbol']),
    hasSecurityData: _hasRiskSecuritySignals(security),
    isVpn: _flag(security['is_vpn']),
    isProxy: _flag(security['is_proxy']),
    isTor: _flag(security['is_tor']),
    isTorExit: _flag(security['is_tor_exit']),
    isRelay: _flag(security['is_relay']),
    isCloudProvider: _flag(security['is_cloud_provider']),
    isAbuser: _flag(security['is_abuser']),
    isAttacker: _flag(security['is_attacker']),
    isThreat: _flag(security['is_threat']),
    isAnonymous: _flag(security['is_anonymous']),
    isBogon: _flag(security['is_bogon']),
  );
}

Map<String, dynamic> _object(Object? value) {
  return value is Map<String, dynamic> ? value : const {};
}

bool _flag(Object? value) => value == true;

const _riskSecurityKeys = [
  'is_vpn',
  'is_proxy',
  'is_tor',
  'is_tor_exit',
  'is_relay',
  'is_abuser',
  'is_attacker',
  'is_threat',
  'is_anonymous',
  'is_bogon',
];

bool _hasRiskSecuritySignals(Map<String, dynamic> security) {
  return _riskSecurityKeys.any((key) => security[key] is bool);
}

String? _text(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _code(Object? value) {
  final text = _text(value);
  if (text == null || text.toUpperCase() == 'ZZ') {
    return null;
  }
  return text.toUpperCase();
}

int? _intValue(Object? value) {
  final parsed = switch (value) {
    final int number => number,
    final num number => number.toInt(),
    final String text => int.tryParse(text),
    _ => null,
  };
  return parsed == null || parsed == 0 ? null : parsed;
}

int? _intOrZero(Object? value) {
  return switch (value) {
    final int number => number,
    final num number => number.toInt(),
    final String text => int.tryParse(text),
    _ => null,
  };
}

double? _doubleValue(Object? value) {
  return switch (value) {
    final double number => number,
    final num number => number.toDouble(),
    final String text => double.tryParse(text),
    _ => null,
  };
}
