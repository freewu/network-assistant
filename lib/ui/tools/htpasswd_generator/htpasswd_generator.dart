/// htpasswd 生成（纯 Dart 实现 MD5/APR1、SHA1、bcrypt）。
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'bcrypt_constants.dart';

const List<String> kHtpasswdMethods = ['bcrypt', 'apr1', 'sha1', 'plain'];
const List<String> kHtpasswdMethodLabels = [
  'methodBcrypt',
  'methodApr1',
  'methodSha1',
  'methodPlain',
];
const List<String> kHtpasswdMethodTips = [
  'tipBcrypt',
  'tipApr1',
  'tipSha1',
  'tipPlain',
];
const List<String> kHtpasswdMethodCmds = [
  'htpasswd -B -C {r}',
  'htpasswd -m',
  'htpasswd -s',
  'htpasswd -p',
];
const int kDefaultBcryptRounds = 10;
const int kBcryptRoundsMin = 4;
const int kBcryptRoundsMax = 15;
const String kHtpasswdForbiddenChars = ':\r\n';
const String kItOa64 =
    './0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

String randomHtpasswdSalt([int len = 8, Random? rng]) {
  final random = rng ?? Random.secure();
  final buf = StringBuffer();
  for (var i = 0; i < len; i++) {
    buf.write(kItOa64[random.nextInt(64)]);
  }
  return buf.toString();
}

int _u32(int v) => v & 0xffffffff;

int _rotl32(int x, int n) => _u32((_u32(x) << n) | (_u32(x) >>> (32 - n)));

int _add32(int a, int b) => _u32(_u32(a) + _u32(b));

const List<int> _md5S = [
  7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, //
  5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, //
  4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, //
  6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, //
];

final List<int> _md5K = List<int>.generate(64, (i) {
  final s = sin(i + 1).abs();
  return _u32((s * 4294967296.0).floor());
});

Uint8List md5Bytes(List<int> input) {
  final origLen = input.length;
  final bitLenLo = _u32(origLen * 8);
  final bitLenHi = _u32((origLen * 8) ~/ 4294967296);
  final padLen = (56 - (origLen % 64) + 64) % 64;
  final add = padLen == 0 ? 64 : padLen;
  final total = origLen + add + 8;
  final buf = Uint8List(total);
  buf.setRange(0, origLen, input);
  buf[origLen] = 0x80;
  final dv = ByteData.sublistView(buf);
  dv.setUint32(origLen + add, bitLenLo, Endian.little);
  dv.setUint32(origLen + add + 4, bitLenHi, Endian.little);

  var a0 = 0x67452301;
  var b0 = 0xefcdab89;
  var c0 = 0x98badcfe;
  var d0 = 0x10325476;

  final m = List<int>.filled(16, 0);
  for (var off = 0; off < total; off += 64) {
    for (var j = 0; j < 16; j++) {
      m[j] = dv.getUint32(off + j * 4, Endian.little);
    }
    var a = a0;
    var b = b0;
    var c = c0;
    var d = d0;
    for (var i = 0; i < 64; i++) {
      int f;
      int g;
      if (i < 16) {
        f = _u32((b & c) | (~b & d));
        g = i;
      } else if (i < 32) {
        f = _u32((d & b) | (~d & c));
        g = (5 * i + 1) % 16;
      } else if (i < 48) {
        f = _u32(b ^ c ^ d);
        g = (3 * i + 5) % 16;
      } else {
        f = _u32(c ^ (b | ~d));
        g = (7 * i) % 16;
      }
      final tmp = d;
      d = c;
      c = b;
      b = _add32(
        b,
        _rotl32(_add32(_add32(a, f), _add32(_md5K[i], m[g])), _md5S[i]),
      );
      a = tmp;
    }
    a0 = _add32(a0, a);
    b0 = _add32(b0, b);
    c0 = _add32(c0, c);
    d0 = _add32(d0, d);
  }

  final out = Uint8List(16);
  final odv = ByteData.sublistView(out);
  odv.setUint32(0, a0, Endian.little);
  odv.setUint32(4, b0, Endian.little);
  odv.setUint32(8, c0, Endian.little);
  odv.setUint32(12, d0, Endian.little);
  return out;
}

String _to64(int value, int count) {
  final buf = StringBuffer();
  var v = _u32(value);
  for (var i = 0; i < count; i++) {
    buf.write(kItOa64[v & 63]);
    v = v >>> 6;
  }
  return buf.toString();
}

List<int> _concat(List<List<int>> parts) {
  final out = <int>[];
  for (final p in parts) {
    out.addAll(p);
  }
  return out;
}

