/// SSH 密钥生成器：本地生成 OpenSSH 格式的 Ed25519 / RSA / ECDSA 密钥对。
///
/// 纯 Dart 实现（不依赖 Flutter 或第三方库），包含 SHA-256、Ed25519、
/// RSA 与 NIST P-256 / P-384 ECDSA 的密钥生成。
library;

import 'dart:convert';
import 'dart:math';

/// 密钥算法。
const List<String> kSshAlgorithms = [
  'ed25519',
  'rsa2048',
  'rsa3072',
  'rsa4096',
  'ecdsaP256',
  'ecdsaP384',
];

/// 算法 -> 文案键。
const Map<String, String> kSshAlgoKeys = {
  'ed25519': 'algoEd25519',
  'rsa2048': 'algoRsa2048',
  'rsa3072': 'algoRsa3072',
  'rsa4096': 'algoRsa4096',
  'ecdsaP256': 'algoEcdsaP256',
  'ecdsaP384': 'algoEcdsaP384',
};

/// 算法 -> 说明文案键。
const Map<String, String> kSshAlgoDescKeys = {
  'ed25519': 'algoEd25519Desc',
  'rsa2048': 'algoRsa2048Desc',
  'rsa3072': 'algoRsa3072Desc',
  'rsa4096': 'algoRsa4096Desc',
  'ecdsaP256': 'algoEcdsaP256Desc',
  'ecdsaP384': 'algoEcdsaP384Desc',
};

/// 密钥文件建议名。
String sshKeyFileName(String algo) => switch (algo) {
  'rsa2048' || 'rsa3072' || 'rsa4096' => 'id_rsa',
  'ecdsaP256' => 'id_ecdsa',
  'ecdsaP384' => 'id_ecdsa_p384',
  _ => 'id_ed25519',
};

/// 生成的密钥对。
class GeneratedSshKey {
  GeneratedSshKey({
    required this.algo,
    required this.bits,
    required this.keyType,
    required this.publicKey,
    required this.privateKey,
    required this.fingerprint,
    required this.comment,
    required this.fileName,
  });

  final String algo;
  final int bits;
  final String keyType;
  final String publicKey;
  final String privateKey;
  final String fingerprint;
  final String comment;
  final String fileName;
}

final Random _rng = Random.secure();

List<int> _randomBytes(int n) =>
    List<int>.generate(n, (_) => _rng.nextInt(256));

List<int> _concat(List<List<int>> parts) => [for (final p in parts) ...p];

List<int> _u32(int n) => [
  (n >> 24) & 0xff,
  (n >> 16) & 0xff,
  (n >> 8) & 0xff,
  n & 0xff,
];

List<int> _sshStr(List<int> data) => _concat([_u32(data.length), data]);

List<int> _utf8(String s) => utf8.encode(s);

BigInt _bigFromBytes(List<int> bytes, {bool littleEndian = false}) {
  var v = BigInt.zero;
  if (littleEndian) {
    for (var i = bytes.length - 1; i >= 0; i--) {
      v = (v << 8) | BigInt.from(bytes[i]);
    }
  } else {
    for (final b in bytes) {
      v = (v << 8) | BigInt.from(b);
    }
  }
  return v;
}

List<int> _bigToBytes(BigInt v, int length, {bool littleEndian = false}) {
  final out = List<int>.filled(length, 0);
  var x = v;
  for (var i = 0; i < length; i++) {
    final b = (x & BigInt.from(0xff)).toInt();
    if (littleEndian) {
      out[i] = b;
    } else {
      out[length - 1 - i] = b;
    }
    x = x >> 8;
  }
  return out;
}

/// 最短大端字节（无前导零，0 返回空）。
List<int> _bigMinimal(BigInt v) {
  if (v == BigInt.zero) return const [0];
  final len = (v.bitLength + 7) ~/ 8;
  return _bigToBytes(v, len);
}

/// SSH mpint: 最高位为 1 时前置 0x00。
List<int> _sshMpint(BigInt v) {
  var body = _bigMinimal(v);
  if (body[0] & 0x80 != 0) body = [0, ...body];
  return _sshStr(body);
}

String _wrapBase64(List<int> data, {int width = 70}) {
  final s = base64.encode(data);
  final out = <String>[];
  for (var i = 0; i < s.length; i += width) {
    out.add(s.substring(i, min(i + width, s.length)));
  }
  return out.join('\n');
}

