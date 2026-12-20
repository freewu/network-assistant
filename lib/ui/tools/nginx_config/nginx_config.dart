/// nginx 站点配置生成器（纯 Dart）。
library;

class NginxConfig {
  NginxConfig({
    this.siteName = 'example',
    this.serverName = 'example.com www.example.com',
    this.listenPort = '80',
    this.https = false,
    this.certFile = '/etc/nginx/ssl/example.com.crt',
    this.keyFile = '/etc/nginx/ssl/example.com.key',
    this.redirectHttps = true,
    this.http2 = true,
    this.root = '/var/www/example',
    this.index = 'index.html index.htm',
    this.charset = 'utf-8',
    this.accessLog = true,
    this.errorLog = true,
    this.mode = 'static',
    this.upstream = 'http://127.0.0.1:8080',
    this.keepHost = true,
    this.websocket = false,
    this.realIp = true,
    this.proxyTimeout = '60s',
    this.upstreamKeepalive = true,
    this.proxyCache = false,
    this.proxyCacheTime = '10m',
    this.fastcgi = 'unix:/run/php/php-fpm.sock',
    this.phpRoot = '/var/www/example',
    this.gzip = true,
    this.gzipLevel = '5',
    this.gzipTypes = true,
    this.expires = '30d',
    this.cacheImmutable = true,
    this.sendfile = true,
    this.keepaliveTimeout = '65',
    this.clientMaxBody = '20m',
    this.openFileCache = true,
    this.gzipStatic = false,
    this.fastcgiCache = false,
    this.fastcgiCacheTime = '15m',
    this.serverTokensOff = true,
    this.denyHidden = true,
    this.denyBackup = true,
    this.hsts = false,
    this.hstsMaxAge = '31536000',
    this.securityHeaders = true,
    this.antiLeech = false,
    this.antiLeechDomains = 'example.com',
    this.cors = false,
    this.corsOrigin = 'https://example.com',
    this.limitMethods = false,
    this.basicAuth = false,
    this.authFile = '/etc/nginx/.htpasswd',
    this.ipMode = 'off',
    this.ipList = '',
    this.limitReq = false,
    this.limitRate = '10r/s',
    this.limitBurst = '20',
    this.limitNoDelay = true,
    this.limitConn = false,
    this.limitConnNum = '20',
    this.redirectTo = '',
    this.errorPage = '/404.html',
    this.denyUa = false,
  });

  String siteName;
  String serverName;
  String listenPort;
  bool https;
  String certFile;
  String keyFile;
  bool redirectHttps;
  bool http2;
  String root;
  String index;
  String charset;
  bool accessLog;
  bool errorLog;
  String mode;
  String upstream;
  bool keepHost;
  bool websocket;
  bool realIp;
  String proxyTimeout;
  bool upstreamKeepalive;
  bool proxyCache;
  String proxyCacheTime;
  String fastcgi;
  String phpRoot;
  bool gzip;
  String gzipLevel;
  bool gzipTypes;
  String expires;
  bool cacheImmutable;
  bool sendfile;
  String keepaliveTimeout;
  String clientMaxBody;
  bool openFileCache;
  bool gzipStatic;
  bool fastcgiCache;
  String fastcgiCacheTime;
  bool serverTokensOff;
  bool denyHidden;
  bool denyBackup;
  bool hsts;
  String hstsMaxAge;
  bool securityHeaders;
  bool antiLeech;
  String antiLeechDomains;
  bool cors;
  String corsOrigin;
  bool limitMethods;
  bool basicAuth;
  String authFile;
  String ipMode;
  String ipList;
  bool limitReq;
  String limitRate;
  String limitBurst;
  bool limitNoDelay;
  bool limitConn;
  String limitConnNum;
  String redirectTo;
  String errorPage;
  bool denyUa;

  Map<String, Object> toMap() => {
    'siteName': siteName,
    'serverName': serverName,
    'listenPort': listenPort,
    'https': https,
    'certFile': certFile,
    'keyFile': keyFile,
    'redirectHttps': redirectHttps,
    'http2': http2,
    'root': root,
    'index': index,
    'charset': charset,
    'accessLog': accessLog,
    'errorLog': errorLog,
    'mode': mode,
    'upstream': upstream,
    'keepHost': keepHost,
    'websocket': websocket,
    'realIp': realIp,
    'proxyTimeout': proxyTimeout,
    'upstreamKeepalive': upstreamKeepalive,
    'proxyCache': proxyCache,
    'proxyCacheTime': proxyCacheTime,
    'fastcgi': fastcgi,
    'phpRoot': phpRoot,
    'gzip': gzip,
    'gzipLevel': gzipLevel,
    'gzipTypes': gzipTypes,
    'expires': expires,
    'cacheImmutable': cacheImmutable,
    'sendfile': sendfile,
    'keepaliveTimeout': keepaliveTimeout,
    'clientMaxBody': clientMaxBody,
    'openFileCache': openFileCache,
    'gzipStatic': gzipStatic,
    'fastcgiCache': fastcgiCache,
    'fastcgiCacheTime': fastcgiCacheTime,
    'serverTokensOff': serverTokensOff,
    'denyHidden': denyHidden,
    'denyBackup': denyBackup,
    'hsts': hsts,
    'hstsMaxAge': hstsMaxAge,
    'securityHeaders': securityHeaders,
    'antiLeech': antiLeech,
    'antiLeechDomains': antiLeechDomains,
    'cors': cors,
    'corsOrigin': corsOrigin,
    'limitMethods': limitMethods,
    'basicAuth': basicAuth,
    'authFile': authFile,
    'ipMode': ipMode,
    'ipList': ipList,
    'limitReq': limitReq,
    'limitRate': limitRate,
    'limitBurst': limitBurst,
    'limitNoDelay': limitNoDelay,
    'limitConn': limitConn,
    'limitConnNum': limitConnNum,
    'redirectTo': redirectTo,
    'errorPage': errorPage,
    'denyUa': denyUa,
  };

