import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../l10n/app_i18n.dart';
import '../../../state/app_appearance.dart';
import '../../../theme/app_theme.dart';
import '../tool_draft.dart';
import '../widgets/tool_field.dart';
import '../widgets/tool_localization.dart';
import '../widgets/tool_page.dart';
import 'nginx_config.dart';
import 'nginx_config_lang.dart';
import 'nginx_config_strings.dart';

/// 「nginx 配置生成器」：按场景生成 nginx 站点配置。
class NginxConfigPage extends StatefulWidget {
  const NginxConfigPage({super.key});

  @override
  State<NginxConfigPage> createState() => _NginxConfigPageState();
}

class _NginxConfigPageState extends State<NginxConfigPage>
    with AppAppearanceAware {
  late final ToolDraft _draft = ToolDraft('nginx_config');
  late NginxConfig _cfg;
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};

  static const List<String> _textKeys = [
    'siteName',
    'serverName',
    'listenPort',
    'certFile',
    'keyFile',
    'hstsMaxAge',
    'root',
    'index',
    'charset',
    'upstream',
    'proxyTimeout',
    'proxyCacheTime',
    'fastcgi',
    'phpRoot',
    'fastcgiCacheTime',
    'keepaliveTimeout',
    'clientMaxBody',
    'authFile',
    'ipList',
    'limitRate',
    'limitBurst',
    'limitConnNum',
    'antiLeechDomains',
    'corsOrigin',
    'redirectTo',
    'errorPage',
  ];

  static const List<String> _multilineKeys = ['upstream', 'ipList'];

  @override
  void initState() {
    super.initState();
    _cfg = _loadConfig(_draft.text('config'));
    final map = _cfg.toMap();
    for (final key in _textKeys) {
      final value = '${map[key] ?? ''}';
      _controllers[key] = TextEditingController(text: value);
    }
  }

  NginxConfig _loadConfig(String? raw) {
    if (raw == null || raw.isEmpty) return NginxConfig();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return NginxConfig.fromMap(decoded);
    } catch (_) {}
    return NginxConfig();
  }

  String _t(String key) => toolStr(kNginxConfigStrings, key);

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    _draft.set('config', jsonEncode(_cfg.toMap()));
  }

  void _setField(String key, Object value) {
    final map = _cfg.toMap();
    map[key] = value;
    setState(() {
      _cfg = NginxConfig.fromMap(map);
    });
    _save();
  }

  void _syncControllers() {
    final map = _cfg.toMap();
    for (final key in _textKeys) {
      final next = '${map[key] ?? ''}';
      if (_controllers[key]!.text != next) {
        _controllers[key]!.text = next;
      }
    }
  }

  void _applyPreset(NginxPreset p) {
    applyNginxPreset(_cfg, p);
    _syncControllers();
    _save();
    setState(() {});
  }

  void _reset() {
    _cfg = NginxConfig();
    _syncControllers();
    _save();
    setState(() {});
  }

  Widget _textField(String labelKey, String key, {String? hint}) {
    if (_multilineKeys.contains(key)) {
      return SizedBox(
        width: 300,
        child: ToolTextArea(
          label: _t(labelKey),
          controller: _controllers[key]!,
          hint: hint,
          minLines: 2,
          maxLines: 4,
          onChanged: (v) => _setField(key, v),
        ),
      );
    }
    return SizedBox(
      width: 210,
      child: ToolTextField(
        label: _t(labelKey),
        controller: _controllers[key]!,
        hint: hint,
        onChanged: (v) => _setField(key, v),
      ),
    );
  }

  Widget _checkbox(String labelKey, String key) {
    final map = _cfg.toMap();
    final value = map[key] == true;
    return SizedBox(
      width: 190,
      child: CheckboxListTile(
        value: value,
        onChanged: (v) => _setField(key, v ?? false),
        title: Text(_t(labelKey), style: const TextStyle(fontSize: 12)),
        dense: true,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _modeSelect() {
    final idx = kNginxModes.indexOf(_cfg.mode);
    return SizedBox(
      width: 210,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: kNginxModes[idx < 0 ? 0 : idx],
        decoration: InputDecoration(
          labelText: _t('mode'),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (var i = 0; i < kNginxModes.length; i++)
            DropdownMenuItem(
              value: kNginxModes[i],
              child: Text(
                _t(kNginxModeKeys[i]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
        ],
        onChanged: (v) {
          if (v != null) _setField('mode', v);
        },
      ),
    );
  }

  Widget _ipModeSelect() {
    final idx = kNginxIpModes.indexOf(_cfg.ipMode);
    return SizedBox(
      width: 230,
      child: DropdownButtonFormField<String>(
        initialValue: kNginxIpModes[idx < 0 ? 0 : idx],
        decoration: InputDecoration(
          labelText: _t('ipMode'),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (var i = 0; i < kNginxIpModes.length; i++)
            DropdownMenuItem(
              value: kNginxIpModes[i],
              child: Text(
                _t(kNginxIpModeKeys[i]),
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
        ],
        onChanged: (v) {
          if (v != null) _setField('ipMode', v);
        },
      ),
    );
  }

  Widget _expiresSelect() {
    final values = <String>['', ...kExpiresOptions];
    return SizedBox(
      width: 170,
      child: DropdownButtonFormField<String>(
        initialValue: values.contains(_cfg.expires) ? _cfg.expires : '',
        decoration: InputDecoration(
          labelText: _t('expires'),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        items: [
          for (final v in values)
            DropdownMenuItem(
              value: v,
              child: Text(
                v.isEmpty ? _t('expiresNone') : v,
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
        ],
        onChanged: (v) {
          if (v != null) _setField('expires', v);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = buildNginxPlan(_cfg);
    final invalid = plan.errors.isNotEmpty;
    final isProxy = _cfg.mode == 'proxy';
    final isPhp = _cfg.mode == 'php';

    return ToolPage(
      title: toolText(kNginxConfigLang).name,
      icon: Icons.http_rounded,
      children: [
        ToolSection(
          title: _t('presets'),
          icon: Icons.auto_fix_high_rounded,
          trailing: TextButton(onPressed: _reset, child: Text(_t('reset'))),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in kNginxPresets)
                ActionChip(
                  label: Text(
                    _t(p.nameKey),
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  tooltip: _t(p.descKey),
                  onPressed: () => _applyPreset(p),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('basic'),
          icon: Icons.tune_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              _modeSelect(),
              _textField('siteName', 'siteName', hint: 'example'),
              _textField(
                'serverName',
                'serverName',
                hint: 'example.com www.example.com',
              ),
              _textField('listenPort', 'listenPort', hint: '80'),
              _textField('root', 'root', hint: '/var/www/example'),
              _textField('index', 'index', hint: 'index.html index.htm'),
              _textField('charset', 'charset', hint: 'utf-8'),
              _checkbox('accessLog', 'accessLog'),
              _checkbox('errorLog', 'errorLog'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('https'),
          icon: Icons.lock_outline_rounded,
          child: Wrap(
            spacing: 6,
            runSpacing: 0,
            children: [
              _checkbox('httpsOn', 'https'),
              if (_cfg.https) _checkbox('redirectHttps', 'redirectHttps'),
              if (_cfg.https) _checkbox('http2', 'http2'),
              if (_cfg.https) _checkbox('hsts', 'hsts'),
            ],
          ),
        ),
        if (_cfg.https) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _textField('certFile', 'certFile'),
              _textField('keyFile', 'keyFile'),
              if (_cfg.hsts) _textField('hstsMaxAge', 'hstsMaxAge'),
            ],
          ),
        ],
        if (isProxy || isPhp) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t(isProxy ? 'proxySection' : 'phpSection'),
            icon: Icons.swap_horiz_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isProxy) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 0,
                    children: [
                      _checkbox('keepHost', 'keepHost'),
                      _checkbox('websocket', 'websocket'),
                      _checkbox('realIp', 'realIp'),
                      _checkbox('upstreamKeepalive', 'upstreamKeepalive'),
                      _checkbox('proxyCache', 'proxyCache'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.start,
                    children: [
                      _textField(
                        'upstream',
                        'upstream',
                        hint: 'http://127.0.0.1:8080',
                      ),
                      _textField('proxyTimeout', 'proxyTimeout', hint: '60s'),
                      if (_cfg.proxyCache)
                        _textField(
                          'proxyCacheTime',
                          'proxyCacheTime',
                          hint: '10m',
                        ),
                    ],
                  ),
                ],
                if (isPhp) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 0,
                    children: [_checkbox('fastcgiCache', 'fastcgiCache')],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _textField(
                        'fastcgi',
                        'fastcgi',
                        hint: 'unix:/run/php/php-fpm.sock',
                      ),
                      _textField('phpRoot', 'phpRoot'),
                      if (_cfg.fastcgiCache)
                        _textField(
                          'fastcgiCacheTime',
                          'fastcgiCacheTime',
                          hint: '15m',
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        ToolSection(
          title: _t('perf'),
          icon: Icons.speed_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 0,
                children: [
                  _checkbox('gzip', 'gzip'),
                  if (_cfg.gzip) _checkbox('gzipTypes', 'gzipTypes'),
                  _checkbox('cacheImmutable', 'cacheImmutable'),
                  _checkbox('sendfile', 'sendfile'),
                  _checkbox('openFileCache', 'openFileCache'),
                  _checkbox('gzipStatic', 'gzipStatic'),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_cfg.gzip)
                    SizedBox(
                      width: 130,
                      child: DropdownButtonFormField<String>(
                        initialValue: kGzipLevels.contains(_cfg.gzipLevel)
                            ? _cfg.gzipLevel
                            : '5',
                        decoration: InputDecoration(
                          labelText: _t('gzipLevel'),
                          isDense: true,
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          for (final lv in kGzipLevels)
                            DropdownMenuItem(
                              value: lv,
                              child: Text(
                                lv,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) _setField('gzipLevel', v);
                        },
                      ),
                    ),
                  _expiresSelect(),
                  _textField('keepaliveTimeout', 'keepaliveTimeout'),
                  _textField('clientMaxBody', 'clientMaxBody'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('security'),
          icon: Icons.security_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 0,
                children: [
                  _checkbox('serverTokensOff', 'serverTokensOff'),
                  _checkbox('denyHidden', 'denyHidden'),
                  _checkbox('denyBackup', 'denyBackup'),
                  _checkbox('securityHeaders', 'securityHeaders'),
                  _checkbox('denyUa', 'denyUa'),
                  _checkbox('limitMethods', 'limitMethods'),
                  _checkbox('basicAuth', 'basicAuth'),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  if (_cfg.basicAuth) _textField('authFile', 'authFile'),
                  _ipModeSelect(),
                  if (_cfg.ipMode != 'off') _textField('ipList', 'ipList'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('limits'),
          icon: Icons.traffic_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 0,
                children: [
                  _checkbox('limitReq', 'limitReq'),
                  if (_cfg.limitReq) _checkbox('limitNoDelay', 'limitNoDelay'),
                  _checkbox('limitConn', 'limitConn'),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_cfg.limitReq) _textField('limitRate', 'limitRate'),
                  if (_cfg.limitReq) _textField('limitBurst', 'limitBurst'),
                  if (_cfg.limitConn)
                    _textField('limitConnNum', 'limitConnNum'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('leechCors'),
          icon: Icons.link_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 0,
                children: [
                  _checkbox('antiLeech', 'antiLeech'),
                  _checkbox('cors', 'cors'),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (_cfg.antiLeech)
                    _textField('antiLeechDomains', 'antiLeechDomains'),
                  if (_cfg.cors) _textField('corsOrigin', 'corsOrigin'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ToolSection(
          title: _t('misc'),
          icon: Icons.settings_outlined,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _textField('redirectTo', 'redirectTo'),
              _textField('errorPage', 'errorPage'),
            ],
          ),
        ),
        if (invalid) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('invalidTitle'),
            icon: Icons.error_outline_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final code in plan.errors)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: ToolHint(
                      '· ${_t('err-$code')}',
                      tone: ToolHintTone.error,
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (!invalid && plan.warnings.isNotEmpty) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('warningsTitle'),
            icon: Icons.warning_amber_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final code in plan.warnings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '· ${_t('warn-$code')}',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: AppColors.warning,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (!invalid) ...[
          const SizedBox(height: 10),
          ToolSection(
            title: _t('configTitle'),
            icon: Icons.description_outlined,
            trailing: TextButton.icon(
              onPressed: () => copyToolText(context, plan.conf, _t('copied')),
              icon: const Icon(Icons.copy_rounded, size: 15),
              label: Text(_t('copyConfig')),
            ),
            child: SelectableText(
              plan.conf,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.45,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ToolSection(
            title: _t('deployTitle'),
            icon: Icons.terminal_rounded,
            child: SelectableText(
              plan.deploy.join('\n'),
              style: TextStyle(
                fontSize: 11.5,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
