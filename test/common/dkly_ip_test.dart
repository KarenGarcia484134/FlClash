import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/dkly_ip.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

const _ip = '8.8.8.8';
const _token = 'dkly_test_token_123';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  RequestOptions? lastOptions;
  bool cancelled = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    lastOptions = options;
    cancelFuture?.then((_) => cancelled = true);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    'sends X-API-Key header and parses full dklyIPdatabase response',
    () async {
      final adapter = _Adapter((_) async {
        return ResponseBody.fromString(
          jsonEncode({
            'ip': _ip,
            'type': 'IPv4',
            'hostname': 'dns.google',
            'carrier': {'name': 'Example Mobile', 'mcc': '310', 'mnc': '410'},
            'company': {
              'name': 'Google LLC',
              'domain': 'google.com',
              'type': 'isp',
            },
            'connection': {
              'asn': 15169,
              'domain': 'google.com',
              'organization': 'Google LLC',
              'route': '8.8.8.0/24',
              'type': 'hosting',
            },
            'currency': {'code': 'USD', 'name': 'US Dollar', 'symbol': r'$'},
            'location': {
              'continent': {'code': 'NA', 'name': 'North America'},
              'country': {
                'code': 'US',
                'name': 'United States',
                'flag': {'emoji': '🇺🇸'},
              },
              'region': {'code': 'US-CA', 'name': 'California'},
              'city': 'Mountain View',
              'postal': '94043',
              'latitude': 37.4056,
              'longitude': -122.0775,
              'in_eu': false,
            },
            'time_zone': {
              'id': 'America/Los_Angeles',
              'abbreviation': 'PDT',
              'offset': -25200,
              'in_daylight_saving': true,
            },
            'security': {
              'is_vpn': false,
              'is_proxy': false,
              'is_tor': false,
              'is_tor_exit': false,
              'is_relay': false,
              'is_cloud_provider': true,
              'is_abuser': false,
              'is_attacker': false,
              'is_threat': false,
              'is_anonymous': false,
              'is_bogon': false,
            },
            'extra_upstream_field': {'ignored': true},
          }),
          200,
        );
      });
      final dio = Dio()..httpClientAdapter = adapter;
      addTearDown(dio.close);

      final info = await lookupDklyIp(
        dio,
        _ip,
        token: ' $_token ',
        cancelToken: CancelToken(),
      );

      expect(adapter.lastOptions?.uri.toString(), '$dklyIpApiBaseUrl?ip=$_ip');
      expect(adapter.lastOptions?.headers['X-API-Key'], _token);
      expect(adapter.lastOptions?.followRedirects, isFalse);
      expect(info.ip, _ip);
      expect(info.ipType, 'IPv4');
      expect(info.hostname, 'dns.google');
      expect(info.asn, 15169);
      expect(info.organization, 'Google LLC');
      expect(info.route, '8.8.8.0/24');
      expect(info.effectiveType, 'hosting');
      expect(info.carrierName, 'Example Mobile');
      expect(info.countryCode, 'US');
      expect(info.countryEmoji, '🇺🇸');
      expect(info.shortLocation, 'Mountain View');
      expect(
        info.formattedLocation,
        'Mountain View, California, United States',
      );
      expect(info.formattedUtcOffset, 'UTC-7');
      expect(info.formattedCoordinates, '37.4056, -122.0775');
      expect(info.formattedCurrency, r'$ USD · US Dollar');
      expect(info.isCloudProvider, isTrue);
      expect(info.hasSecurityData, isTrue);
      expect(info.isClean, isTrue);
      expect(info.hasThreat, isFalse);
    },
  );

  test(
    'missing or partial non-risk security object does not mark IP as clean',
    () {
      final missing = parseDklyIpInfo({'ip': _ip, 'type': 'IPv4'});
      expect(missing.hasSecurityData, isFalse);
      expect(missing.isClean, isFalse);

      final partial = parseDklyIpInfo({
        'ip': _ip,
        'type': 'IPv4',
        'security': {'is_cloud_provider': false},
      });
      expect(partial.hasSecurityData, isFalse);
      expect(partial.isClean, isFalse);
    },
  );

  test('rejects 200 payload missing required ip field', () async {
    final adapter = _Adapter(
      (_) async =>
          ResponseBody.fromString(jsonEncode(<String, Object?>{}), 200),
    );
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);

    await expectLater(
      lookupDklyIp(dio, _ip, token: _token, cancelToken: CancelToken()),
      throwsA(
        isA<DklyIpException>().having(
          (e) => e.code,
          'code',
          DklyIpErrorCode.unknown,
        ),
      ),
    );
  });

  test('cancels underlying request on timeout', () async {
    final pending = Completer<ResponseBody>();
    final adapter = _Adapter((_) => pending.future);
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);

    await expectLater(
      lookupDklyIp(
        dio,
        _ip,
        token: _token,
        cancelToken: CancelToken(),
        timeout: const Duration(milliseconds: 30),
      ),
      throwsA(
        isA<DklyIpException>().having(
          (e) => e.code,
          'code',
          DklyIpErrorCode.timeout,
        ),
      ),
    );
    await pumpEventQueue();
    expect(adapter.cancelled, isTrue);
  });

  test('preserves reference code from 503 error response', () async {
    final adapter = _Adapter(
      (_) async => ResponseBody.fromString(
        jsonEncode({
          'code': 'SERVICE_UNAVAILABLE',
          'message': 'Temporarily unavailable',
          'resolution': 'Contact support with reference',
          'reference': 'B71E04D2',
        }),
        503,
      ),
    );
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);

    await expectLater(
      lookupDklyIp(dio, _ip, token: _token, cancelToken: CancelToken()),
      throwsA(
        isA<DklyIpException>()
            .having((e) => e.code, 'code', DklyIpErrorCode.serviceUnavailable)
            .having((e) => e.reference, 'reference', 'B71E04D2'),
      ),
    );
  });

  test('ignores ZZ country sentinel and handles sparse objects', () {
    final info = parseDklyIpInfo({
      'ip': '198.51.100.1',
      'type': 'IPv4',
      'location': {
        'continent': {'code': 'ZZ', 'name': null},
        'country': {'code': 'ZZ', 'name': null},
      },
      'time_zone': <String, dynamic>{},
      'currency': <String, dynamic>{},
      'security': {'is_vpn': true, 'is_threat': true},
    });

    expect(info.countryCode, isNull);
    expect(info.continentCode, isNull);
    expect(info.shortLocation, isNull);
    expect(info.formattedUtcOffset, isNull);
    expect(info.formattedCurrency, isNull);
    expect(info.hasThreat, isTrue);
    expect(info.hasAnonymity, isTrue);
    expect(info.isClean, isFalse);
  });

  test('maps API error codes accurately', () async {
    final cases = <(int, String, DklyIpErrorCode)>[
      (401, 'API_KEY_INVALID', DklyIpErrorCode.invalidApiKey),
      (403, 'IP_NOT_ALLOWED', DklyIpErrorCode.forbidden),
      (429, 'RATE_LIMIT_EXCEEDED', DklyIpErrorCode.rateLimited),
      (429, 'QUOTA_EXCEEDED', DklyIpErrorCode.quotaExceeded),
      (400, 'BOGON_IP', DklyIpErrorCode.invalidIp),
      (503, 'SERVICE_UNAVAILABLE', DklyIpErrorCode.serviceUnavailable),
    ];

    for (final (status, apiCode, expected) in cases) {
      final adapter = _Adapter(
        (_) async => ResponseBody.fromString(
          jsonEncode({
            'code': apiCode,
            'message': 'error message',
            'resolution': 'try fixing',
          }),
          status,
        ),
      );
      final dio = Dio()..httpClientAdapter = adapter;
      addTearDown(dio.close);

      await expectLater(
        lookupDklyIp(dio, _ip, token: _token, cancelToken: CancelToken()),
        throwsA(
          isA<DklyIpException>()
              .having((e) => e.code, 'code', expected)
              .having((e) => e.apiCode, 'apiCode', apiCode)
              .having((e) => e.resolution, 'resolution', 'try fixing'),
        ),
      );
    }
  });

  test('rejects blank token without sending a request', () async {
    var called = false;
    final adapter = _Adapter((_) async {
      called = true;
      return ResponseBody.fromString('', 200);
    });
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);

    await expectLater(
      lookupDklyIp(dio, _ip, token: '   ', cancelToken: CancelToken()),
      throwsA(
        isA<DklyIpException>().having(
          (e) => e.code,
          'code',
          DklyIpErrorCode.invalidApiKey,
        ),
      ),
    );
    expect(called, isFalse);
  });
}