  static NginxConfig fromMap(Map<String, dynamic> m) {
    final c = NginxConfig();
    String str(String k, String cur) => m[k] is String ? m[k] as String : cur;
    bool boo(String k, bool cur) => m[k] is bool ? m[k] as bool : cur;
    c.siteName = str('siteName', c.siteName);
    c.serverName = str('serverName', c.serverName);
    c.listenPort = str('listenPort', c.listenPort);
    c.https = boo('https', c.https);
    c.certFile = str('certFile', c.certFile);
    c.keyFile = str('keyFile', c.keyFile);
    c.redirectHttps = boo('redirectHttps', c.redirectHttps);
    c.http2 = boo('http2', c.http2);
    c.root = str('root', c.root);
    c.index = str('index', c.index);
    c.charset = str('charset', c.charset);
    c.accessLog = boo('accessLog', c.accessLog);
    c.errorLog = boo('errorLog', c.errorLog);
    c.mode = str('mode', c.mode);
    c.upstream = str('upstream', c.upstream);
    c.keepHost = boo('keepHost', c.keepHost);
    c.websocket = boo('websocket', c.websocket);
    c.realIp = boo('realIp', c.realIp);
    c.proxyTimeout = str('proxyTimeout', c.proxyTimeout);
    c.upstreamKeepalive = boo('upstreamKeepalive', c.upstreamKeepalive);
    c.proxyCache = boo('proxyCache', c.proxyCache);
    c.proxyCacheTime = str('proxyCacheTime', c.proxyCacheTime);
    c.fastcgi = str('fastcgi', c.fastcgi);
    c.phpRoot = str('phpRoot', c.phpRoot);
    c.gzip = boo('gzip', c.gzip);
    c.gzipLevel = str('gzipLevel', c.gzipLevel);
    c.gzipTypes = boo('gzipTypes', c.gzipTypes);
    c.expires = str('expires', c.expires);
    c.cacheImmutable = boo('cacheImmutable', c.cacheImmutable);
    c.sendfile = boo('sendfile', c.sendfile);
    c.keepaliveTimeout = str('keepaliveTimeout', c.keepaliveTimeout);
    c.clientMaxBody = str('clientMaxBody', c.clientMaxBody);
    c.openFileCache = boo('openFileCache', c.openFileCache);
    c.gzipStatic = boo('gzipStatic', c.gzipStatic);
    c.fastcgiCache = boo('fastcgiCache', c.fastcgiCache);
    c.fastcgiCacheTime = str('fastcgiCacheTime', c.fastcgiCacheTime);
    c.serverTokensOff = boo('serverTokensOff', c.serverTokensOff);
    c.denyHidden = boo('denyHidden', c.denyHidden);
    c.denyBackup = boo('denyBackup', c.denyBackup);
    c.hsts = boo('hsts', c.hsts);
    c.hstsMaxAge = str('hstsMaxAge', c.hstsMaxAge);
    c.securityHeaders = boo('securityHeaders', c.securityHeaders);
    c.antiLeech = boo('antiLeech', c.antiLeech);
    c.antiLeechDomains = str('antiLeechDomains', c.antiLeechDomains);
    c.cors = boo('cors', c.cors);
    c.corsOrigin = str('corsOrigin', c.corsOrigin);
    c.limitMethods = boo('limitMethods', c.limitMethods);
    c.basicAuth = boo('basicAuth', c.basicAuth);
    c.authFile = str('authFile', c.authFile);
    c.ipMode = str('ipMode', c.ipMode);
    c.ipList = str('ipList', c.ipList);
    c.limitReq = boo('limitReq', c.limitReq);
    c.limitRate = str('limitRate', c.limitRate);
    c.limitBurst = str('limitBurst', c.limitBurst);
    c.limitNoDelay = boo('limitNoDelay', c.limitNoDelay);
    c.limitConn = boo('limitConn', c.limitConn);
    c.limitConnNum = str('limitConnNum', c.limitConnNum);
    c.redirectTo = str('redirectTo', c.redirectTo);
    c.errorPage = str('errorPage', c.errorPage);
    c.denyUa = boo('denyUa', c.denyUa);
    return c;
  }
}

const List<String> kNginxModes = ['static', 'spa', 'php', 'proxy'];
const List<String> kNginxModeKeys = [
  'modeStatic',
  'modeSpa',
  'modePhp',
  'modeProxy',
];
const List<String> kNginxIpModes = ['off', 'allow', 'deny'];
const List<String> kNginxIpModeKeys = ['ipOff', 'ipAllow', 'ipDeny'];
const List<String> kGzipLevels = ['1', '2', '3', '4', '5', '6', '7', '8', '9'];
const List<String> kExpiresOptions = ['1h', '1d', '7d', '30d', '180d', '1y'];

class NginxPreset {
  const NginxPreset(this.nameKey, this.descKey, this.patch);

  final String nameKey;
  final String descKey;
  final Map<String, Object> patch;
}

