// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../udp_probe.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(UdpProbe)
final udpProbeProvider = UdpProbeProvider._();

final class UdpProbeProvider
    extends $NotifierProvider<UdpProbe, Map<String, UdpProbeEntry>> {
  UdpProbeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'udpProbeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$udpProbeHash();

  @$internal
  @override
  UdpProbe create() => UdpProbe();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, UdpProbeEntry> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, UdpProbeEntry>>(value),
    );
  }
}

String _$udpProbeHash() => r'150e996f1546108fb1ce9c4a06357809cfdb3a67';

abstract class _$UdpProbe extends $Notifier<Map<String, UdpProbeEntry>> {
  Map<String, UdpProbeEntry> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<Map<String, UdpProbeEntry>, Map<String, UdpProbeEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<String, UdpProbeEntry>,
                Map<String, UdpProbeEntry>
              >,
              Map<String, UdpProbeEntry>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
