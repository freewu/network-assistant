/// TLS 安全配置生成：为 Nginx / Apache 生成 TLS 配置并给出验证命令与风险提示。
library;

enum TlsProfile { modern, strict, compat, tls12 }

enum TlsRiskLevel { high, medium, low }

class TlsInput {
  const TlsInput({
    this.domains = 'example.com',
    this.port = '443',
    this.profile = TlsProfile.modern,
    this.certPath = '/etc/ssl/certs/fullchain.pem',
    this.keyPath = '/etc/ssl/private/privkey.pem',
    this.chainPath = '/etc/ssl/certs/chain.pem',
    this.redirect80 = true,
    this.http2 = true,
    this.hstsEnabled = true,
    this.hstsMaxAge = '31536000',
    this.hstsSubdomains = false,
    this.hstsPreload = false,
    this.ocsp = true,
    this.resolver = '223.5.5.5 119.29.29.29',
    this.mtls = false,
    this.mtlsCa = '/etc/ssl/certs/client-ca.pem',
  });

  final String domains;
  final String port;
  final TlsProfile profile;
  final String certPath;
  final String keyPath;
  final String chainPath;
  final bool redirect80;
  final bool http2;
  final bool hstsEnabled;
  final String hstsMaxAge;
  final bool hstsSubdomains;
  final bool hstsPreload;
  final bool ocsp;
  final String resolver;
  final bool mtls;
  final String mtlsCa;

  TlsInput copyWith({
    String? domains,
    String? port,
    TlsProfile? profile,
    String? certPath,
    String? keyPath,
    String? chainPath,
    bool? redirect80,
    bool? http2,
    bool? hstsEnabled,
    String? hstsMaxAge,
    bool? hstsSubdomains,
    bool? hstsPreload,
    bool? ocsp,
    String? resolver,
    bool? mtls,
    String? mtlsCa,
  }) => TlsInput(
    domains: domains ?? this.domains,
    port: port ?? this.port,
    profile: profile ?? this.profile,
    certPath: certPath ?? this.certPath,
    keyPath: keyPath ?? this.keyPath,
    chainPath: chainPath ?? this.chainPath,
    redirect80: redirect80 ?? this.redirect80,
    http2: http2 ?? this.http2,
    hstsEnabled: hstsEnabled ?? this.hstsEnabled,
    hstsMaxAge: hstsMaxAge ?? this.hstsMaxAge,
    hstsSubdomains: hstsSubdomains ?? this.hstsSubdomains,
    hstsPreload: hstsPreload ?? this.hstsPreload,
    ocsp: ocsp ?? this.ocsp,
    resolver: resolver ?? this.resolver,
    mtls: mtls ?? this.mtls,
    mtlsCa: mtlsCa ?? this.mtlsCa,
  );
}

const String kModernCiphers =
    'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:'
    'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:'
    'ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:'
    'DHE-RSA-AES128-GCM-SHA256:DHE-RSA-AES256-GCM-SHA384:'
    'DHE-RSA-CHACHA20-POLY1305';

const String kCompatCbcCiphers =
    'ECDHE-ECDSA-AES128-SHA256:ECDHE-RSA-AES128-SHA256:'
    'ECDHE-ECDSA-AES256-SHA384:ECDHE-RSA-AES256-SHA384:'
    'DHE-RSA-AES128-SHA256:DHE-RSA-AES256-SHA256:'
    'ECDHE-RSA-AES128-SHA:ECDHE-RSA-AES256-SHA';

const String kTls13Suites =
    'TLS_AES_256_GCM_SHA384:TLS_CHACHA20_POLY1305_SHA256:TLS_AES_128_GCM_SHA256';

const TlsInput kDefaultTlsInput = TlsInput();

class TlsPreset {
  const TlsPreset(this.key, this.labelKey, this.descKey, this.input);
  final String key;
  final String labelKey;
  final String descKey;
  final TlsInput input;
}