const List<NginxPreset> kNginxPresets = [
  NginxPreset('presetStatic', 'presetStaticDesc', {
    'mode': 'static',
    'https': false,
    'gzip': true,
    'gzipTypes': true,
    'expires': '30d',
    'cacheImmutable': true,
    'securityHeaders': true,
    'serverTokensOff': true,
    'denyHidden': true,
    'denyBackup': true,
    'sendfile': true,
    'openFileCache': true,
    'keepaliveTimeout': '65',
    'clientMaxBody': '20m',
  }),
  NginxPreset('presetSpa', 'presetSpaDesc', {
    'mode': 'spa',
    'root': '/var/www/spa',
    'index': 'index.html',
    'expires': '30d',
    'cacheImmutable': true,
    'gzip': true,
    'gzipTypes': true,
    'clientMaxBody': '50m',
  }),
  NginxPreset('presetPhp', 'presetPhpDesc', {
    'mode': 'php',
    'root': '/var/www/wordpress',
    'index': 'index.php index.html',
    'fastcgi': 'unix:/run/php/php-fpm.sock',
    'phpRoot': '/var/www/wordpress',
    'fastcgiCache': true,
    'fastcgiCacheTime': '15m',
    'clientMaxBody': '64m',
    'denyHidden': true,
    'denyBackup': true,
  }),
  NginxPreset('presetProxy', 'presetProxyDesc', {
    'mode': 'proxy',
    'upstream': 'http://127.0.0.1:8080',
    'keepHost': true,
    'websocket': true,
    'realIp': true,
    'upstreamKeepalive': true,
    'proxyTimeout': '120s',
    'clientMaxBody': '100m',
    'proxyCache': false,
  }),
  NginxPreset('presetHttps', 'presetHttpsDesc', {
    'https': true,
    'redirectHttps': true,
    'http2': true,
    'hsts': true,
    'hstsMaxAge': '31536000',
    'securityHeaders': true,
    'gzip': true,
  }),
  NginxPreset('presetAntiLeech', 'presetAntiLeechDesc', {
    'mode': 'static',
    'antiLeech': true,
    'antiLeechDomains': 'example.com www.example.com',
    'expires': '30d',
    'cacheImmutable': true,
    'gzipStatic': true,
  }),
  NginxPreset('presetCors', 'presetCorsDesc', {
    'mode': 'proxy',
    'upstream': 'http://127.0.0.1:3000',
    'realIp': true,
    'keepHost': true,
    'cors': true,
    'corsOrigin': '*',
    'limitMethods': true,
    'proxyCache': false,
  }),
];

void applyNginxPreset(NginxConfig c, NginxPreset p) {
  final map = c.toMap();
  for (final e in p.patch.entries) {
    map[e.key] = e.value;
  }
  final next = NginxConfig.fromMap(map);
  c
    ..siteName = next.siteName
    ..serverName = next.serverName
    ..listenPort = next.listenPort
    ..https = next.https
    ..certFile = next.certFile
    ..keyFile = next.keyFile
    ..redirectHttps = next.redirectHttps
    ..http2 = next.http2
    ..root = next.root
    ..index = next.index
    ..charset = next.charset
    ..accessLog = next.accessLog
    ..errorLog = next.errorLog
    ..mode = next.mode
    ..upstream = next.upstream
    ..keepHost = next.keepHost
    ..websocket = next.websocket
    ..realIp = next.realIp
    ..proxyTimeout = next.proxyTimeout
    ..upstreamKeepalive = next.upstreamKeepalive
    ..proxyCache = next.proxyCache
    ..proxyCacheTime = next.proxyCacheTime
    ..fastcgi = next.fastcgi
    ..phpRoot = next.phpRoot
    ..gzip = next.gzip
    ..gzipLevel = next.gzipLevel
    ..gzipTypes = next.gzipTypes
    ..expires = next.expires
    ..cacheImmutable = next.cacheImmutable
    ..sendfile = next.sendfile
    ..keepaliveTimeout = next.keepaliveTimeout
    ..clientMaxBody = next.clientMaxBody
    ..openFileCache = next.openFileCache
    ..gzipStatic = next.gzipStatic
    ..fastcgiCache = next.fastcgiCache
    ..fastcgiCacheTime = next.fastcgiCacheTime
    ..serverTokensOff = next.serverTokensOff
    ..denyHidden = next.denyHidden
    ..denyBackup = next.denyBackup
    ..hsts = next.hsts
    ..hstsMaxAge = next.hstsMaxAge
    ..securityHeaders = next.securityHeaders
    ..antiLeech = next.antiLeech
    ..antiLeechDomains = next.antiLeechDomains
    ..cors = next.cors
    ..corsOrigin = next.corsOrigin
    ..limitMethods = next.limitMethods
    ..basicAuth = next.basicAuth
    ..authFile = next.authFile
    ..ipMode = next.ipMode
    ..ipList = next.ipList
    ..limitReq = next.limitReq
    ..limitRate = next.limitRate
    ..limitBurst = next.limitBurst
    ..limitNoDelay = next.limitNoDelay
    ..limitConn = next.limitConn
    ..limitConnNum = next.limitConnNum
    ..redirectTo = next.redirectTo
    ..errorPage = next.errorPage
    ..denyUa = next.denyUa;
}

bool _isPort(String v) =>
    RegExp(r'^\d{1,5}$').hasMatch(v.trim()) &&
    int.parse(v.trim()) >= 1 &&
    int.parse(v.trim()) <= 65535;
bool _isAbsPath(String v) => v.startsWith('/');
bool _isSize(String v) =>
    RegExp(r'^\d+[kmg]?$', caseSensitive: false).hasMatch(v.trim());
bool _isTime(String v) =>
    RegExp(r'^\d+(ms|s|m|h|d)?$', caseSensitive: false).hasMatch(v.trim());