String _toPem(String label, List<int> data) =>
    '-----BEGIN $label-----\n${_wrapBase64(data)}\n-----END $label-----\n';

// ---------------------------- SHA-256 ----------------------------

const List<int> _sha256K = [
  0x428a2f98,
  0x71374491,
  0xb5c0fbcf,
  0xe9b5dba5,
  0x3956c25b,
  0x59f111f1,
  0x923f82a4,
  0xab1c5ed5,
  0xd807aa98,
  0x12835b01,
  0x243185be,
  0x550c7dc3,
  0x72be5d74,
  0x80deb1fe,
  0x9bdc06a7,
  0xc19bf174,
  0xe49b69c1,
  0xefbe4786,
  0x0fc19dc6,
  0x240ca1cc,
  0x2de92c6f,
  0x4a7484aa,
  0x5cb0a9dc,
  0x76f988da,
  0x983e5152,
  0xa831c66d,
  0xb00327c8,
  0xbf597fc7,
  0xc6e00bf3,
  0xd5a79147,
  0x06ca6351,
  0x14292967,
  0x27b70a85,
  0x2e1b2138,
  0x4d2c6dfc,
  0x53380d13,
  0x650a7354,
  0x766a0abb,
  0x81c2c92e,
  0x92722c85,
  0xa2bfe8a1,
  0xa81a664b,
  0xc24b8b70,
  0xc76c51a3,
  0xd192e819,
  0xd6990624,
  0xf40e3585,
  0x106aa070,
  0x19a4c116,
  0x1e376c08,
  0x2748774c,
  0x34b0bcb5,
  0x391c0cb3,
  0x4ed8aa4a,
  0x5b9cca4f,
  0x682e6ff3,
  0x748f82ee,
  0x78a5636f,
  0x84c87814,
  0x8cc70208,
  0x90befffa,
  0xa4506ceb,
  0xbef9a3f7,
  0xc67178f2,
];

int _rotr32(int x, int n) => ((x >> n) | (x << (32 - n))) & 0xffffffff;

/// 纯 Dart SHA-256，返回 32 字节摘要。
List<int> sha256Bytes(List<int> input) {
  final bitLen = input.length * 8;
  final padLen = ((56 - (input.length + 1) % 64) + 64) % 64;
  final msg = <int>[
    ...input,
    0x80,
    ...List<int>.filled(padLen, 0),
    for (var i = 7; i >= 0; i--) (bitLen >> (i * 8)) & 0xff,
  ];
  final h = <int>[
    0x6a09e667,
    0xbb67ae85,
    0x3c6ef372,
    0xa54ff53a,
    0x510e527f,
    0x9b05688c,
    0x1f83d9ab,
    0x5be0cd19,
  ];
  final w = List<int>.filled(64, 0);
  for (var off = 0; off < msg.length; off += 64) {
    for (var i = 0; i < 16; i++) {
      final j = off + i * 4;
      w[i] =
          (msg[j] << 24) | (msg[j + 1] << 16) | (msg[j + 2] << 8) | msg[j + 3];
    }
    for (var i = 16; i < 64; i++) {
      final s0 =
          (_rotr32(w[i - 15], 7) ^ _rotr32(w[i - 15], 18) ^ (w[i - 15] >> 3)) &
          0xffffffff;
      final s1 =
          (_rotr32(w[i - 2], 17) ^ _rotr32(w[i - 2], 19) ^ (w[i - 2] >> 10)) &
          0xffffffff;
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
    }
    var a = h[0], b = h[1], c = h[2], d = h[3];
    var e = h[4], f = h[5], g = h[6], hh = h[7];
    for (var i = 0; i < 64; i++) {
      final s1 = (_rotr32(e, 6) ^ _rotr32(e, 11) ^ _rotr32(e, 25));
      final ch = ((e & f) ^ ((~e & 0xffffffff) & g));
      final t1 = (hh + s1 + ch + _sha256K[i] + w[i]) & 0xffffffff;
      final s0 = (_rotr32(a, 2) ^ _rotr32(a, 13) ^ _rotr32(a, 22));
      final maj = ((a & b) ^ (a & c) ^ (b & c));
      final t2 = (s0 + maj) & 0xffffffff;
      hh = g;
      g = f;
      f = e;
      e = (d + t1) & 0xffffffff;
      d = c;
      c = b;
      b = a;
      a = (t1 + t2) & 0xffffffff;
    }
    h[0] = (h[0] + a) & 0xffffffff;
    h[1] = (h[1] + b) & 0xffffffff;
    h[2] = (h[2] + c) & 0xffffffff;
    h[3] = (h[3] + d) & 0xffffffff;
    h[4] = (h[4] + e) & 0xffffffff;
    h[5] = (h[5] + f) & 0xffffffff;
    h[6] = (h[6] + g) & 0xffffffff;
    h[7] = (h[7] + hh) & 0xffffffff;
  }
  return [
    for (final x in h) ...[
      (x >> 24) & 0xff,
      (x >> 16) & 0xff,
      (x >> 8) & 0xff,
      x & 0xff,
    ],
  ];
}