const List<TlsPreset> kTlsPresets = [
  TlsPreset('public', 'presetPublic', 'presetPublicDesc', kDefaultTlsInput),
  TlsPreset(
    'letsencrypt',
    'presetLetsEncrypt',
    'presetLetsEncryptDesc',
    TlsInput(
      domains: 'example.com, www.example.com',
      certPath: '/etc/letsencrypt/live/example.com/fullchain.pem',
      keyPath: '/etc/letsencrypt/live/example.com/privkey.pem',
      chainPath: '/etc/letsencrypt/live/example.com/chain.pem',
    ),
  ),
  TlsPreset(
    'mtls',
    'presetMtls',
    'presetMtlsDesc',
    TlsInput(
      domains: 'api.internal.example',
      certPath: '/etc/ssl/certs/internal-fullchain.pem',
      keyPath: '/etc/ssl/private/internal-privkey.pem',
      chainPath: '/etc/ssl/certs/internal-chain.pem',
      hstsEnabled: false,
      ocsp: false,
      mtls: true,
    ),
  ),
  TlsPreset(
    'strict',
    'presetStrict',
    'presetStrictDesc',
    TlsInput(
      profile: TlsProfile.strict,
      hstsMaxAge: '63072000',
      hstsSubdomains: true,
    ),
  ),
  TlsPreset(
    'compat',
    'presetCompat',
    'presetCompatDesc',
    TlsInput(profile: TlsProfile.compat, hstsMaxAge: '15552000'),
  ),
];

String tlsProfileLabelKey(TlsProfile p) => switch (p) {
  TlsProfile.modern => 'profileModern',
  TlsProfile.strict => 'profileStrict',
  TlsProfile.compat => 'profileCompat',
  TlsProfile.tls12 => 'profileTls12',
};

final RegExp _domainRe = RegExp(
  r'^(\*\.)?([A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,}$',
);

class ParsedDomains {
  const ParsedDomains(this.domains, this.invalid);
  final List<String> domains;
  final List<String> invalid;
}

ParsedDomains parseTlsDomains(String raw) {
  final domains = <String>[];
  final invalid = <String>[];
  for (final p
      in raw.trim().split(RegExp(r'[\s,]+')).where((s) => s.isNotEmpty)) {
    if (_domainRe.hasMatch(p)) {
      domains.add(p);
    } else {
      invalid.add(p);
    }
  }
  return ParsedDomains(domains, invalid);
}

bool _validIpv4(String s) {
  final parts = s.split('.');
  if (parts.length != 4) return false;
  for (final p in parts) {
    if (!RegExp(r'^\d{1,3}$').hasMatch(p)) return false;
    final n = int.parse(p);
    if (n < 0 || n > 255) return false;
  }
  return true;
}

bool _validIpv6(String s) =>
    s.contains(':') &&
    RegExp(r'^[0-9A-Fa-f:]+$').hasMatch(s) &&
    s.split('::').length <= 3;

bool isValidTlsIp(String s) => _validIpv4(s) || _validIpv6(s);

bool isAbsoluteTlsPath(String p) =>
    p.startsWith('/') && !RegExp(r'\s').hasMatch(p) && p.length > 1;

class ParsedResolvers {
  const ParsedResolvers(this.ips, this.invalid);
  final List<String> ips;
  final List<String> invalid;
}

ParsedResolvers parseTlsResolvers(String raw) {
  final ips = <String>[];
  final invalid = <String>[];
  for (final p in raw.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty)) {
    if (isValidTlsIp(p)) {
      ips.add(p);
    } else {
      invalid.add(p);
    }
  }
  return ParsedResolvers(ips, invalid);
}