bool _isDuration(String v) =>
    RegExp(r'^\d+(ms|s|m|h|d)$', caseSensitive: false).hasMatch(v.trim());
bool _isRate(String v) => RegExp(r'^\d+r\/[sm]$').hasMatch(v.trim());

bool _isIpv4(String v) {
  final m = RegExp(
    r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})(?:\/(\d{1,2}))?$',
  ).firstMatch(v);
  if (m == null) return false;
  for (var i = 1; i <= 4; i++) {
    if (int.parse(m.group(i)!) > 255) return false;
  }
  final prefix = m.group(5);
  return prefix == null || int.parse(prefix) <= 32;
}

bool isValidNginxIpEntry(String v) {
  final s = v.trim();
  if (s == 'all' || s == 'localhost') return true;
  if (_isIpv4(s)) return true;
  return RegExp(r'^[0-9a-fA-F:]{2,45}(?:\/\d{1,3})?$').hasMatch(s) &&
      s.contains(':');
}

bool isValidNginxSiteName(String v) =>
    RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(v.trim());

bool isValidNginxServerName(String v) {
  final list = v
      .trim()
      .split(RegExp(r'\s+'))
      .where((x) => x.isNotEmpty)
      .toList();
  if (list.isEmpty) return false;
  return list.every(
    (n) => n == '_' || RegExp(r'^~?\^?[\w.*:/-]+$').hasMatch(n),
  );
}

bool isValidNginxUpstream(String v) => RegExp(
  r'^(https?:\/\/[A-Za-z0-9_.-]+(:\d{1,5})?|unix:\/.+)$',
).hasMatch(v.trim());

bool isValidNginxFastcgi(String v) =>
    RegExp(r'^unix:\/.+$').hasMatch(v.trim()) ||
    RegExp(r'^[A-Za-z0-9_.-]+:\d{1,5}$').hasMatch(v.trim());

List<String> parseNginxUpstreams(String v) => v
    .split('\n')
    .map((l) => l.trim())
    .where((l) => l.isNotEmpty && !l.startsWith('#'))
    .toList();

List<String> parseNginxIpList(String v) => v
    .split('\n')
    .map((l) => l.trim())
    .where((l) => l.isNotEmpty && !l.startsWith('#'))
    .toList();

String safeNginxName(NginxConfig c) {
  final n = c.siteName.trim().replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  return n.isEmpty ? 'site' : n;
}

List<String> validateNginx(NginxConfig c) {
  final errs = <String>[];
  if (c.siteName.trim().isEmpty) errs.add('site-name');
  if (c.serverName.trim().isEmpty) {
    errs.add('server-name');
  } else if (!isValidNginxServerName(c.serverName)) {
    errs.add('server-name-format');
  }
  if (!_isPort(c.listenPort)) errs.add('listen-port');
  if (c.https) {
    if (c.certFile.trim().isEmpty) {
      errs.add('https-cert');
    } else if (!_isAbsPath(c.certFile.trim())) {
      errs.add('https-cert-path');
    }
    if (c.keyFile.trim().isEmpty) {
      errs.add('https-key');
    } else if (!_isAbsPath(c.keyFile.trim())) {
      errs.add('https-key-path');
    }
  }
  if (c.redirectTo.trim().isNotEmpty &&
      !RegExp(
        r'^https?:\/\/[A-Za-z0-9_.:-]+(\/[A-Za-z0-9_\-./]*)?$',
      ).hasMatch(c.redirectTo.trim())) {
    errs.add('redirect-to');
  }
  if (c.mode != 'proxy') {
    if (c.root.trim().isEmpty) {
      errs.add('root');
    } else if (!_isAbsPath(c.root.trim())) {
      errs.add('root-path');
    }
  }
  if (c.mode == 'proxy') {
    final ups = parseNginxUpstreams(c.upstream);
    if (ups.isEmpty) {
      errs.add('upstream');
    } else if (ups.any((u) => !isValidNginxUpstream(u))) {
      errs.add('upstream-format');
    }
    if (!_isTime(c.proxyTimeout)) errs.add('proxy-timeout');
    if (c.proxyCache && !_isDuration(c.proxyCacheTime)) {
      errs.add('proxy-cache-time');
    }
  }
  if (c.mode == 'php') {
    if (c.fastcgi.trim().isEmpty) {
      errs.add('fastcgi');
    } else if (!isValidNginxFastcgi(c.fastcgi)) {
      errs.add('fastcgi-format');
    }
    if (c.phpRoot.trim().isEmpty) {
      errs.add('php-root');
    } else if (!_isAbsPath(c.phpRoot.trim())) {
      errs.add('php-root-path');
    }
    if (c.fastcgiCache && !_isDuration(c.fastcgiCacheTime)) {
      errs.add('fastcgi-cache-time');
    }
  }
  if (c.gzip) {
    if (!RegExp(r'^[1-9]$').hasMatch(c.gzipLevel.trim())) {
      errs.add('gzip-level');
    }
  }
  if (c.expires.isNotEmpty && !_isDuration(c.expires)) {
    errs.add('expires-format');
  }
  if (c.charset.trim().isNotEmpty &&
      !RegExp(r'^[\w-]+$').hasMatch(c.charset.trim())) {
    errs.add('charset-format');
  }
  if (c.index.trim().isNotEmpty &&
      !RegExp(r'^[\w.-]+(\s+[\w.-]+)*$').hasMatch(c.index.trim())) {
    errs.add('index-format');
  }
  if (c.keepaliveTimeout.isNotEmpty && !_isTime(c.keepaliveTimeout)) {
    errs.add('keepalive-timeout');
  }
  if (c.clientMaxBody.isNotEmpty && !_isSize(c.clientMaxBody)) {
    errs.add('client-max-body');
  }
  if (c.hsts) {
    if (!c.https) errs.add('hsts-needs-https');
    if (!RegExp(r'^\d+$').hasMatch(c.hstsMaxAge.trim())) {
      errs.add('hsts-max-age');
    }
  }
  if (c.antiLeech && c.antiLeechDomains.trim().isEmpty) {
    errs.add('anti-leech-domains');
  }
  if (c.cors && c.corsOrigin.trim().isEmpty) errs.add('cors-origin');
  if (c.basicAuth) {
    if (c.authFile.trim().isEmpty) {
      errs.add('auth-file');
    } else if (!_isAbsPath(c.authFile.trim())) {
      errs.add('auth-file-path');
    }
  }
  if (c.ipMode != 'off') {
    final list = parseNginxIpList(c.ipList);
    if (list.isEmpty) {
      errs.add('ip-list');
    } else if (list.any((ip) => !isValidNginxIpEntry(ip))) {
      errs.add('ip-list-format');
    }
  }
  if (c.limitReq) {
    if (!_isRate(c.limitRate)) errs.add('limit-rate');
    if (c.limitBurst.isNotEmpty &&
        !RegExp(r'^\d+$').hasMatch(c.limitBurst.trim())) {
      errs.add('limit-burst');
    }
  }
  if (c.limitConn && !RegExp(r'^\d+$').hasMatch(c.limitConnNum.trim())) {
    errs.add('limit-conn');
  }
  if (c.errorPage.trim().isNotEmpty && !_isAbsPath(c.errorPage.trim())) {
    errs.add('error-page-path');
  }
  return errs;
}