String _fingerprint(List<int> pubBlob) =>
    'SHA256:${base64.encode(sha256Bytes(pubBlob)).replaceAll('=', '')}';

List<int> _buildOpenSshPrivateKey({
  required List<int> pubBlob,
  required String keyType,
  required List<List<int>> privateFields,
  required String comment,
}) {
  final check = _randomBytes(4);
  final base = _concat([
    check,
    check,
    _sshStr(_utf8(keyType)),
    ...privateFields,
    _sshStr(_utf8(comment)),
  ]);
  final padLen = (8 - base.length % 8) % 8;
  final pad = [for (var i = 0; i < padLen; i++) i + 1];
  final section = _concat([base, pad]);
  final container = _concat([
    _utf8('openssh-key-v1\u0000'),
    _sshStr(_utf8('none')),
    _sshStr(_utf8('none')),
    _sshStr(const []),
    _u32(1),
    _sshStr(pubBlob),
    _sshStr(section),
  ]);
  return utf8.encode(_toPem('OPENSSH PRIVATE KEY', container));
}

String _publicKeyLine(String keyType, List<int> pubBlob, String comment) {
  final c = comment.trim();
  return '$keyType ${base64.encode(pubBlob)}${c.isEmpty ? '' : ' $c'}';
}

// ---------------------------- Ed25519 ----------------------------

final BigInt _edP = (BigInt.one << 255) - BigInt.from(19);
final BigInt _edD =
    (BigInt.from(121665) * BigInt.from(121666).modInverse(_edP)) *
    (BigInt.from(-1) % _edP) %
    _edP;
final BigInt _edD2 = (_edD * BigInt.two) % _edP;
final BigInt _edBx = BigInt.parse(
  '15112221349535400772501151409588531511454012693041857206046113283949847762202',
);
final BigInt _edBy = BigInt.parse(
  '46316835694926478169428394003475163141307993866256225615783033603165251855960',
);

class _EdPoint {
  _EdPoint(this.x, this.y, this.z, this.t);
  final BigInt x, y, z, t;
}

final _EdPoint _edIdentity = _EdPoint(
  BigInt.zero,
  BigInt.one,
  BigInt.one,
  BigInt.zero,
);
final _EdPoint _edBase = _EdPoint(
  _edBx,
  _edBy,
  BigInt.one,
  (_edBx * _edBy) % _edP,
);

_EdPoint _edAdd(_EdPoint p, _EdPoint q) {
  final a = ((p.y - p.x) * (q.y - q.x)) % _edP;
  final b = ((p.y + p.x) * (q.y + q.x)) % _edP;
  final c = (p.t * _edD2 % _edP) * q.t % _edP;
  final d = (p.z * BigInt.two % _edP) * q.z % _edP;
  final e = (b - a) % _edP;
  final f = (d - c) % _edP;
  final g = (d + c) % _edP;
  final h = (b + a) % _edP;
  return _EdPoint(
    (e * f) % _edP,
    (g * h) % _edP,
    (f * g) % _edP,
    (e * h) % _edP,
  );
}