/// Apache MD5 crypt（`$apr1$`）。
String apr1Hash(String password, [String? salt]) {
  final pw = utf8.encode(password);
  final s = salt ?? randomHtpasswdSalt(8);
  if (!RegExp(r'^[./0-9A-Za-z]{1,8}$').hasMatch(s)) {
    throw ArgumentError('APR1 盐只能包含 1-8 个 [./0-9A-Za-z] 字符');
  }
  final saltBytes = utf8.encode(s);
  final magic = utf8.encode('\$apr1\$');
  final alt = md5Bytes(_concat([pw, saltBytes, pw]));

  final stream = <int>[];
  stream.addAll(pw);
  stream.addAll(magic);
  stream.addAll(saltBytes);
  var pl = pw.length;
  while (pl > 0) {
    final n = pl > 16 ? 16 : pl;
    for (var i = 0; i < n; i++) {
      stream.add(alt[i]);
    }
    pl -= 16;
  }
  for (var i = pw.length; i > 0; i = i >> 1) {
    stream.add(i % 2 == 1 ? 0 : pw[0]);
  }
  var finalDigest = md5Bytes(stream);

  for (var i = 0; i < 1000; i++) {
    final parts = <int>[];
    if (i % 2 == 0) {
      parts.addAll(finalDigest);
    } else {
      parts.addAll(pw);
    }
    if (i % 3 != 0) parts.addAll(saltBytes);
    if (i % 7 != 0) parts.addAll(pw);
    if (i % 2 == 0) {
      parts.addAll(pw);
    } else {
      parts.addAll(finalDigest);
    }
    finalDigest = md5Bytes(parts);
  }

  final d = finalDigest;
  final enc =
      _to64((d[0] << 16) | (d[6] << 8) | d[12], 4) +
      _to64((d[1] << 16) | (d[7] << 8) | d[13], 4) +
      _to64((d[2] << 16) | (d[8] << 8) | d[14], 4) +
      _to64((d[3] << 16) | (d[9] << 8) | d[15], 4) +
      _to64((d[4] << 16) | (d[10] << 8) | d[5], 4) +
      _to64(d[11], 2);
  return '\$apr1\$$s\$$enc';
}

/// SHA1 摘要。
Uint8List sha1Bytes(List<int> input) {
  final bitLen = input.length * 8;
  final padLen = (56 - (input.length + 1) % 64 + 64) % 64;
  final msg = Uint8List(input.length + 1 + padLen + 8);
  msg.setRange(0, input.length, input);
  msg[input.length] = 0x80;
  final dv = ByteData.sublistView(msg);
  dv.setUint32(msg.length - 8, (bitLen ~/ 4294967296) & 0xffffffff, Endian.big);
  dv.setUint32(msg.length - 4, bitLen & 0xffffffff, Endian.big);

  var h0 = 0x67452301;
  var h1 = 0xefcdab89;
  var h2 = 0x98badcfe;
  var h3 = 0x10325476;
  var h4 = 0xc3d2e1f0;
  final w = List<int>.filled(80, 0);
  for (var off = 0; off < msg.length; off += 64) {
    for (var i = 0; i < 16; i++) {
      w[i] = dv.getUint32(off + i * 4, Endian.big);
    }
    for (var i = 16; i < 80; i++) {
      w[i] = _rotl32(w[i - 3] ^ w[i - 8] ^ w[i - 14] ^ w[i - 16], 1);
    }
    var a = h0;
    var b = h1;
    var c = h2;
    var d = h3;
    var e = h4;
    for (var i = 0; i < 80; i++) {
      int f;
      int k;
      if (i < 20) {
        f = _u32((b & c) | (~b & d));
        k = 0x5a827999;
      } else if (i < 40) {
        f = _u32(b ^ c ^ d);
        k = 0x6ed9eba1;
      } else if (i < 60) {
        f = _u32((b & c) | (b & d) | (c & d));
        k = 0x8f1bbcdc;
      } else {
        f = _u32(b ^ c ^ d);
        k = 0xca62c1d6;
      }
      final temp = _add32(_add32(_rotl32(a, 5), f), _add32(_add32(e, k), w[i]));
      e = d;
      d = c;
      c = _rotl32(b, 30);
      b = a;
      a = temp;
    }
    h0 = _add32(h0, a);
    h1 = _add32(h1, b);
    h2 = _add32(h2, c);
    h3 = _add32(h3, d);
    h4 = _add32(h4, e);
  }
  final out = Uint8List(20);
  final odv = ByteData.sublistView(out);
  odv.setUint32(0, h0, Endian.big);
  odv.setUint32(4, h1, Endian.big);
  odv.setUint32(8, h2, Endian.big);
  odv.setUint32(12, h3, Endian.big);
  odv.setUint32(16, h4, Endian.big);
  return out;
}