List<String> nginxWarnings(NginxConfig c, List<String> errors) {
  if (errors.isNotEmpty) return [];
  final ws = <String>['need-include', 'need-reload'];
  if (safeNginxName(c) != c.siteName.trim()) ws.add('site-name-sanitized');
  if (c.limitReq ||
      c.limitConn ||
      c.proxyCache ||
      c.fastcgiCache ||
      c.mode == 'proxy') {
    ws.add('http-context');
  }
  if (c.proxyCache || c.fastcgiCache) ws.add('cache-dir');
  if (c.securityHeaders &&
      c.mode != 'proxy' &&
      c.expires.isNotEmpty &&
      c.cacheImmutable) {
    ws.add('reset-headers');
  }
  if (c.https && c.hsts) ws.add('hsts-once');
  if (c.mode == 'spa') ws.add('spa-fallback');
  if (c.mode == 'proxy' && c.realIp) ws.add('proxy-real-ip');
  if (c.mode == 'php') ws.add('php-socket');
  if (c.ipMode == 'allow') ws.add('ip-allow-order');
  if (c.antiLeech) ws.add('anti-leech-none');
  if (c.antiLeech && c.expires.isEmpty) ws.add('anti-leech-no-expires');
  if (c.https && !c.redirectHttps) ws.add('http-not-redirect');
  if (c.gzipStatic) ws.add('gzip-static-need-files');
  return ws;
}

class NginxPlan {
  const NginxPlan({
    required this.errors,
    required this.warnings,
    required this.fileName,
    required this.conf,
    required this.deploy,
  });

  final List<String> errors;
  final List<String> warnings;
  final String fileName;
  final String conf;
  final List<String> deploy;
}

const String _imgExt = 'jpg|jpeg|png|gif|webp|avif|svg|ico|bmp';
const String _mediaExt = 'mp4|webm|flv|mp3|m4a';
const String _codeExt = 'css|js|mjs|map|woff|woff2|ttf|otf|eot';
const String _backupExt =
    'bak|old|sql|zip|tar|gz|tgz|log|ini|conf|swp|swo|orig|save';
const String _gzipTypes =
    'text/plain text/css text/xml text/javascript application/javascript application/json application/xml application/rss+xml image/svg+xml font/ttf font/otf application/vnd.ms-fontobject';
const String _tlsCiphers =
    'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305';

List<String> _cacheLocation(
  String ext,
  NginxConfig c, [
  String indent = '    ',
]) {
  final out = <String>['${indent}location ~* \\.($ext)\$ {'];
  out.add('$indent    expires ${c.expires};');
  if (c.cacheImmutable) {
    out.add('$indent    add_header Cache-Control "public, immutable";');
  }
  if (c.gzipStatic) out.add('$indent    gzip_static on;');
  out.add('$indent    access_log off;');
  out.add('$indent}');
  return out;
}

String _nginxHeader(String fileName) => [
  '# ============================================================',
  '# $fileName — 由 MagicTools「nginx 配置」生成',
  '# 1. 保存为 $fileName, 放入 vhost 目录 (如 /etc/nginx/vhost/)',
  '# 2. 确认 nginx.conf 的 http {} 块中已包含: include /etc/nginx/vhost/*.conf;',
  '# 3. 校验并平滑重载: nginx -t && nginx -s reload',
  '# ============================================================',
].join('\n');

List<String> _deployLines(String name, String fileName) => [
  '# 1. 把 $fileName 放到 vhost 目录 (按实际环境调整路径)',
  'sudo cp $fileName /etc/nginx/vhost/$fileName',
  '# 2. 确认主配置 http {} 块内已 include:',
  '#    include /etc/nginx/vhost/*.conf;',
  '# 3. 校验并平滑重载 (校验失败时按提示修配置, 不要直接重载)',
  'sudo nginx -t',
  'sudo nginx -s reload',
  '# 4. 查看访问 / 错误日志',
  'sudo tail -f /var/log/nginx/$name.access.log',
  'sudo tail -f /var/log/nginx/$name.error.log',
];