_EdPoint _edDouble(_EdPoint p) {
  final a = (p.x * p.x) % _edP;
  final b = (p.y * p.y) % _edP;
  final c = (BigInt.two * p.z * p.z) % _edP;
  final d = (-a) % _edP;
  final e = ((p.x + p.y) * (p.x + p.y) - a - b) % _edP;
  final g = (d + b) % _edP;
  final f = (g - c) % _edP;
  final h = (d - b) % _edP;
  return _EdPoint(
    (e * f) % _edP,
    (g * h) % _edP,
    (f * g) % _edP,
    (e * h) % _edP,
  );
}

_EdPoint _edScalarMul(_EdPoint p, BigInt scalar) {
  var result = _edIdentity;
  var addend = p;
  var k = scalar;
  while (k > BigInt.zero) {
    if (k.isOdd) result = _edAdd(result, addend);
    addend = _edDouble(addend);
    k = k >> 1;
  }
  return result;
}

List<int> _edEncode(_EdPoint p) {
  final zInv = p.z.modInverse(_edP);
  final x = (p.x * zInv) % _edP;
  final y = (p.y * zInv) % _edP;
  final bytes = _bigToBytes(y, 32, littleEndian: true);
  if (x.isOdd) bytes[31] |= 0x80;
  return bytes;
}

List<int> _edPublicFromSeed(List<int> seed) {
  final h = List<int>.from(seed);
  h[0] &= 248;
  h[31] &= 127;
  h[31] |= 64;
  final scalar = _bigFromBytes(h, littleEndian: true);
  return _edEncode(_edScalarMul(_edBase, scalar));
}

GeneratedSshKey _generateEd25519(String comment) {
  final seed = _randomBytes(32);
  final pub = _edPublicFromSeed(seed);
  const keyType = 'ssh-ed25519';
  final pubBlob = _concat([_sshStr(_utf8(keyType)), _sshStr(pub)]);
  final privateKey = _buildOpenSshPrivateKey(
    pubBlob: pubBlob,
    keyType: keyType,
    privateFields: [
      _sshStr(pub),
      _sshStr(_concat([seed, pub])),
    ],
    comment: comment,
  );
  return GeneratedSshKey(
    algo: 'ed25519',
    bits: 256,
    keyType: keyType,
    publicKey: _publicKeyLine(keyType, pubBlob, comment),
    privateKey: utf8.decode(privateKey),
    fingerprint: _fingerprint(pubBlob),
    comment: comment,
    fileName: sshKeyFileName('ed25519'),
  );
}

// ---------------------------- RSA ----------------------------

const List<int> _smallPrimes = [
  3,
  5,
  7,
  11,
  13,
  17,
  19,
  23,
  29,
  31,
  37,
  41,
  43,
  47,
  53,
  59,
  61,
  67,
  71,
  73,
  79,
  83,
  89,
  97,
  101,
  103,
  107,
  109,
  113,
  127,
  131,
  137,
  139,
  149,
  151,
  157,
  163,
  167,
  173,
  179,
  181,
  191,
  193,
  197,
  199,
];

const List<int> _mrBases = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37];

bool _isProbablePrime(BigInt n) {
  if (n < BigInt.two) return false;
  for (final p in [2, ..._smallPrimes]) {
    final bp = BigInt.from(p);
    if (n == bp) return true;
    if (n % bp == BigInt.zero) return false;
  }
  var d = n - BigInt.one;
  var s = 0;
  while (d.isEven) {
    d = d >> 1;
    s++;
  }
  for (final a in _mrBases) {
    final ba = BigInt.from(a);
    if (ba >= n) continue;
    var x = ba.modPow(d, n);
    if (x == BigInt.one || x == n - BigInt.one) continue;
    var passed = false;
    for (var r = 1; r < s; r++) {
      x = x.modPow(BigInt.two, n);
      if (x == n - BigInt.one) {
        passed = true;
        break;
      }
      if (x == BigInt.one) return false;
    }
    if (!passed) return false;
  }
  return true;
}

BigInt _randomBigInt(int bits) {
  final bytes = _randomBytes((bits + 7) ~/ 8);
  final extra = bytes.length * 8 - bits;
  if (extra > 0) bytes[0] &= 0xff >> extra;
  bytes[0] |= 1 << (7 - ((bytes.length * 8 - bits) % 8));
  return _bigFromBytes(bytes);
}

