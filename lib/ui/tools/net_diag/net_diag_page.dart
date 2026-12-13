import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../services/net_probe.dart';
import '../../../state/app_appearance.dart';
import '../../../state/settings_controller.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/net_localization.dart';
import '../widgets/net_state.dart';
import '../widgets/tool_action.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_result_list.dart';
import 'net_diag.dart';
import 'net_diag_lang.dart';
import 'net_diag_strings.dart';

/// 「网络诊断」：TCP 探测、端口扫描、下载测速（需要联网 / 仅桌面与移动端）。
class NetDiagPage extends StatefulWidget {
  const NetDiagPage({super.key});

  @override
  State<NetDiagPage> createState() => _NetDiagPageState();
}

class _NetDiagPageState extends State<NetDiagPage>
    with
        SingleTickerProviderStateMixin,
        AppAppearanceAware,
        NetToolStateMixin<NetDiagPage> {
  late final ToolDraft _draft = ToolDraft('net_diag');
  late final TabController _tabs = TabController(
    length: kNetDiagTabCount,
    initialIndex:
        (_draft.integer('tab') ?? currentSettings?.toolTabFor('net_diag') ?? 0)
            .clamp(0, kNetDiagTabCount - 1),
    vsync: this,
  )..addListener(_onTabChanged);

  // Ping
  late final TextEditingController _pingHost = _draft.controller(
    'pingHost',
    'www.baidu.com',
  );
  late final TextEditingController _pingPort = _draft.controller(
    'pingPort',
    '443',
  );
  late final TextEditingController _pingCount = _draft.controller(
    'pingCount',
    '4',
  );
  List<double?> _pings = const <double?>[];

  // 端口扫描
  late final TextEditingController _scanHost = _draft.controller(
    'scanHost',
    '192.168.1.1',
  );
  late final TextEditingController _scanPorts = _draft.controller(
    'scanPorts',
    '22,80,443,3389,8080',
  );
  Map<int, bool> _scan = const <int, bool>{};

  // 测速
  late final TextEditingController _size = _draft.controller('size', '10');
  late final TextEditingController _speedUrl = _draft.controller(
    'speedUrl',
    kDefaultSpeedUrl,
  );
  double _mbps = 0;
  double _mbPerSecond = 0;
  int _downloaded = 0;
  double _elapsed = 0;
  bool _speedDone = false;

  String _t(String key) => toolStr(kNetDiagStrings, key);

  @override
  void dispose() {
    _tabs
      ..removeListener(_onTabChanged)
      ..dispose();
    for (final controller in [
      _pingHost,
      _pingPort,
      _pingCount,
      _scanHost,
      _scanPorts,
      _size,
      _speedUrl,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onTabChanged() {
    if (!mounted) return;
    if (!_tabs.indexIsChanging) _draft.set('tab', _tabs.index);
    setState(() {});
  }

  int _intOf(TextEditingController controller, int fallback) =>
      int.tryParse(controller.text.trim()) ?? fallback;

  bool get _pingReady => _pingHost.text.trim().isNotEmpty;

  bool get _scanReady =>
      _scanHost.text.trim().isNotEmpty &&
      parsePortList(_scanPorts.text) != null;

  Future<void> _runPing() => runNet(() async {
    final host = _pingHost.text.trim();
    final port = _intOf(_pingPort, 443).clamp(1, 65535);
    final count = _intOf(_pingCount, 4).clamp(1, 20);
    final samples = <double?>[];
    for (var index = 0; index < count; index++) {
      final latency = await tcpPing(host, port);
      samples.add(latency);
      if (mounted) setState(() => _pings = List<double?>.of(samples));
    }
  });

  Future<void> _runScan() => runNet(() async {
    final host = _scanHost.text.trim();
    final ports = parsePortList(_scanPorts.text) ?? const <int>[];
    final results = <int, bool>{};
    await mapConcurrent<int, bool>(ports, 16, (port) async {
      final open = await tcpPortOpen(host, port);
      results[port] = open;
      if (mounted) setState(() => _scan = Map<int, bool>.of(results));
      return open;
    });
  });

  Future<void> _runSpeed() => runNet(() async {
    final megabytes = double.tryParse(_size.text.trim()) ?? 10;
    final bytes = (megabytes * 1024 * 1024).round().clamp(1024, 1 << 30);
    final watch = Stopwatch()..start();
    final body = await netGetBody(
      speedTestUri(_speedUrl.text, bytes),
      timeout: const Duration(seconds: 60),
    );
    watch.stop();
    final seconds = watch.elapsedMicroseconds / 1e6;
    if (seconds <= 0) return;
    if (!mounted) return;
    setState(() {
      _downloaded = body.length;
      _elapsed = seconds;
      _mbps = body.length * 8 / 1e6 / seconds;
      _mbPerSecond = body.length / 1e6 / seconds;
      _speedDone = true;
    });
  });

  @override
  Widget build(BuildContext context) {
    return ToolTabbedPage(
      title: toolText(kNetDiagLang).name,
      icon: Icons.monitor_heart_outlined,
      controller: _tabs,
      tabs: [_t('tabPing'), _t('tabScan'), _t('tabSpeed')],
      children: [_pingTab(), _scanTab(), _speedTab()],
    );
  }

  Widget _pingTab() {
    final stats = PingStats(_pings);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('pingInput'),
          icon: Icons.network_ping_rounded,
          trailing: const NeedNetworkBadge(),
          child: Column(
            children: [
              ToolTextField(
                label: _t('host'),
                controller: _pingHost,
                hint: _t('hostHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('port'),
                controller: _pingPort,
                hint: _t('portHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('count'),
                controller: _pingCount,
                hint: '1 ~ 20',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              ToolActionButton(
                label: netBusy
                    ? toolStr(kToolCommon, 'running')
                    : toolStr(kToolCommon, 'query'),
                icon: Icons.play_arrow_rounded,
                busy: netBusy,
                onPressed: _pingReady ? _runPing : null,
              ),
            ],
          ),
        ),
        if (netError != null) ...[
          const SizedBox(height: 10),
          ToolHint(
            netErrorText(kToolCommon, netError!),
            tone: ToolHintTone.error,
          ),
        ],
        if (_pings.isNotEmpty) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('pingResult'),
            icon: Icons.timeline_rounded,
            values: [
              for (final (index, sample) in _pings.indexed)
                ToolValue(
                  toolStrF(kNetDiagStrings, 'seq', [index + 1]),
                  sample == null
                      ? _t('timeout')
                      : toolStrF(kNetDiagStrings, 'latency', [
                          sample.toStringAsFixed(1),
                        ]),
                ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
          const SizedBox(height: 10),
          ToolResultList(
            title: _t('summary'),
            icon: Icons.analytics_outlined,
            values: [
              ToolValue(_t('sent'), '${stats.sent}'),
              ToolValue(_t('received'), '${stats.received}'),
              ToolValue(
                _t('loss'),
                '${(stats.loss * 100).toStringAsFixed(0)} %',
              ),
              ToolValue(
                _t('min'),
                stats.avg == null
                    ? '—'
                    : '${stats.min!.toStringAsFixed(1)} / '
                          '${stats.avg!.toStringAsFixed(1)} / '
                          '${stats.max!.toStringAsFixed(1)} ms',
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        ToolHint(_t('pingNote')),
      ],
    );
  }

  Widget _scanTab() {
    final entries = _scan.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final openCount = entries.where((entry) => entry.value).length;
    final portsValid = parsePortList(_scanPorts.text) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('scanInput'),
          icon: Icons.radar_rounded,
          trailing: const NeedNetworkBadge(),
          child: Column(
            children: [
              ToolTextField(
                label: _t('host'),
                controller: _scanHost,
                hint: _t('scanHostHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('ports'),
                controller: _scanPorts,
                hint: _t('portsHint'),
                onChanged: (_) => setState(() {}),
              ),
              if (!portsValid) ...[
                const SizedBox(height: 6),
                ToolHint(_t('portsInvalid'), tone: ToolHintTone.error),
              ],
              const SizedBox(height: 12),
              ToolActionButton(
                label: netBusy
                    ? toolStr(kToolCommon, 'running')
                    : toolStr(kToolCommon, 'query'),
                icon: Icons.radar_rounded,
                busy: netBusy,
                onPressed: _scanReady ? _runScan : null,
              ),
            ],
          ),
        ),
        if (netError != null) ...[
          const SizedBox(height: 10),
          ToolHint(
            netErrorText(kToolCommon, netError!),
            tone: ToolHintTone.error,
          ),
        ],
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('scanResult'),
            icon: Icons.lan_outlined,
            trailing: Text(
              toolStrF(kNetDiagStrings, 'openCountOf', [openCount]),
              style: TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
            ),
            values: [
              for (final entry in entries)
                ToolValue(
                  '${entry.key}',
                  entry.value ? _t('open') : _t('closed'),
                ),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
        const SizedBox(height: 10),
        ToolHint(_t('scanNote')),
      ],
    );
  }

  Widget _speedTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToolSection(
          title: _t('speedInput'),
          icon: Icons.speed_rounded,
          trailing: const NeedNetworkBadge(),
          child: Column(
            children: [
              ToolTextField(
                label: '${_t('size')} (${_t('sizeUnit')})',
                controller: _size,
                hint: '1 ~ 1024',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              ToolTextField(
                label: _t('speedUrl'),
                controller: _speedUrl,
                hint: _t('speedUrlHint'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              ToolActionButton(
                label: netBusy
                    ? toolStr(kToolCommon, 'running')
                    : toolStr(kToolCommon, 'query'),
                icon: Icons.download_rounded,
                busy: netBusy,
                onPressed: _runSpeed,
              ),
            ],
          ),
        ),
        if (netError != null) ...[
          const SizedBox(height: 10),
          ToolHint(
            netErrorText(kToolCommon, netError!),
            tone: ToolHintTone.error,
          ),
        ],
        if (_speedDone) ...[
          const SizedBox(height: 12),
          ToolResultList(
            title: _t('speedResult'),
            icon: Icons.speed_rounded,
            values: [
              ToolValue(
                _t('download'),
                toolStrF(kNetDiagStrings, 'mbps', [_mbps.toStringAsFixed(2)]),
              ),
              ToolValue(
                'MB/s',
                toolStrF(kNetDiagStrings, 'mbPerSecond', [
                  _mbPerSecond.toStringAsFixed(2),
                ]),
              ),
              ToolValue(
                _t('totalBytes'),
                '${(_downloaded / 1024 / 1024).toStringAsFixed(1)} MB',
              ),
              ToolValue(_t('elapsed'), '${_elapsed.toStringAsFixed(2)} s'),
            ],
            copyMessage: toolStr(kToolCommon, 'copied'),
          ),
        ],
        const SizedBox(height: 10),
        ToolHint(_t('speedNote')),
      ],
    );
  }
}