String _globalTips() => [
  '# ============================================================',
  '# 以下为 nginx.conf 主配置的性能优化建议 (取消注释前请确认上下文)',
  '# ============================================================',
  '# worker_processes auto;                        # main: 一般等于 CPU 核数',
  '# worker_rlimit_nofile 65535;                   # main: 单进程文件描述符上限',
  '# worker_connections 10240;                     # events: 单 worker 最大连接数',
  '# multi_accept on;                              # events: 一次接受多个新连接',
  '# use epoll;                                    # events: Linux 高效事件模型',
  '# sendfile on; tcp_nopush on; tcp_nodelay on;   # http: 零拷贝与小包优化',
  '# keepalive_timeout 65; keepalive_requests 1000; # http: 长连接复用',
  '# client_body_buffer_size 128k;                 # http: 请求体缓冲区',
  '# client_header_buffer_size 4k;                 # http: 请求头缓冲区',
  '# server_tokens off;                            # http: 隐藏版本号',
  '# gzip on; gzip_vary on; gzip_comp_level 5;     # http: 全局压缩 (server 已配则二选一)',
  '# proxy_cache_path /var/cache/nginx levels=1:2 keys_zone=global:100m max_size=10g inactive=60m use_temp_path=off;  # http: 全局代理缓存',
  '# open_file_cache max=10000 inactive=30s;       # http: 全局文件句柄缓存',
].join('\n');