BigInt _randomPrime(int bits, BigInt e) {
  while (true) {
    var candidate = _randomBigInt(bits);
    candidate |= BigInt.one; // 奇数
    candidate |= BigInt.one << (bits - 1); // 最高位
    candidate |= BigInt.one << (bits - 2); // 次高位，保证乘积位数
    for (;;) {
      if ((candidate - BigInt.one) % e != BigInt.zero &&
          _isProbablePrime(candidate)) {
        return candidate;
      }
      candidate += BigInt.two;
    }
  }
}

GeneratedSshKey _generateRsa(int bits, String comment) {
  final e = BigInt.from(65537);
  BigInt p;
  BigInt q;
  BigInt n;
  do {
    p = _randomPrime(bits ~/ 2, e);
    q = _randomPrime(bits ~/ 2, e);
    n = p * q;
  } while (p == q || n.bitLength != bits);
  final p1 = p - BigInt.one;
  final q1 = q - BigInt.one;
  final gcd = _gcd(p1, q1);
  final lcm = (p1 ~/ gcd) * q1;
  final d = e.modInverse(lcm);
  final qi = q.modInverse(p);
  const keyType = 'ssh-rsa';
  final pubBlob = _concat([
    _sshStr(_utf8(keyType)),
    _sshMpint(e),
    _sshMpint(n),
  ]);
  final privateKey = _buildOpenSshPrivateKey(
    pubBlob: pubBlob,
    keyType: keyType,
    privateFields: [
      _sshMpint(n),
      _sshMpint(e),
      _sshMpint(d),
      _sshMpint(qi),
      _sshMpint(p),
      _sshMpint(q),
    ],
    comment: comment,
  );
  return GeneratedSshKey(
    algo: 'rsa',
    bits: bits,
    keyType: keyType,
    publicKey: _publicKeyLine(keyType, pubBlob, comment),
    privateKey: utf8.decode(privateKey),
    fingerprint: _fingerprint(pubBlob),
    comment: comment,
    fileName: sshKeyFileName('rsa2048'),
  );
}

BigInt _gcd(BigInt a, BigInt b) {
  while (b != BigInt.zero) {
    final t = a % b;
    a = b;
    b = t;
  }
  return a;
}

// ---------------------------- ECDSA ----------------------------

class _CurveParams {
  const _CurveParams({
    required this.p,
    required this.b,
    required this.gx,
    required this.gy,
    required this.n,
    required this.coordLen,
    required this.curveName,
    required this.keyType,
  });

  final BigInt p;
  final BigInt b;
  final BigInt gx;
  final BigInt gy;
  final BigInt n;
  final int coordLen;
  final String curveName;
  final String keyType;
}

final _CurveParams _p256 = _CurveParams(
  p: BigInt.parse(
    'ffffffff00000001000000000000000000000000ffffffffffffffffffffffff',
    radix: 16,
  ),
  b: BigInt.parse(
    '5ac635d8aa3a93e7b3ebbd55769886bc651d06b0cc53b0f63bce3c3e27d2604b',
    radix: 16,
  ),
  gx: BigInt.parse(
    '6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296',
    radix: 16,
  ),
  gy: BigInt.parse(
    '4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5',
    radix: 16,
  ),
  n: BigInt.parse(
    'ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551',
    radix: 16,
  ),
  coordLen: 32,
  curveName: 'nistp256',
  keyType: 'ecdsa-sha2-nistp256',
);

final _CurveParams _p384 = _CurveParams(
  p: BigInt.parse(
    'fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffe'
    'ffffffff0000000000000000ffffffff',
    radix: 16,
  ),
  b: BigInt.parse(
    'b3312fa7e23ee7e4988e056be3f82d19181d9c6efe8141120314088f5013875a'
    'c656398d8a2ed19d2a85c8edd3ec2aef',
    radix: 16,
  ),
  gx: BigInt.parse(
    'aa87ca22be8b05378eb1c71ef320ad746e1d3b628ba79b9859f741e082542a38'
    '5502f25dbf55296c3a545e3872760ab7',
    radix: 16,
  ),
  gy: BigInt.parse(
    '3617de4a96262c6f5d9e98bf9292dc29f8f41dbd289a147ce9da3113b5f0b8c0'
    '0a60b1ce1d7e819d7a431d7c90ea0e5f',
    radix: 16,
  ),
  n: BigInt.parse(
    'ffffffffffffffffffffffffffffffffffffffffffffffffc7634d81f4372ddf'
    '581a0db248b0a77aecec196accc52973',
    radix: 16,
  ),
  coordLen: 48,
  curveName: 'nistp384',
  keyType: 'ecdsa-sha2-nistp384',
);