List<String> validateTlsInput(TlsInput inp) {
  final errors = <String>[];
  final dom = parseTlsDomains(inp.domains);
  if (dom.domains.isEmpty && dom.invalid.isEmpty) errors.add('errDomainsEmpty');
  if (dom.invalid.isNotEmpty) errors.add('errDomainsInvalid');
  final port = int.tryParse(inp.port.trim());
  if (!RegExp(r'^\d+$').hasMatch(inp.port.trim()) ||
      port == null ||
      port < 1 ||
      port > 65535) {
    errors.add('errPort');
  }
  if (!isAbsoluteTlsPath(inp.certPath.trim())) errors.add('errCertPath');
  if (!isAbsoluteTlsPath(inp.keyPath.trim())) errors.add('errKeyPath');
  if (inp.certPath.trim().isNotEmpty &&
      inp.certPath.trim() == inp.keyPath.trim()) {
    errors.add('errSameCertKey');
  }
  if (inp.ocsp && !isAbsoluteTlsPath(inp.chainPath.trim())) {
    errors.add('errChainPath');
  }
  if (inp.mtls && !isAbsoluteTlsPath(inp.mtlsCa.trim())) {
    errors.add('errMtlsCa');
  }
  if (inp.ocsp) {
    final res = parseTlsResolvers(inp.resolver);
    if (res.ips.isEmpty && res.invalid.isEmpty) errors.add('errResolverEmpty');
    if (res.invalid.isNotEmpty) errors.add('errResolverInvalid');
  }
  if (inp.hstsEnabled) {
    final age = inp.hstsMaxAge.trim();
    final n = int.tryParse(age);
    if (!RegExp(r'^\d+$').hasMatch(age) || n == null || n <= 0) {
      errors.add('errHstsAge');
    } else if (inp.hstsPreload && (n < 31536000 || !inp.hstsSubdomains)) {
      errors.add('errPreload');
    }
  }
  return errors;
}

String _firstDomain(TlsInput inp) {
  final d = parseTlsDomains(inp.domains).domains;
  return d.isEmpty ? 'example.com' : d.first;
}

List<String> _allDomains(TlsInput inp) {
  final d = parseTlsDomains(inp.domains).domains;
  return d.isEmpty ? ['example.com'] : d;
}

String _safePort(TlsInput inp) {
  final n = int.tryParse(inp.port.trim());
  return n != null && n >= 1 && n <= 65535 ? '$n' : '443';
}

String _safeMaxAge(TlsInput inp) =>
    RegExp(r'^\d+$').hasMatch(inp.hstsMaxAge.trim())
    ? inp.hstsMaxAge.trim()
    : '31536000';

String _hstsValue(TlsInput inp) {
  var v = 'max-age=${_safeMaxAge(inp)}';
  if (inp.hstsSubdomains) v += '; includeSubDomains';
  if (inp.hstsPreload) v += '; preload';
  return v;
}

String _cipherList(TlsProfile p) => p == TlsProfile.compat
    ? '$kModernCiphers:$kCompatCbcCiphers'
    : kModernCiphers;

