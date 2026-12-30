import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// أداة تشفير كلمات المرور بخوارزمية SHA-256 مملّحة (Pure Dart — بدون تبعيات خارجية)
/// الصيغة المخزّنة: `sha256$<hexSalt>$<hexDigest>`
class PasswordHashHelper {
  PasswordHashHelper._();

  static const String _prefix = 'sha256\$';
  static const int _iterations = 4096;
  static final RegExp _hex64 = RegExp(r'^[0-9a-fA-F]{64}$');

  static bool isHashed(String value) {
    if (!value.startsWith(_prefix)) return false;
    final parts = value.split('\$');
    // صيغة قديمة: sha256$<salt>$<hex64> | صيغة حديثة: sha256$<rounds>$<salt>$<hex64>
    if (parts.length == 3) {
      return parts[1].isNotEmpty && _hex64.hasMatch(parts[2]);
    }
    if (parts.length == 4) {
      final rounds = int.tryParse(parts[1]);
      return rounds != null && rounds >= 1000 && parts[2].isNotEmpty && _hex64.hasMatch(parts[3]);
    }
    return false;
  }

  static String hashPassword(String plainPassword, {String? saltHex}) {
    final salt = (saltHex == null || saltHex.isEmpty || saltHex.contains('\$'))
        ? _generateSaltHex()
        : saltHex;
    final digest = _stretchedSaltedSha256Hex(salt, plainPassword, _iterations);
    return '$_prefix$_iterations\$$salt\$$digest';
  }

  static bool verifyPassword(String plainPassword, String storedValue) {
    if (storedValue.isEmpty) return false;
    if (!isHashed(storedValue)) {
      // توافق رجعي مع كلمات المرور النصية القديمة قبل الترحيل التلقائي
      return _constantTimeEquals(plainPassword, storedValue);
    }
    final parts = storedValue.split('\$');
    if (parts.length == 4) {
      final rounds = int.tryParse(parts[1]) ?? _iterations;
      final salt = parts[2];
      final expectedDigest = parts[3];
      final actualDigest = _stretchedSaltedSha256Hex(salt, plainPassword, rounds);
      return _constantTimeEquals(actualDigest, expectedDigest);
    }
    // توافق رجعي مع الصيغة السابقة sha256$<salt>$<digest>
    final salt = parts[1];
    final expectedDigest = parts[2];
    final actualDigest = _legacyStretchedSha256Hex('$salt:$plainPassword');
    return _constantTimeEquals(actualDigest, expectedDigest);
  }

  static String _generateSaltHex({int byteLength = 16}) {
    final rng = Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => rng.nextInt(256));
    return _bytesToHex(bytes);
  }

  static bool _constantTimeEquals(String a, String b) {
    final maxLen = a.length > b.length ? a.length : b.length;
    int diff = a.length ^ b.length;
    for (int i = 0; i < maxLen; i++) {
      final ca = i < a.length ? a.codeUnitAt(i) : 0;
      final cb = i < b.length ? b.codeUnitAt(i) : 0;
      diff |= ca ^ cb;
    }
    return diff == 0;
  }

  static String _stretchedSaltedSha256Hex(String salt, String password, int rounds) {
    final saltBytes = utf8.encode(salt);
    var current = _sha256Bytes(utf8.encode('$salt:$password'));
    for (int i = 1; i < rounds; i++) {
      final combined = Uint8List(current.length + saltBytes.length);
      combined.setRange(0, current.length, current);
      combined.setRange(current.length, combined.length, saltBytes);
      current = _sha256Bytes(combined);
    }
    return _bytesToHex(current);
  }

  static String _legacyStretchedSha256Hex(String input) {
    var current = _sha256Bytes(utf8.encode(input));
    for (int i = 1; i < _iterations; i++) {
      current = _sha256Bytes(current);
    }
    return _bytesToHex(current);
  }

  static String _bytesToHex(List<int> bytes) {
    final sb = StringBuffer();
    for (final b in bytes) {
      sb.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }

  // FIPS 180-4 SHA-256 pure-Dart implementation
  static const List<int> _k = <int>[
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  static int _rotr(int x, int n) => ((x >>> n) | (x << (32 - n))) & 0xffffffff;

  static Uint8List _sha256Bytes(List<int> message) {
    final bitLen = message.length * 8;
    final paddedLen = ((message.length + 9 + 63) ~/ 64) * 64;
    final padded = Uint8List(paddedLen);
    padded.setRange(0, message.length, message);
    padded[message.length] = 0x80;

    final bd = ByteData.sublistView(padded);
    // Write 64-bit big-endian bit length at end of block
    bd.setUint32(paddedLen - 8, (bitLen ~/ 0x100000000) & 0xffffffff, Endian.big);
    bd.setUint32(paddedLen - 4, bitLen & 0xffffffff, Endian.big);

    int h0 = 0x6a09e667;
    int h1 = 0xbb67ae85;
    int h2 = 0x3c6ef372;
    int h3 = 0xa54ff53a;
    int h4 = 0x510e527f;
    int h5 = 0x9b05688c;
    int h6 = 0x1f83d9ab;
    int h7 = 0x5be0cd19;

    final w = Uint32List(64);
    for (int offset = 0; offset < paddedLen; offset += 64) {
      for (int i = 0; i < 16; i++) {
        w[i] = bd.getUint32(offset + i * 4, Endian.big);
      }
      for (int i = 16; i < 64; i++) {
        final s0 = _rotr(w[i - 15], 7) ^ _rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        final s1 = _rotr(w[i - 2], 17) ^ _rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      int a = h0, b = h1, c = h2, d = h3, e = h4, f = h5, g = h6, h = h7;
      for (int i = 0; i < 64; i++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 = (h + s1 + ch + _k[i] + w[i]) & 0xffffffff;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    final out = Uint8List(32);
    final outBd = ByteData.sublistView(out);
    outBd.setUint32(0, h0, Endian.big);
    outBd.setUint32(4, h1, Endian.big);
    outBd.setUint32(8, h2, Endian.big);
    outBd.setUint32(12, h3, Endian.big);
    outBd.setUint32(16, h4, Endian.big);
    outBd.setUint32(20, h5, Endian.big);
    outBd.setUint32(24, h6, Endian.big);
    outBd.setUint32(28, h7, Endian.big);
    return out;
  }
}
