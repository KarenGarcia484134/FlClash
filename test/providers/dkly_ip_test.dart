import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/dkly_ip.dart';
import 'package:fl_clash/common/request.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/dkly_ip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

const _ip = '203.0.113.9';

class _Adapter implements HttpClientAdapter {
  _Adapter({required this.status, this.body});

  final int status;
  final Map<String, Object?>? body;
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late HttpClientAdapter originalAdapter;

  setUp(() {
    originalAdapter = request.dio.httpClientAdapter;
  });

  tearDown(() {
    request.dio.httpClientAdapter = originalAdapter;
  });

  ProviderContainer buildContainer(_Adapter adapter) {
    request.dio.httpClientAdapter = adapter;
    final container = ProviderContainer(
      overrides: [
        dklyIpFailureCooldownProvider.overrideWithValue(
          const Duration(milliseconds: 100),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'returns null without requesting when disabled or token is empty',
    () async {
      final adapter = _Adapter(status: 200, body: {'ip': _ip, 'type': 'IPv4'});
      final container = buildContainer(adapter);

      expect(await container.read(dklyIpInfoProvider(_ip).future), isNull);
      expect(adapter.requests, 0);

      container
          .read(appSettingProvider.notifier)
          .update(
            (state) => state.copyWith(dklyIpEnable: true, dklyIpToken: '  '),
          );
      expect(await container.read(dklyIpInfoProvider(_ip).future), isNull);
      expect(adapter.requests, 0);
    },
  );

  test(
    'queries dkly API once enabled with a token and caches result',
    () async {
      final adapter = _Adapter(
        status: 200,
        body: {
          'ip': _ip,
          'type': 'IPv4',
          'location': {'city': 'Tokyo'},
          'connection': {'type': 'isp', 'asn': 64500},
        },
      );
      final container = buildContainer(adapter);
      container
          .read(appSettingProvider.notifier)
          .update(
            (state) =>
                state.copyWith(dklyIpEnable: true, dklyIpToken: 'token-1'),
          );

      final sub = container.listen(dklyIpInfoProvider(_ip), (_, _) {});
      final info = await container.read(dklyIpInfoProvider(_ip).future);
      expect(info?.city, 'Tokyo');
      expect(adapter.requests, 1);

      sub.close();
      await pumpEventQueue();
      container.listen(dklyIpInfoProvider(_ip), (_, _) {});
      expect(container.read(dklyIpInfoProvider(_ip)).value?.city, 'Tokyo');
      expect(adapter.requests, 1);
    },
  );

  test('surfaces DklyIpException on API failure', () async {
    final adapter = _Adapter(
      status: 401,
      body: {
        'code': 'API_KEY_INVALID',
        'message': 'Invalid API key',
        'resolution': 'Check your token',
      },
    );
    final container = buildContainer(adapter);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) =>
              state.copyWith(dklyIpEnable: true, dklyIpToken: 'bad-token'),
        );
    container.listen(dklyIpInfoProvider(_ip), (_, _) {});

    await expectLater(
      container.read(dklyIpInfoProvider(_ip).future),
      throwsA(
        isA<DklyIpException>().having(
          (e) => e.code,
          'code',
          DklyIpErrorCode.invalidApiKey,
        ),
      ),
    );
  });

  test('retries active listener after failure cooldown expires', () async {
    final adapter = _Adapter(
      status: 503,
      body: {
        'code': 'SERVICE_UNAVAILABLE',
        'message': 'Temporary outage',
        'resolution': 'Retry later',
      },
    );
    final container = buildContainer(adapter);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(dklyIpEnable: true, dklyIpToken: 'token-1'),
        );
    container.listen(dklyIpInfoProvider(_ip), (_, _) {});

    await expectLater(
      container.read(dklyIpInfoProvider(_ip).future),
      throwsA(isA<DklyIpException>()),
    );
    expect(adapter.requests, 1);

    await Future<void>.delayed(const Duration(milliseconds: 180));
    await pumpEventQueue();
    expect(adapter.requests, greaterThanOrEqualTo(2));
  });

  test(
    'does not auto-retry non-transient auth errors after cooldown',
    () async {
      final adapter = _Adapter(
        status: 401,
        body: {
          'code': 'API_KEY_INVALID',
          'message': 'Invalid API key',
          'resolution': 'Check your token',
        },
      );
      final container = buildContainer(adapter);
      container
          .read(appSettingProvider.notifier)
          .update(
            (state) =>
                state.copyWith(dklyIpEnable: true, dklyIpToken: 'bad-token'),
          );
      container.listen(dklyIpInfoProvider(_ip), (_, _) {});

      await expectLater(
        container.read(dklyIpInfoProvider(_ip).future),
        throwsA(isA<DklyIpException>()),
      );
      expect(adapter.requests, 1);

      await Future<void>.delayed(const Duration(milliseconds: 180));
      await pumpEventQueue();
      expect(adapter.requests, 1);
    },
  );
}