String sha1Base64(String password) =>
    base64Encode(sha1Bytes(utf8.encode(password)));

// ---------------------------------------------------------------------------
// bcrypt (EksBlowfish)
// ---------------------------------------------------------------------------
const String _bcryptBase64 =
    './ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

String _bcryptEncode(List<int> data, int len) {
  final buf = StringBuffer();
  var off = 0;
  while (buf.length < len) {
    final c1 = data[off++] & 0xff;
    buf.write(_bcryptBase64[(c1 >> 2) & 0x3f]);
    if (buf.length >= len) break;
    var c2 = (c1 & 0x03) << 4;
    if (off >= data.length) {
      buf.write(_bcryptBase64[c2 & 0x3f]);
      break;
    }
    final b2 = data[off++] & 0xff;
    c2 |= (b2 >> 4) & 0x0f;
    buf.write(_bcryptBase64[c2 & 0x3f]);
    if (buf.length >= len) break;
    var c3 = (b2 & 0x0f) << 2;
    if (off >= data.length) {
      buf.write(_bcryptBase64[c3 & 0x3f]);
      break;
    }
    final b3 = data[off++] & 0xff;
    c3 |= (b3 >> 6) & 0x03;
    buf.write(_bcryptBase64[c3 & 0x3f]);
    buf.write(_bcryptBase64[b3 & 0x3f]);
  }
  return buf.toString();
}

class _Blowfish {
  final List<int> p = List<int>.from(kBcryptPInit);
  final List<int> s = List<int>.from(kBcryptSInit);

  int _f(int x) {
    final a = (x >>> 24) & 0xff;
    final b = (x >>> 16) & 0xff;
    final c = (x >>> 8) & 0xff;
    final d = x & 0xff;
    return _add32(_u32((s[a] + s[256 + b]) ^ s[512 + c]), s[768 + d]);
  }

  (int, int) _encipher(int l, int r) {
    var xl = _u32(l);
    var xr = _u32(r);
    for (var i = 0; i < 16; i++) {
      xl ^= p[i];
      xr ^= _f(xl);
      final t = xl;
      xl = xr;
      xr = t;
    }
    final t = xl;
    xl = xr;
    xr = t;
    xr ^= p[16];
    xl ^= p[17];
    return (xl, xr);
  }

  void _expandKey(List<int> key, List<int> salt) {
    final kl = key.length;
    var koff = 0;
    for (var i = 0; i < 18; i++) {
      var k = 0;
      for (var j = 0; j < 4; j++) {
        k = _u32((k << 8) | key[koff]);
        koff = (koff + 1) % kl;
      }
      p[i] ^= k;
    }
    var l = 0;
    var r = 0;
    var soff = 0;
    int nextSalt() {
      var v = 0;
      for (var j = 0; j < 4; j++) {
        v = _u32((v << 8) | salt[soff]);
        soff = (soff + 1) % salt.length;
      }
      return v;
    }

    for (var i = 0; i < 18; i += 2) {
      l ^= nextSalt();
      r ^= nextSalt();
      (l, r) = _encipher(l, r);
      p[i] = l;
      p[i + 1] = r;
    }
    for (var i = 0; i < 1024; i += 2) {
      l ^= nextSalt();
      r ^= nextSalt();
      (l, r) = _encipher(l, r);
      s[i] = l;
      s[i + 1] = r;
    }
  }
}

List<int> _magicWords(String text) {
  final bytes = ascii.encode(text);
  return [
    for (var i = 0; i < bytes.length; i += 4)
      (bytes[i] << 24) |
          (bytes[i + 1] << 16) |
          (bytes[i + 2] << 8) |
          bytes[i + 3],
  ];
}