class _EcdsaPoint {
  _EcdsaPoint(this.x, this.y, this.infinity);
  final BigInt x, y;
  final bool infinity;
}

_EcdsaPoint _ecDouble(_EcdsaPoint pt, _CurveParams c) {
  if (pt.infinity || pt.y == BigInt.zero) {
    return _EcdsaPoint(BigInt.zero, BigInt.zero, true);
  }
  final p = c.p;
  // a = -3
  final num = (BigInt.from(3) * pt.x * pt.x - BigInt.from(3)) % p;
  final den = (BigInt.two * pt.y) % p;
  final lam = (num * den.modInverse(p)) % p;
  final x3 = (lam * lam - BigInt.two * pt.x) % p;
  final y3 = (lam * (pt.x - x3) - pt.y) % p;
  return _EcdsaPoint(x3, y3, false);
}

_EcdsaPoint _ecAdd(_EcdsaPoint a, _EcdsaPoint b, _CurveParams c) {
  if (a.infinity) return b;
  if (b.infinity) return a;
  final p = c.p;
  if (a.x == b.x) {
    if ((a.y + b.y) % p == BigInt.zero) {
      return _EcdsaPoint(BigInt.zero, BigInt.zero, true);
    }
    return _ecDouble(a, c);
  }
  final lam = ((b.y - a.y) * (b.x - a.x).modInverse(p)) % p;
  final x3 = (lam * lam - a.x - b.x) % p;
  final y3 = (lam * (a.x - x3) - a.y) % p;
  return _EcdsaPoint(x3, y3, false);
}

_EcdsaPoint _ecScalarMul(BigInt scalar, _CurveParams c) {
  var result = _EcdsaPoint(BigInt.zero, BigInt.zero, true);
  var addend = _EcdsaPoint(c.gx, c.gy, false);
  var k = scalar;
  while (k > BigInt.zero) {
    if (k.isOdd) result = _ecAdd(result, addend, c);
    addend = _ecDouble(addend, c);
    k = k >> 1;
  }
  return result;
}

GeneratedSshKey _generateEcdsa(_CurveParams c, String comment) {
  final byteLen = (c.n.bitLength + 7) ~/ 8;
  BigInt d;
  do {
    d = _bigFromBytes(_randomBytes(byteLen)) % (c.n - BigInt.one) + BigInt.one;
  } while (d <= BigInt.zero || d >= c.n);
  final q = _ecScalarMul(d, c);
  final qBytes = [
    4,
    ..._bigToBytes(q.x, c.coordLen),
    ..._bigToBytes(q.y, c.coordLen),
  ];
  final pubBlob = _concat([
    _sshStr(_utf8(c.keyType)),
    _sshStr(_utf8(c.curveName)),
    _sshStr(qBytes),
  ]);
  final privateKey = _buildOpenSshPrivateKey(
    pubBlob: pubBlob,
    keyType: c.keyType,
    privateFields: [_sshStr(_utf8(c.curveName)), _sshStr(qBytes), _sshMpint(d)],
    comment: comment,
  );
  return GeneratedSshKey(
    algo: 'ecdsa',
    bits: c.coordLen * 8,
    keyType: c.keyType,
    publicKey: _publicKeyLine(c.keyType, pubBlob, comment),
    privateKey: utf8.decode(privateKey),
    fingerprint: _fingerprint(pubBlob),
    comment: comment,
    fileName: sshKeyFileName(
      c.curveName == 'nistp384' ? 'ecdsaP384' : 'ecdsaP256',
    ),
  );
}

/// 按算法生成 SSH 密钥对。
GeneratedSshKey generateSshKey(String algo, {String comment = ''}) {
  final c = comment.trim();
  return switch (algo) {
    'rsa2048' => _generateRsa(2048, c),
    'rsa3072' => _generateRsa(3072, c),
    'rsa4096' => _generateRsa(4096, c),
    'ecdsaP256' => _generateEcdsa(_p256, c),
    'ecdsaP384' => _generateEcdsa(_p384, c),
    _ => _generateEd25519(c),
  };
}
