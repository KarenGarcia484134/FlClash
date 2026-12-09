import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/dkly_ip.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'config.dart';

part 'generated/dkly_ip.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true)
Duration dklyIpFailureCooldown(Ref ref) => const Duration(minutes: 2);

@Riverpod(keepAlive: true)
Duration dklyIpMaxAge(Ref ref) => const Duration(hours: 6);

@Riverpod(retry: _noRetry)
Future<DklyIpInfo?> dklyIpInfo(Ref ref, String ip) async {
  final (enable, token) = ref.watch(
    appSettingProvider.select(
      (state) => (state.dklyIpEnable, state.dklyIpToken.trim()),
    ),
  );
  if (!enable || token.isEmpty) {
    return null;
  }
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  try {
    final info = await lookupDklyIp(
      request.dio,
      ip,
      token: token,
      cancelToken: cancelToken,
    );
    if (!ref.mounted) {
      return info;
    }
    final link = ref.keepAlive();
    final timer = Timer(ref.read(dklyIpMaxAgeProvider), () {
      link.close();
      ref.invalidateSelf();
    });
    ref.onDispose(timer.cancel);
    return info;
  } on DklyIpException catch (error) {
    if (!ref.mounted) {
      rethrow;
    }
    commonPrint.log(
      'dkly IP lookup failed for $ip: ${error.code.name}'
      '${error.apiCode == null ? '' : ' (${error.apiCode})'}',
      logLevel: LogLevel.warning,
    );
    final link = ref.keepAlive();
    final baseCooldown = ref.read(dklyIpFailureCooldownProvider);
    final delay = switch (error.retryAfter) {
      final retryAfter? when retryAfter > baseCooldown => retryAfter,
      _ => baseCooldown,
    };
    final timer = Timer(delay, () {
      link.close();
      if (error.isTransient && ref.mounted) {
        ref.invalidateSelf();
      }
    });
    ref.onDispose(timer.cancel);
    rethrow;
  }
}