String buildTlsNginxConfig(TlsInput inp) {
  final domains = _allDomains(inp);
  final first = _firstDomain(inp);
  final port = _safePort(inp);
  final fileBase = first.replaceFirst(RegExp(r'^\*\.'), 'wildcard.');
  final lines = <String>[
    '# /etc/nginx/conf.d/$fileBase.conf',
    '# 由网工助手「TLS 安全配置生成器」生成',
    '# 配置档案：${tlsProfileLabelKey(inp.profile)}',
  ];
  if (inp.redirect80) {
    final target = port == '443'
        ? r'https://$host$request_uri'
        : 'https://\$host:$port\$request_uri';
    lines.addAll([
      'server {',
      '    listen 80;',
      '    listen [::]:80;',
      '    server_name ${domains.join(' ')};',
      '    return 301 $target;',
      '}',
    ]);
  }
  lines.addAll([
    'server {',
    '    listen $port ssl;',
    '    listen [::]:$port ssl;',
    if (inp.http2)
      '    http2 on;   # Nginx < 1.25.1 请删除本行，并将 listen 改为 listen $port ssl http2;',
    '    server_name ${domains.join(' ')};',
    '    ssl_certificate ${inp.certPath.trim().isEmpty ? '/etc/ssl/certs/fullchain.pem' : inp.certPath.trim()};',
    '    ssl_certificate_key ${inp.keyPath.trim().isEmpty ? '/etc/ssl/private/privkey.pem' : inp.keyPath.trim()};',
    '    # 协议与加密套件',
  ]);
  final p = inp.profile;
  final protocols = p == TlsProfile.strict
      ? 'TLSv1.3'
      : (p == TlsProfile.tls12 ? 'TLSv1.2' : 'TLSv1.2 TLSv1.3');
  lines.add('    ssl_protocols $protocols;');
  if (p != TlsProfile.strict) {
    lines.add("    ssl_ciphers '${_cipherList(p)}';");
    lines.add(
      '    ssl_prefer_server_ciphers ${p == TlsProfile.compat || p == TlsProfile.tls12 ? 'on' : 'off'};',
    );
  }
  lines.add('    ssl_ecdh_curve X25519:prime256v1:secp384r1;');
  if (p != TlsProfile.strict) {
    lines.add('    ssl_dhparam /etc/ssl/certs/dhparam.pem;   # 生成命令见「验证命令」标签页');
  }
  if (p != TlsProfile.tls12) {
    lines.add(
      '    # TLS 1.3 套件（OpenSSL 1.1.1+ 默认已启用强套件；Nginx 1.19.4+ 可取消下一行注释显式指定）',
    );
    lines.add('    # ssl_conf_command Ciphersuites $kTls13Suites;');
  }
  lines.addAll([
    '    # 会话缓存与票据',
    '    ssl_session_cache shared:SSL:10m;',
    '    ssl_session_timeout 1d;',
    '    ssl_session_tickets off;',
  ]);
  if (inp.ocsp) {
    final res = parseTlsResolvers(inp.resolver).ips;
    lines.addAll([
      '    # OCSP Stapling（需服务器可访问 CA 的 OCSP 响应）',
      '    ssl_stapling on;',
      '    ssl_stapling_verify on;',
      '    ssl_trusted_certificate ${inp.chainPath.trim().isEmpty ? '/etc/ssl/certs/chain.pem' : inp.chainPath.trim()};',
      '    resolver ${res.isEmpty ? '223.5.5.5 119.29.29.29' : res.join(' ')} valid=300s;',
      '    resolver_timeout 5s;',
    ]);
  } else {
    lines.add('    # OCSP Stapling 已关闭');
  }
  if (inp.hstsEnabled) {
    lines.add('    # HSTS（确认所有子域均支持 HTTPS 后再考虑 includeSubDomains / preload）');
    lines.add(
      '    add_header Strict-Transport-Security "${_hstsValue(inp)}" always;',
    );
  } else {
    lines.add('    # HSTS 已关闭');
  }
  if (inp.mtls) {
    lines.addAll([
      '    # 双向 TLS（mTLS，校验客户端证书）',
      '    ssl_client_certificate ${inp.mtlsCa.trim().isEmpty ? '/etc/ssl/certs/client-ca.pem' : inp.mtlsCa.trim()};',
      '    ssl_verify_client on;',
      '    ssl_verify_depth 2;',
    ]);
  }
  lines.addAll([
    '    location / {',
    '        # 在此放置你的反向代理或静态资源配置，例如：',
    '        # proxy_pass http://127.0.0.1:8080;',
    '        # proxy_set_header Host \$host;',
    '        # proxy_set_header X-Forwarded-Proto \$scheme;',
    '        # proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;',
    '    }',
    '}',
  ]);
  return lines.join('\n');
}

