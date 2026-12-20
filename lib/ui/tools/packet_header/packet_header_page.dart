import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import '../widgets/tool_select.dart';
import '../widgets/tool_table.dart';
import 'packet_header.dart';
import 'packet_header_lang.dart';
import 'packet_header_strings.dart';

/// 「报文头部可视化」：逐字段拆解 IPv4/TCP/UDP 头部并实时计算校验和。
class PacketHeaderPage extends StatefulWidget {
  const PacketHeaderPage({super.key});

  @override
  State<PacketHeaderPage> createState() => _PacketHeaderPageState();
}

class _PacketHeaderPageState extends State<PacketHeaderPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('packet_header');
  late final TextEditingController _srcIp = _draft.controller(
    'srcIp',
    kPacketSampleSrcIp,
  );
  late final TextEditingController _dstIp = _draft.controller(
    'dstIp',
    kPacketSampleDstIp,
  );
  late final TextEditingController _srcPort = _draft.controller(
    'srcPort',
    '$kPacketSampleSrcPort',
  );
  late final TextEditingController _dstPort = _draft.controller(
    'dstPort',
    '$kPacketSampleDstPort',
  );
  late final TextEditingController _payload = _draft.controller(
    'payload',
    kPacketSamplePayload,
  );
  late String _proto = _draft.text('proto') ?? 'TCP';

  String _t(String key) => toolStr(kPacketHeaderStrings, key);

  @override
  void dispose() {
    _srcIp.dispose();
    _dstIp.dispose();
    _srcPort.dispose();
    _dstPort.dispose();
    _payload.dispose();
    super.dispose();
  }

  void _loadSample() {
    _srcIp.text = kPacketSampleSrcIp;
    _dstIp.text = kPacketSampleDstIp;
    _srcPort.text = '$kPacketSampleSrcPort';
    _dstPort.text = '$kPacketSampleDstPort';
    _payload.text = kPacketSamplePayload;
    setState(() {});
  }

  String _errText(HeaderError error) => switch (error) {
    HeaderError.invalidIp => _t('errInvalidIp'),
    HeaderError.invalidPort => _t('errInvalidPort'),
    HeaderError.tooLong => _t('errTooLong'),
  };

  @override
  Widget build(BuildContext context) {
    final payloadBytes = textToBytes(_payload.text);
    final srcPort = int.tryParse(_srcPort.text.trim()) ?? -1;
    final dstPort = int.tryParse(_dstPort.text.trim()) ?? -1;
    final transport = _proto == 'TCP'
        ? buildTcpHeader(
            srcIp: _srcIp.text,
            dstIp: _dstIp.text,
            srcPort: srcPort,
            dstPort: dstPort,
            seq: 1,
            ack: 0,
            flags: const ['ACK', 'PSH'],
            payload: payloadBytes,
          )
        : buildUdpHeader(
            srcIp: _srcIp.text,
            dstIp: _dstIp.text,
            srcPort: srcPort,
            dstPort: dstPort,
            payload: payloadBytes,
          );
    final ipv4 = buildIpv4Header(
      src: _srcIp.text,
      dst: _dstIp.text,
      protocol: _proto == 'TCP' ? 6 : 17,
      payloadLength: transport.error != null
          ? 0
          : transport.bytes.length + payloadBytes.length,
    );
    final payloadHex = payloadBytes.isEmpty
        ? '—'
        : payloadBytes
              .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
              .join(' ');
    return ToolPage(
      title: toolText(kPacketHeaderLang).name,
      icon: Icons.view_agenda_outlined,
      children: [
        ToolSection(
          icon: Icons.tune_rounded,
          trailing: TextButton(
            onPressed: _loadSample,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: const TextStyle(fontSize: 12),
              padding: const EdgeInsets.symmetric(horizontal: 6),
            ),
            child: Text(_t('sample')),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ToolTextField(
                label: _t('srcIp'),
                controller: _srcIp,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              ToolTextField(
                label: _t('dstIp'),
                controller: _dstIp,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ToolNumberField(
                      label: _t('srcPort'),
                      controller: _srcPort,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ToolNumberField(
                      label: _t('dstPort'),
                      controller: _dstPort,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ToolSelect<String>(
                label: _t('protocol'),
                value: _proto,
                items: const ['TCP', 'UDP'],
                labelOf: (value) => value,
                onChanged: (value) {
                  _draft.set('proto', value);
                  setState(() => _proto = value);
                },
              ),
              const SizedBox(height: 8),
              ToolTextArea(
                label: _t('payload'),
                controller: _payload,
                minLines: 2,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 6),
              Text(
                toolStrF(kPacketHeaderStrings, 'payloadInfo', [
                  payloadBytes.length,
                  payloadHex,
                ]),
                style: TextStyle(
                  fontSize: 11,
                  height: 1.5,
                  color: AppColors.textSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (ipv4.error != null) ...[
                const SizedBox(height: 8),
                ToolHint(
                  _errText(ipv4.error!),
                  tone: ipv4.error == HeaderError.tooLong
                      ? ToolHintTone.warning
                      : ToolHintTone.error,
                ),
              ],
            ],
          ),
        ),
        if (ipv4.error == null) ...[
          const SizedBox(height: 10),
          _buildResult(_t('ipv4Header'), ipv4),
        ],
        if (transport.error == null) ...[
          const SizedBox(height: 10),
          _buildResult(
            _proto == 'TCP' ? _t('tcpHeader') : _t('udpHeader'),
            transport,
          ),
        ],
        if (transport.error != null && ipv4.error == null) ...[
          const SizedBox(height: 8),
          ToolHint(_errText(transport.error!), tone: ToolHintTone.error),
        ],
      ],
    );
  }

  Widget _buildResult(String title, HeaderBuildResult result) {
    return ToolSection(
      title: title,
      icon: Icons.view_agenda_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Chip(
                label: '${_t('totalLength')}: ${result.totalLength}',
                color: AppColors.primary,
              ),
              _Chip(
                label: '${_t('checksum')}: ${result.checksumHex}',
                color: AppColors.tertiary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ToolTable(
            title: _t('fields'),
            icon: Icons.table_rows_outlined,
            headers: [_t('fields'), _t('width'), _t('value'), _t('note')],
            flex: const [3, 1, 3, 5],
            rows: [
              for (final field in result.fields)
                [
                  ToolCell(_t(field.nameKey), mono: true),
                  ToolCell('${field.bits}', mono: true),
                  ToolCell(field.value, mono: true),
                  ToolCell(_t(field.descKey), color: AppColors.textSecondary),
                ],
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(
            '${_t('hex')}: ${result.hex}',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