/// bcrypt 加密，返回 `$2y$<cost>$<22位盐><31位哈希>`。
String bcryptHash(
  String password, {
  int rounds = kDefaultBcryptRounds,
  String? salt,
}) {
  final cost = rounds.clamp(kBcryptRoundsMin, kBcryptRoundsMax);
  final rawSalt = salt ?? _randomBcryptSalt();
  if (rawSalt.length != 22) {
    throw ArgumentError('bcrypt 盐必须是 22 个字符');
  }
  final saltBytes = List<int>.filled(16, 0);
  var si = 0;
  var bits = 0;
  var acc = 0;
  const decodeMap = _bcryptDecode;
  for (final ch in rawSalt.split('')) {
    final v = decodeMap[ch];
    if (v == null) throw ArgumentError('bcrypt 盐包含非法字符');
    acc = (acc << 6) | v;
    bits += 6;
    if (bits >= 8) {
      bits -= 8;
      saltBytes[si++] = (acc >> bits) & 0xff;
    }
  }
  var keyBytes = <int>[...utf8.encode(password)];
  if (keyBytes.length > 71) keyBytes = keyBytes.sublist(0, 71);
  keyBytes = [...keyBytes, 0];

  final bf = _Blowfish();
  bf._expandKey(keyBytes, saltBytes);
  final zero = List<int>.filled(16, 0);
  for (var i = 0; i < (1 << cost); i++) {
    bf._expandKey(keyBytes, zero);
    bf._expandKey(saltBytes, zero);
  }
  final cdata = _magicWords('OrpheanBeholderScryDoubt');
  for (var r = 0; r < 64; r++) {
    for (var i = 0; i < 6; i += 2) {
      final (l, rr) = bf._encipher(cdata[i], cdata[i + 1]);
      cdata[i] = l;
      cdata[i + 1] = rr;
    }
  }
  final outBytes = <int>[];
  for (final w in cdata) {
    outBytes.add((w >>> 24) & 0xff);
    outBytes.add((w >>> 16) & 0xff);
    outBytes.add((w >>> 8) & 0xff);
    outBytes.add(w & 0xff);
  }
  final hashText = _bcryptEncode(outBytes.sublist(0, 23), 31);
  return '\$2y\$${cost.toString().padLeft(2, '0')}\$$rawSalt$hashText';
}

String _randomBcryptSalt() {
  final rng = Random.secure();
  final buf = StringBuffer();
  for (var i = 0; i < 22; i++) {
    buf.write(_bcryptBase64[rng.nextInt(64)]);
  }
  return buf.toString();
}

const Map<String, int> _bcryptDecode = {
  '.': 0, '/': 1, 'A': 2, 'B': 3, 'C': 4, 'D': 5, 'E': 6, 'F': 7, //
  'G': 8, 'H': 9, 'I': 10, 'J': 11, 'K': 12, 'L': 13, 'M': 14, 'N': 15,
  'O': 16, 'P': 17, 'Q': 18, 'R': 19, 'S': 20, 'T': 21, 'U': 22, 'V': 23,
  'W': 24, 'X': 25, 'Y': 26, 'Z': 27, 'a': 28, 'b': 29, 'c': 30, 'd': 31,
  'e': 32, 'f': 33, 'g': 34, 'h': 35, 'i': 36, 'j': 37, 'k': 38, 'l': 39,
  'm': 40, 'n': 41, 'o': 42, 'p': 43, 'q': 44, 'r': 45, 's': 46, 't': 47,
  'u': 48, 'v': 49, 'w': 50, 'x': 51, 'y': 52, 'z': 53, '0': 54, '1': 55,
  '2': 56, '3': 57, '4': 58, '5': 59, '6': 60, '7': 61, '8': 62, '9': 63,
};

class HtpasswdOptions {
  const HtpasswdOptions({required this.method, this.rounds, this.salt});

  final String method;
  final int? rounds;
  final String? salt;
}

String _validatePart(String nameKey, String value) {
  if (value.isEmpty) return 'errEmpty:$nameKey';
  if (value.contains(':')) return 'errColon:$nameKey';
  if (value.contains('\n') || value.contains('\r')) {
    return 'errNewline:$nameKey';
  }
  return '';
}

String buildHtpasswdLine(
  String username,
  String password,
  HtpasswdOptions opts,
) {
  final uErr = _validatePart('username', username);
  if (uErr.isNotEmpty) throw FormatException(uErr);
  final pErr = _validatePart('password', password);
  if (pErr.isNotEmpty) throw FormatException(pErr);
  String hash;
  switch (opts.method) {
    case 'bcrypt':
      hash = bcryptHash(
        password,
        rounds: opts.rounds ?? kDefaultBcryptRounds,
        salt: opts.salt,
      );
    case 'apr1':
      hash = apr1Hash(password, opts.salt);
    case 'sha1':
      hash = '{SHA}${sha1Base64(password)}';
    case 'plain':
      hash = password;
    default:
      throw ArgumentError('errMethod');
  }
  return '$username:$hash';
}

String buildHtpasswdFile(List<String> lines) =>
    lines.isEmpty ? '' : '${lines.join('\n')}\n';
