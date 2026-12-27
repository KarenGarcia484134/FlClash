import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/core_compose.dart';

const _source = {
  'mixed-port': 7890,
  'dns': {
    'enable': true,
    'nameserver': ['223.5.5.5'],
  },
  'proxies': [
    {'name': 'HK', 'type': 'socks5', 'server': '127.0.0.1', 'port': 1080},
    {
      'name': 'JP',
      'type': 'socks5',
      'server': '127.0.0.1',
      'port': 1081,
      'dialer-proxy': 'SG',
    },
    {'name': 'SG', 'type': 'socks5', 'server': '127.0.0.1', 'port': 1082},
  ],
  'proxy-groups': [
    {
      'name': 'Auto',
      'type': 'select',
      'proxies': ['JP', 'SG'],
    },
  ],
  'listeners': [
    {'name': 'own', 'type': 'socks', 'port': 17000, 'listen': '127.0.0.1'},
  ],
  'sub-rules': {
    'sub': ['MATCH,Auto'],
  },
  'rules': ['MATCH,DIRECT'],
};

PatchInputs _inputs({Map<String, String> dialerProxies = const {}}) =>
    PatchInputs(
      patchConfig: const PatchClashConfig(),
      appendSystemDns: false,
      customRoutings: const [
        CustomRouting(
          id: 1,
          target: 'Auto',
          conditions: [
            CustomRoutingCondition(values: ['routed.example']),
          ],
        ),
      ],
      dialerProxies: dialerProxies,
      dialerGraph: DialerGraph.fromConfig(_source),
      listeners: const ListenersProps(
        items: [
          InboundListenerProps(
            id: 'l1',
            name: 'via-auto',
            port: 17001,
            proxy: 'Auto',
          ),
          InboundListenerProps(
            id: 'l2',
            name: 'via-sub',
            port: 17002,
            rule: 'sub',
          ),
        ],
      ),
      listenerContext: ListenerContext.fromConfig(_source),
      sourceListeners: _source['listeners']! as List<Object?>,
      defaultUA: 'FlClash-Test',
    );

void main() {
  test('a recipe patch carries every fork injection cleanly', () {
    final patch = recipePatchOf(
      _inputs(dialerProxies: const {'HK': 'Auto', 'JP': dialerProxyDirect}),
    );
    final entries = [for (final entry in patch) entry.toJson()];

    expect(entries.singleWhere((entry) => entry['path'] == '/proxies'), {
      'op': 'merge',
      'path': '/proxies',
      'value': [
        {'name': 'JP', 'dialer-proxy': null},
        {'name': 'HK', 'dialer-proxy': 'Auto'},
      ],
    });
    expect(entries.singleWhere((entry) => entry['path'] == '/rules'), {
      'op': 'prepend',
      'path': '/rules',
      'value': [
        {
          'rule': 'DOMAIN-SUFFIX,routed.example',
          'outbound': ['Auto'],
        },
      ],
    });
    final listenerEntry = entries.singleWhere(
      (entry) => entry['path'] == '/listeners',
    );
    final listeners = listenerEntry['value'] as List<Object?>;
    expect(listeners.map((item) => (item as Map)['name']), [
      'own',
      'via-auto',
      'via-sub',
    ]);
  });

  test('without dialer changes the patch emits no proxy merge', () {
    final patch = recipePatchOf(_inputs());
    expect(patch.where((entry) => entry.path.join('/') == 'proxies'), isEmpty);
  });

  composedTest(
    'the Core composes every fork injection over a profile',
    () async {
      final config = await composedByCore(
        _source,
        recipePatchOf(
          _inputs(dialerProxies: const {'HK': 'Auto', 'JP': dialerProxyDirect}),
        ),
      );
      final proxies = {
        for (final item in config['proxies'] as List)
          (item as Map)['name'] as String: item,
      };
      expect(proxies['HK']!['dialer-proxy'], 'Auto');
      expect(proxies['JP']!.containsKey('dialer-proxy'), isFalse);
      expect(config['rules'], [
        'DOMAIN-SUFFIX,routed.example,Auto',
        'MATCH,DIRECT',
      ]);
      final listeners = (config['listeners'] as List).cast<Map>();
      expect(listeners.map((item) => item['name']), [
        'own',
        'via-auto',
        'via-sub',
      ]);
      expect(listeners[1]['proxy'], 'Auto');
      expect(listeners[2]['rule'], 'sub');
    },
  );

  test('profile outbounds from the Core carry the sub-rule names', () async {
    final config = await clashConfigTask({
      'proxies': [
        {'name': 'HK', 'type': 'socks5'},
      ],
      'proxy-groups': [
        {'name': 'Auto', 'type': 'select'},
      ],
      'sub-rules': {'sub': <String>[]},
    });
    expect(config.subRules, ['sub']);
    expect(config.proxyGroups.single.name, 'Auto');
  });

  test('empty validated context drops stale dialer and rule-set entries', () {
    final patch = recipePatchOf(
      const PatchInputs(
        patchConfig: PatchClashConfig(),
        appendSystemDns: false,
        customRoutings: [
          CustomRouting(
            id: 2,
            target: 'Auto',
            conditions: [
              CustomRoutingCondition(
                ruleAction: RuleAction.RULE_SET,
                values: ['gone-provider'],
              ),
            ],
          ),
        ],
        dialerProxies: {'HK': 'Gone'},
        dialerGraph: DialerGraph(),
        ruleProviders: {},
        defaultUA: 'FlClash-Test',
      ),
    );
    expect(patch.where((entry) => entry.path.join('/') == 'proxies'), isEmpty);
    expect(patch.where((entry) => entry.path.join('/') == 'rules'), isEmpty);
  });

  test('clearing tsubasa obfs drops obfs-prefix', () {
    const proxy = CustomProxy(
      id: 1,
      definition: {
        'name': 't',
        'type': 'tsubasa',
        'obfs': true,
        'obfs-prefix': 'tls',
      },
    );
    final disabled = proxy.withField(ProxyField.tsubasaObfs, false);
    expect(disabled.definition.containsKey('obfs-prefix'), isFalse);
    final removed = proxy.withField(ProxyField.tsubasaObfs, null);
    expect(removed.definition.containsKey('obfs-prefix'), isFalse);
  });

  test('clearing tsubasa look drops hello', () {
    const proxy = CustomProxy(
      id: 1,
      definition: {
        'name': 't',
        'type': 'tsubasa',
        'look': 'quic',
        'hello': 'browser',
        'sni': 'example.com',
      },
    );
    final cleared = proxy.withField(ProxyField.tsubasaLook, null);
    expect(cleared.definition.containsKey('hello'), isFalse);
  });
}