String buildTlsApacheConfig(TlsInput inp) {
  final domains = _allDomains(inp);
  final first = _firstDomain(inp);
  final rest = domains.skip(1).toList();
  final port = _safePort(inp);
  final fileBase = first.replaceFirst(RegExp(r'^\*\.'), 'wildcard.');
  final lines = <String>[
    '# /etc/apache2/sites-available/$fileBase.conf',
    '# 由网工助手「TLS 安全配置生成器」生成',
    '# 配置档案：${tlsProfileLabelKey(inp.profile)}',
  ];
  if (inp.redirect80) {
    final target = port == '443'
        ? 'https://$first\$request_uri'
        : 'https://$first:$port\$request_uri';
    lines.addAll([
      '<VirtualHost *:80>',
      '    ServerName $first',
      if (rest.isNotEmpty) '    ServerAlias ${rest.join(' ')}',
      '    Redirect permanent / $target',
      '</VirtualHost>',
    ]);
  }
  lines.addAll([
    '<VirtualHost *:$port>',
    '    ServerName $first',
    if (rest.isNotEmpty) '    ServerAlias ${rest.join(' ')}',
    '    SSLEngine on',
    '    SSLCertificateFile ${inp.certPath.trim().isEmpty ? '/etc/ssl/certs/fullchain.pem' : inp.certPath.trim()}',
    '    SSLCertificateKeyFile ${inp.keyPath.trim().isEmpty ? '/etc/ssl/private/privkey.pem' : inp.keyPath.trim()}',
    '    SSLCertificateChainFile ${inp.chainPath.trim().isEmpty ? '/etc/ssl/certs/chain.pem' : inp.chainPath.trim()}',
    '    # 协议与加密套件',
  ]);
  if (inp.profile == TlsProfile.strict) {
    lines.addAll([
      '    SSLProtocol -all +TLSv1.3',
      '    # TLS 1.3 套件由 OpenSSL 默认强套件管理，无需配置 SSLCipherSuite',
    ]);
  } else {
    final proto = inp.profile == TlsProfile.tls12
        ? '-all +TLSv1.2'
        : 'all -SSLv3 -TLSv1 -TLSv1.1';
    lines.addAll([
      '    SSLProtocol $proto',
      '    SSLCipherSuite ${_cipherList(inp.profile)}',
      '    SSLHonorCipherOrder ${inp.profile == TlsProfile.compat || inp.profile == TlsProfile.tls12 ? 'on' : 'off'}',
      '    SSLOpenSSLConfCmd DHParameters /etc/ssl/certs/dhparam.pem',
    ]);
  }
  lines.add('    SSLOpenSSLConfCmd Curves X25519:prime256v1:secp384r1');
  if (inp.http2) lines.add('    Protocols h2 http/1.1');
  lines.addAll([
    '    # 会话缓存与票据',
    '    SSLSessionCache shmcb:/var/cache/apache2/ssl_scache(512000)',
    '    SSLSessionCacheTimeout 86400',
    '    SSLSessionTickets off',
  ]);
  if (inp.ocsp) {
    lines.addAll([
      '    # OCSP Stapling',
      '    SSLUseStapling on',
      '    SSLStaplingCache shmcb:/var/run/ocsp(128000)',
      '    SSLStaplingResponderTimeout 5',
      '    SSLStaplingReturnResponderErrors off',
    ]);
  } else {
    lines.add('    # OCSP Stapling 已关闭');
  }
  if (inp.hstsEnabled) {
    lines.add('    # HSTS（确认所有子域均支持 HTTPS 后再考虑 includeSubDomains / preload）');
    lines.add(
      '    Header always set Strict-Transport-Security "${_hstsValue(inp)}"',
    );
  } else {
    lines.add('    # HSTS 已关闭');
  }
  if (inp.mtls) {
    lines.addAll([
      '    # 双向 TLS（mTLS，校验客户端证书）',
      '    SSLVerifyClient require',
      '    SSLVerifyDepth 2',
      '    SSLCACertificateFile ${inp.mtlsCa.trim().isEmpty ? '/etc/ssl/certs/client-ca.pem' : inp.mtlsCa.trim()}',
    ]);
  }
  lines.addAll([
    '    # 在此放置你的站点配置，例如：',
    '    # DocumentRoot /var/www/html',
    '    # ProxyPass / http://127.0.0.1:8080/',
    '</VirtualHost>',
  ]);
  return lines.join('\n');
}

