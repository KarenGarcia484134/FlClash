// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../dkly_ip.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(dklyIpFailureCooldown)
final dklyIpFailureCooldownProvider = DklyIpFailureCooldownProvider._();

final class DklyIpFailureCooldownProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  DklyIpFailureCooldownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dklyIpFailureCooldownProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dklyIpFailureCooldownHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return dklyIpFailureCooldown(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$dklyIpFailureCooldownHash() =>
    r'da793e7c3292ea3b969b8d149da79fd62cf4240d';

@ProviderFor(dklyIpMaxAge)
final dklyIpMaxAgeProvider = DklyIpMaxAgeProvider._();

final class DklyIpMaxAgeProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  DklyIpMaxAgeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dklyIpMaxAgeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dklyIpMaxAgeHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return dklyIpMaxAge(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$dklyIpMaxAgeHash() => r'd30a2a13a7af431d96d2da4fca76a715f1685b56';

@ProviderFor(dklyIpInfo)
final dklyIpInfoProvider = DklyIpInfoFamily._();

final class DklyIpInfoProvider
    extends
        $FunctionalProvider<
          AsyncValue<DklyIpInfo?>,
          DklyIpInfo?,
          FutureOr<DklyIpInfo?>
        >
    with $FutureModifier<DklyIpInfo?>, $FutureProvider<DklyIpInfo?> {
  DklyIpInfoProvider._({
    required DklyIpInfoFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'dklyIpInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$dklyIpInfoHash();

  @override
  String toString() {
    return r'dklyIpInfoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<DklyIpInfo?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DklyIpInfo?> create(Ref ref) {
    final argument = this.argument as String;
    return dklyIpInfo(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DklyIpInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$dklyIpInfoHash() => r'87dbfa8f63ac44d09bc98b0c4c7c0c789e5ff3aa';

final class DklyIpInfoFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<DklyIpInfo?>, String> {
  DklyIpInfoFamily._()
    : super(
        retry: _noRetry,
        name: r'dklyIpInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  DklyIpInfoProvider call(String ip) =>
      DklyIpInfoProvider._(argument: ip, from: this);

  @override
  String toString() => r'dklyIpInfoProvider';
}