NginxPlan buildNginxPlan(NginxConfig c) {
  final errors = validateNginx(c);
  final warnings = nginxWarnings(c, errors);
  final name = safeNginxName(c);
  final fileName = '$name.conf';
  if (errors.isNotEmpty) {
    return NginxPlan(
      errors: errors,
      warnings: warnings,
      fileName: fileName,
      conf: '',
      deploy: const [],
    );
  }
  final https = c.https;
  final sslPort = c.listenPort.trim() == '80' ? '443' : c.listenPort.trim();
  final httpPort = c.listenPort.trim();
  final serverNames = c.serverName.trim().split(RegExp(r'\s+')).join(' ');
  final firstIndex = c.index.trim().split(RegExp(r'\s+'))[0];
  final ups = parseNginxUpstreams(c.upstream);
  final http = <String>[];
  final servers = <String>[];

  if (c.limitReq) {
    http.add(
      'limit_req_zone \$binary_remote_addr zone=${name}_req:10m rate=${c.limitRate.trim()};',
    );
  }
  if (c.limitConn) {
    http.add('limit_conn_zone \$binary_remote_addr zone=${name}_conn:10m;');
  }
  if (c.proxyCache) {
    http.add(
      'proxy_cache_path /var/cache/nginx/$name levels=1:2 keys_zone=${name}_cache:10m max_size=1g inactive=60m use_temp_path=off;',
    );
  }
  if (c.fastcgiCache) {
    http.add(
      'fastcgi_cache_path /var/cache/nginx/${name}_fcgi levels=1:2 keys_zone=${name}_fcgi:10m max_size=512m inactive=60m use_temp_path=off;',
    );
  }
  if (c.mode == 'proxy') {
    http.add('upstream ${name}_backend {');
    for (final u in ups) {
      http.add('    server ${u.replaceFirst(RegExp(r'^https?:\/\/'), '')};');
    }
    if (c.upstreamKeepalive) http.add('    keepalive 32;');
    http.add('}');
  }

  if (https && c.redirectHttps) {
    final tlsHost = sslPort == '443'
        ? 'https://\$host'
        : 'https://\$host:$sslPort';
    servers.add(
      [
        'server {',
        '    # HTTP 跳转 HTTPS',
        '    listen 80;',
        '    listen [::]:80;',
        '    server_name $serverNames;',
        '    return 301 $tlsHost\$request_uri;',
        '}',
      ].join('\n'),
    );
  }

  final s = <String>[];
  if (https) {
    final flags = c.http2 ? ' ssl http2' : ' ssl';
    s.add('    listen $sslPort$flags;');
    s.add('    listen [::]:$sslPort$flags;');
  } else {
    s.add('    listen $httpPort;');
    s.add('    listen [::]:$httpPort;');
  }
  s.add('    server_name $serverNames;');

  String assemble(List<String> serverLines) {
    final httpBlock = http.isNotEmpty
        ? [
            '# ---- http 上下文 (upstream / 限流 zone / 缓存路径) ----',
            ...http,
          ].join('\n')
        : '';
    final conf = [
      _nginxHeader(fileName),
      httpBlock,
      servers.join('\n\n'),
      _globalTips(),
    ].where((x) => x.isNotEmpty).join('\n\n');
    return conf;
  }

  if (c.redirectTo.trim().isNotEmpty) {
    final target = c.redirectTo.trim().replaceFirst(RegExp(r'/+$'), '');
    s.add('');
    s.add('    # 整站 301 跳转到 $target');
    s.add('    return 301 $target\$request_uri;');
    servers.add(['server {', ...s, '}'].join('\n'));
    return NginxPlan(
      errors: errors,
      warnings: warnings,
      fileName: fileName,
      conf: assemble(servers),
      deploy: _deployLines(name, fileName),
    );
  }

  if (c.charset.trim().isNotEmpty) s.add('    charset ${c.charset.trim()};');
  if (c.accessLog) s.add('    access_log /var/log/nginx/$name.access.log;');
  if (c.errorLog) {
    s.add('    error_log /var/log/nginx/$name.error.log warn;');
  }
  s.add('    root ${c.root.trim()};');
  if (c.index.trim().isNotEmpty) s.add('    index ${c.index.trim()};');
  if (c.clientMaxBody.trim().isNotEmpty) {
    s.add('    client_max_body_size ${c.clientMaxBody.trim()};');
  }

  if (https) {
    s.addAll([
      '',
      '    # ---- HTTPS / TLS ----',
      '    ssl_certificate ${c.certFile.trim()};',
      '    ssl_certificate_key ${c.keyFile.trim()};',
      '    ssl_session_cache shared:${name}_ssl:10m;',
      '    ssl_session_timeout 10m;',
      '    ssl_session_tickets off;',
      '    ssl_protocols TLSv1.2 TLSv1.3;',
      '    ssl_ciphers $_tlsCiphers;',
      '    ssl_prefer_server_ciphers off;',
    ]);
  }

  final perf = <String>[];
  if (c.sendfile) {
    perf.addAll([
      '    sendfile on;',
      '    tcp_nopush on;',
      '    tcp_nodelay on;',
    ]);
  }
  if (c.keepaliveTimeout.trim().isNotEmpty) {
    perf.add('    keepalive_timeout ${c.keepaliveTimeout.trim()};');
    perf.add('    keepalive_requests 1000;');
  }
  if (c.openFileCache) {
    perf.addAll([
      '    open_file_cache max=10000 inactive=30s;',
      '    open_file_cache_valid 60s;',
      '    open_file_cache_min_uses 2;',
      '    open_file_cache_errors on;',
    ]);
  }
  if (c.gzip) {
    perf.addAll([
      '    gzip on;',
      '    gzip_vary on;',
      '    gzip_proxied any;',
      '    gzip_comp_level ${c.gzipLevel.trim()};',
      '    gzip_min_length 1k;',
      '    gzip_buffers 4 16k;',
      '    gzip_http_version 1.1;',
    ]);
    if (c.gzipTypes) perf.add('    gzip_types $_gzipTypes;');
  }
  s.add('');
  s.add('    # ---- 性能优化 (server 级) ----');
  s.addAll(perf);
  if (c.mode == 'proxy' && c.proxyCache) {
    s.addAll([
      '    proxy_cache ${name}_cache;',
      '    proxy_cache_valid 200 302 ${c.proxyCacheTime.trim()};',
      '    proxy_cache_valid 404 1m;',
      '    proxy_cache_use_stale error timeout updating http_500 http_502 http_503 http_504;',
      '    add_header X-Cache-Status \$upstream_cache_status always;',
    ]);
  }

  final sec = <String>[];
  if (c.serverTokensOff) sec.add('    server_tokens off;');
  if (c.securityHeaders) {
    sec.addAll([
      '    add_header X-Frame-Options SAMEORIGIN always;',
      '    add_header X-Content-Type-Options nosniff always;',
      '    add_header Referrer-Policy strict-origin-when-cross-origin always;',
      '    add_header X-Permitted-Cross-Domain-Policies none always;',
    ]);
  }
  if (https && c.hsts) {
    sec.add(
      '    add_header Strict-Transport-Security "max-age=${c.hstsMaxAge.trim()}; includeSubDomains" always;',
    );
  }
  if (c.limitReq) {
    final burst = c.limitBurst.trim().isEmpty ? '20' : c.limitBurst.trim();
    sec.add(
      '    limit_req zone=${name}_req burst=$burst${c.limitNoDelay ? ' nodelay' : ''};',
    );
  }
  if (c.limitConn) {
    sec.add('    limit_conn ${name}_conn ${c.limitConnNum.trim()};');
  }
  if (c.basicAuth) {
    sec.add('    auth_basic "Restricted";');
    sec.add('    auth_basic_user_file ${c.authFile.trim()};');
  }
  if (c.ipMode == 'allow') {
    for (final ip in parseNginxIpList(c.ipList)) {
      sec.add('    allow $ip;');
    }
    sec.add('    deny all;');
  } else if (c.ipMode == 'deny') {
    for (final ip in parseNginxIpList(c.ipList)) {
      sec.add('    deny $ip;');
    }
  }
  if (sec.isNotEmpty) {
    s.add('');
    s.add('    # ---- 安全加固 ----');
    s.addAll(sec);
  }

  final filters = <String>[];
  if (c.limitMethods) {
    final allow = c.cors ? 'GET|POST|HEAD|OPTIONS' : 'GET|POST|HEAD';
    filters.add('    if (\$request_method !~ ^($allow)\$) {');
    filters.add('        return 405;');
    filters.add('    }');
  }
  if (c.denyUa) {
    filters.add(
      '    if (\$http_user_agent ~* (SemrushBot|AhrefsBot|MJ12Bot|DotBot|PetalBot|Bytespider|ZoominfoBot)) {',
    );
    filters.add('        return 403;');
    filters.add('    }');
  }
  if (filters.isNotEmpty) {
    s.add('');
    s.add('    # ---- 请求过滤 ----');
    s.addAll(filters);
  }

  if (c.denyHidden || c.denyBackup) {
    s.add('');
    s.add('    # ---- 阻止访问敏感文件 ----');
    if (c.denyHidden) {
      s.addAll([
        '    location ^~ /.well-known/acme-challenge/ {',
        '        allow all;',
        '    }',
        '    location ~ /\\. {',
        '        deny all;',
        '        access_log off;',
        '    }',
      ]);
    }
    if (c.denyBackup) {
      s.add('    location ~* \\.($_backupExt)\$ {');
      s.add('        deny all;');
      s.add('        access_log off;');
      s.add('    }');
    }
  }

  s.add('');
  if (c.mode == 'static') {
    s.add('    location / {');
    s.add('        try_files \$uri \$uri/ =404;');
    s.add('    }');
  } else if (c.mode == 'spa') {
    s.add('    # 前端路由: 找不到的路径交给入口文件');
    s.add('    location / {');
    s.add('        try_files \$uri \$uri/ /$firstIndex;');
    s.add('    }');
  } else if (c.mode == 'php') {
    s.addAll([
      '    location / {',
      '        try_files \$uri \$uri/ /index.php?\$query_string;',
      '    }',
      '',
      '    location ~ \\.php\$ {',
      '        try_files \$uri =404;',
      '        fastcgi_pass ${c.fastcgi.trim()};',
      '        fastcgi_index index.php;',
      '        include fastcgi_params;',
      '        fastcgi_param SCRIPT_FILENAME ${c.phpRoot.trim().replaceFirst(RegExp(r'/+$'), '')}\$fastcgi_script_name;',
      '        fastcgi_read_timeout 300s;',
      '        fastcgi_buffers 16 16k;',
      '        fastcgi_buffer_size 32k;',
    ]);
    if (c.fastcgiCache) {
      s.addAll([
        '        fastcgi_cache ${name}_fcgi;',
        '        fastcgi_cache_valid 200 301 302 ${c.fastcgiCacheTime.trim()};',
        '        fastcgi_cache_use_stale error timeout invalid_header http_500;',
        '        add_header X-Fastcgi-Cache \$upstream_cache_status always;',
      ]);
    }
    s.add('    }');
  } else {
    s.addAll([
      '    location / {',
      '        proxy_pass http://${name}_backend;',
      '        proxy_http_version 1.1;',
      '        proxy_set_header Host ${c.keepHost ? '\$host' : '\$proxy_host'};',
    ]);
    if (c.realIp) {
      s.addAll([
        '        proxy_set_header X-Real-IP \$remote_addr;',
        '        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;',
        '        proxy_set_header X-Forwarded-Proto \$scheme;',
        '        proxy_set_header X-Forwarded-Host \$host;',
      ]);
    }
    if (c.websocket) {
      s.addAll([
        '        proxy_set_header Upgrade \$http_upgrade;',
        '        proxy_set_header Connection "upgrade";',
      ]);
    } else {
      s.add('        proxy_set_header Connection "";');
    }
    s.addAll([
      '        proxy_connect_timeout ${c.proxyTimeout.trim()};',
      '        proxy_send_timeout ${c.proxyTimeout.trim()};',
      '        proxy_read_timeout ${c.websocket ? '3600s' : c.proxyTimeout.trim()};',
      '        proxy_buffering on;',
      '        proxy_buffer_size 16k;',
      '        proxy_buffers 8 16k;',
      '    }',
    ]);
  }

  if (c.expires.isNotEmpty || c.antiLeech) {
    s.add('');
    s.add('    # ---- 静态资源缓存 ----');
    if (c.antiLeech) {
      s.add('    location ~* \\.($_imgExt|$_mediaExt)\$ {');
      s.add(
        '        valid_referers none blocked server_names ${c.antiLeechDomains.trim()};',
      );
      s.add('        if (\$invalid_referer) {');
      s.add('            return 403;');
      s.add('        }');
      if (c.expires.isNotEmpty) {
        s.add('        expires ${c.expires};');
        if (c.cacheImmutable) {
          s.add('        add_header Cache-Control "public, immutable";');
        }
      }
      if (c.gzipStatic) s.add('        gzip_static on;');
      s.add('        access_log off;');
      s.add('    }');
      if (c.expires.isNotEmpty) s.addAll(_cacheLocation(_codeExt, c));
    } else {
      s.addAll(_cacheLocation('$_imgExt|$_mediaExt|$_codeExt', c));
    }
  }

  if (c.cors) {
    final origin = c.corsOrigin.trim();
    final credentials = origin != '*';
    s.add('');
    s.add('    # ---- 跨域 (CORS) ----');
    s.add('    add_header Access-Control-Allow-Origin "$origin" always;');
    if (credentials) {
      s.add('    add_header Access-Control-Allow-Credentials "true" always;');
    }
    s.add('    if (\$request_method = OPTIONS) {');
    s.add('        add_header Access-Control-Allow-Origin "$origin" always;');
    s.add(
      '        add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, PATCH, OPTIONS" always;',
    );
    s.add(
      '        add_header Access-Control-Allow-Headers "Content-Type, Authorization, X-Requested-With" always;',
    );
    s.add('        add_header Access-Control-Max-Age "86400" always;');
    s.add('        return 204;');
    s.add('    }');
  }

  if (c.errorPage.trim().isNotEmpty) {
    s.add('');
    s.add('    error_page 404 ${c.errorPage.trim()};');
    s.add('    location = ${c.errorPage.trim()} {');
    s.add('        internal;');
    s.add('    }');
  }
  s.add('');
  s.addAll([
    '    location = /favicon.ico {',
    '        access_log off;',
    '        log_not_found off;',
    '    }',
  ]);
  servers.add(['server {', ...s, '}'].join('\n'));
  return NginxPlan(
    errors: errors,
    warnings: warnings,
    fileName: fileName,
    conf: assemble(servers),
    deploy: _deployLines(name, fileName),
  );
}