String buildTlsVerifyCommands(TlsInput inp) {
  final first = _firstDomain(inp);
  final port = _safePort(inp);
  final cert = inp.certPath.trim().isEmpty
      ? '/etc/ssl/certs/fullchain.pem'
      : inp.certPath.trim();
  final key = inp.keyPath.trim().isEmpty
      ? '/etc/ssl/private/privkey.pem'
      : inp.keyPath.trim();
  final tls12Line = inp.profile == TlsProfile.strict
      ? '（仅 TLS 1.3 档案，应失败）'
      : '（应成功）';
  final tls13Line = inp.profile == TlsProfile.tls12
      ? '（仅 TLS 1.2 档案，应失败）'
      : '（应成功）';
  return [
    '# 1. 生成 DHE 参数（DHE 套件需要，生成耗时较长属正常现象）',
    'openssl dhparam -out /etc/ssl/certs/dhparam.pem 2048',
    '# 2. 检查证书与私钥是否匹配（下方两行输出应一致）',
    'openssl x509 -noout -pubkey -in $cert | openssl sha256',
    'openssl pkey -pubout -in $key | openssl sha256',
    '# 3. 查看证书有效期与主体',
    'openssl x509 -in $cert -noout -dates -subject',
    '# 4. 校验 Nginx / Apache 配置语法并热加载',
    'sudo nginx -t && sudo systemctl reload nginx',
    'sudo apachectl configtest && sudo systemctl reload apache2',
    '# 5. 验证 TLS 1.2$tls12Line',
    'openssl s_client -connect $first:$port -servername $first -tls1_2 </dev/null',
    '# 6. 验证 TLS 1.3$tls13Line',
    'openssl s_client -connect $first:$port -servername $first -tls1_3 </dev/null',
    '# 7. 验证已禁用旧协议（TLS 1.0/1.1 应失败）',
    'openssl s_client -connect $first:$port -servername $first -tls1_1 </dev/null',
    '# 8. 验证 ALPN HTTP/2',
    'openssl s_client -connect $first:$port -servername $first -alpn h2 </dev/null',
    '# 9. 枚举协议与加密套件',
    'nmap --script ssl-enum-ciphers -p $port $first',
    '# 10. 使用 testssl.sh 全面检测',
    './testssl.sh $first:$port',
    '# 11. 使用 sslscan 检查',
    'sslscan $first:$port',
    '# 12. 检查 HSTS 响应头',
    'curl -sI https://$first:$port/ | grep -i strict-transport-security',
    '# 13. 检查 HTTP 跳转 HTTPS',
    'curl -sI http://$first/ | head -n 5',
    '# 14. 检查证书到期时间',
    'echo | openssl s_client -connect $first:$port -servername $first 2>/dev/null | openssl x509 -noout -enddate',
  ].join('\n');
}

class TlsRisk {
  const TlsRisk(this.level, this.key);
  final TlsRiskLevel level;
  final String key;
}

List<TlsRisk> checkTlsRisks(TlsInput inp) {
  final risks = <TlsRisk>[];
  if (inp.profile == TlsProfile.strict) {
    risks.add(const TlsRisk(TlsRiskLevel.medium, 'riskStrict'));
  }
  if (inp.profile == TlsProfile.compat) {
    risks.add(const TlsRisk(TlsRiskLevel.medium, 'riskCompat'));
  }
  if (inp.profile == TlsProfile.tls12) {
    risks.add(const TlsRisk(TlsRiskLevel.medium, 'riskTls12'));
  }
  if (!inp.hstsEnabled) {
    risks.add(const TlsRisk(TlsRiskLevel.medium, 'riskNoHsts'));
  } else if ((int.tryParse(_safeMaxAge(inp)) ?? 0) < 15552000) {
    risks.add(const TlsRisk(TlsRiskLevel.low, 'riskShortHsts'));
  }
  if (inp.hstsEnabled && inp.hstsPreload) {
    risks.add(const TlsRisk(TlsRiskLevel.medium, 'riskPreload'));
  }
  if (inp.hstsEnabled && inp.hstsSubdomains) {
    risks.add(const TlsRisk(TlsRiskLevel.low, 'riskSubdomains'));
  }
  if (inp.mtls) {
    risks.add(const TlsRisk(TlsRiskLevel.low, 'riskMtls'));
  }
  if (!inp.ocsp) {
    risks.add(const TlsRisk(TlsRiskLevel.low, 'riskNoOcsp'));
  }
  if (!inp.redirect80) {
    risks.add(const TlsRisk(TlsRiskLevel.low, 'riskNoRedirect'));
  }
  return risks;
}

TlsRiskLevel overallTlsRisk(List<TlsRisk> risks) {
  if (risks.any((r) => r.level == TlsRiskLevel.high)) return TlsRiskLevel.high;
  if (risks.any((r) => r.level == TlsRiskLevel.medium)) {
    return TlsRiskLevel.medium;
  }
  return TlsRiskLevel.low;
}
