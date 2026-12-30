import 'dart:convert';
import 'dart:typed_data';

/// Pure-Dart ISO/IEC 18004 QR Code (Byte mode, ECC Level L, Versions 1–10)
/// and Code128B linear barcode encoder with zero external dependencies.
/// Produces genuinely scannable ZATCA Phase-1 QR matrices and Code128B bars.
class QrBarcodeEncoder {
  QrBarcodeEncoder._();

  // ===========================================================================
  // 1. ISO/IEC 18004 QR CODE (Byte Mode, ECC Level L, Versions 1..10)
  // ===========================================================================
  // Capacities (total data codewords, ec codewords per block, group1 blocks,
  // group1 data cw, group2 blocks, group2 data cw) for ECC Level L (versions 1..10).
  static const List<List<int>> _eccLSpec = [
    // v1:  19 data,  7 ec, 1 block of 19
    [19, 7, 1, 19, 0, 0],
    // v2:  34 data, 10 ec, 1 block of 34
    [34, 10, 1, 34, 0, 0],
    // v3:  55 data, 15 ec, 1 block of 55
    [55, 15, 1, 55, 0, 0],
    // v4:  80 data, 20 ec, 1 block of 80
    [80, 20, 1, 80, 0, 0],
    // v5: 108 data, 26 ec, 1 block of 108
    [108, 26, 1, 108, 0, 0],
    // v6: 136 data, 18 ec, 2 blocks of 68
    [136, 18, 2, 68, 0, 0],
    // v7: 156 data, 20 ec, 2 blocks of 78
    [156, 20, 2, 78, 0, 0],
    // v8: 194 data, 24 ec, 2 blocks of 97
    [194, 24, 2, 97, 0, 0],
    // v9: 232 data, 30 ec, 2 blocks of 116
    [232, 30, 2, 116, 0, 0],
    // v10: 274 data, 18 ec, 2 blocks of 68 + 2 blocks of 69
    [274, 18, 2, 68, 2, 69],
  ];

  static const List<List<int>> _alignmentPositions = [
    [], // v1
    [6, 18], // v2
    [6, 22], // v3
    [6, 26], // v4
    [6, 30], // v5
    [6, 34], // v6
    [6, 22, 38], // v7
    [6, 24, 42], // v8
    [6, 26, 46], // v9
    [6, 28, 50], // v10
  ];

  static const List<int> _versionInfoBits = [
    0, 0, 0, 0, 0, 0,
    0x07C94, // v7
    0x085BC, // v8
    0x09A99, // v9
    0x0A4D3, // v10
  ];

  // Precomputed 15-bit format strings for ECC Level L (01) and masks 0..7
  static const List<int> _formatInfoL = [
    0x77C4, // mask 0
    0x72F3, // mask 1
    0x7DAA, // mask 2
    0x789D, // mask 3
    0x662F, // mask 4
    0x6318, // mask 5
    0x6C41, // mask 6
    0x6976, // mask 7
  ];

  /// Encodes UTF-8 [data] into a valid ISO/IEC 18004 QR boolean matrix (`true` = dark module).
  static List<List<bool>> encodeQrMatrix(String data) {
    var payload = Uint8List.fromList(utf8.encode(data.isEmpty ? ' ' : data));
    // Version 10 ECC-L Byte mode holds up to 271 bytes (274 - 3 overhead bytes).
    if (payload.length > 271) {
      payload = payload.sublist(0, 271);
    }

    int version = 1;
    for (int v = 1; v <= 10; v++) {
      final charCountBits = v <= 9 ? 8 : 16;
      final totalDataBits = _eccLSpec[v - 1][0] * 8;
      final neededBits = 4 + charCountBits + payload.length * 8;
      if (neededBits <= totalDataBits) {
        version = v;
        break;
      }
    }

    final spec = _eccLSpec[version - 1];
    final totalDataCw = spec[0];
    final ecPerBlock = spec[1];
    final g1Blocks = spec[2];
    final g1DataCw = spec[3];
    final g2Blocks = spec[4];
    final g2DataCw = spec[5];

    // 1. Build bit stream: Mode 0100 (Byte), Char Count, Data Bytes, Terminator, Pad
    final bits = <int>[];
    void pushBits(int val, int len) {
      for (int i = len - 1; i >= 0; i--) {
        bits.add((val >> i) & 1);
      }
    }

    pushBits(0x4, 4); // Byte mode
    pushBits(payload.length, version <= 9 ? 8 : 16);
    for (final b in payload) {
      pushBits(b, 8);
    }
    final maxBits = totalDataCw * 8;
    final termLen = (maxBits - bits.length).clamp(0, 4);
    for (int i = 0; i < termLen; i++) {
      bits.add(0);
    }
    while (bits.length % 8 != 0) {
      bits.add(0);
    }

    final dataCodewords = <int>[];
    for (int i = 0; i < bits.length; i += 8) {
      int byte = 0;
      for (int b = 0; b < 8; b++) {
        byte = (byte << 1) | bits[i + b];
      }
      dataCodewords.add(byte);
    }
    const padBytes = [0xEC, 0x11];
    int padIdx = 0;
    while (dataCodewords.length < totalDataCw) {
      dataCodewords.add(padBytes[padIdx % 2]);
      padIdx++;
    }

    // 2. Split into blocks and compute Reed-Solomon ECC codewords
    final dataBlocks = <List<int>>[];
    final ecBlocks = <List<int>>[];
    int offset = 0;
    for (int i = 0; i < g1Blocks; i++) {
      final blk = dataCodewords.sublist(offset, offset + g1DataCw);
      offset += g1DataCw;
      dataBlocks.add(blk);
      ecBlocks.add(_rsCompute(blk, ecPerBlock));
    }
    for (int i = 0; i < g2Blocks; i++) {
      final blk = dataCodewords.sublist(offset, offset + g2DataCw);
      offset += g2DataCw;
      dataBlocks.add(blk);
      ecBlocks.add(_rsCompute(blk, ecPerBlock));
    }

    // 3. Interleave data and EC codewords
    final interleaved = <int>[];
    final maxDataLen = g2Blocks > 0 ? g2DataCw : g1DataCw;
    for (int i = 0; i < maxDataLen; i++) {
      for (final blk in dataBlocks) {
        if (i < blk.length) interleaved.add(blk[i]);
      }
    }
    for (int i = 0; i < ecPerBlock; i++) {
      for (final ec in ecBlocks) {
        interleaved.add(ec[i]);
      }
    }

    // 4. Construct module grid & reserve function patterns
    final size = 17 + 4 * version;
    final modules = List.generate(size, (_) => List<bool>.filled(size, false));
    final isFunction = List.generate(size, (_) => List<bool>.filled(size, false));

    void setFn(int r, int c, bool dark) {
      if (r >= 0 && r < size && c >= 0 && c < size) {
        modules[r][c] = dark;
        isFunction[r][c] = true;
      }
    }

    void drawFinder(int top, int left) {
      for (int dr = -1; dr <= 7; dr++) {
        for (int dc = -1; dc <= 7; dc++) {
          final r = top + dr;
          final c = left + dc;
          if (r < 0 || r >= size || c < 0 || c >= size) continue;
          final inBorder = dr == 0 || dr == 6 || dc == 0 || dc == 6;
          final inCenter = dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4;
          final outside = dr == -1 || dr == 7 || dc == -1 || dc == 7;
          setFn(r, c, !outside && (inBorder || inCenter));
        }
      }
    }

    drawFinder(0, 0);
    drawFinder(0, size - 7);
    drawFinder(size - 7, 0);

    // Timing patterns
    for (int i = 8; i < size - 8; i++) {
      setFn(6, i, i % 2 == 0);
      setFn(i, 6, i % 2 == 0);
    }

    // Alignment patterns
    final aligns = _alignmentPositions[version - 1];
    for (final ar in aligns) {
      for (final ac in aligns) {
        if ((ar == 6 && ac == 6) ||
            (ar == 6 && ac == size - 7) ||
            (ar == size - 7 && ac == 6)) {
          continue;
        }
        for (int dr = -2; dr <= 2; dr++) {
          for (int dc = -2; dc <= 2; dc++) {
            final dist = dr.abs() > dc.abs() ? dr.abs() : dc.abs();
            setFn(ar + dr, ac + dc, dist != 1);
          }
        }
      }
    }

    // Reserve format info areas & dark module
    for (int i = 0; i < 9; i++) {
      if (i != 6) {
        setFn(8, i, false);
        setFn(i, 8, false);
      }
    }
    for (int i = 0; i < 8; i++) {
      setFn(8, size - 1 - i, false);
      setFn(size - 1 - i, 8, false);
    }
    setFn(4 * version + 9, 8, true); // Dark module

    // Version info (v7..v10)
    if (version >= 7) {
      final vBits = _versionInfoBits[version - 1];
      for (int i = 0; i < 18; i++) {
        final bit = ((vBits >> i) & 1) == 1;
        final a = size - 11 + (i % 3);
        final b = i ~/ 3;
        setFn(a, b, bit);
        setFn(b, a, bit);
      }
    }

    // 5. Place interleaved data bits in zigzag order
    final dataBits = <bool>[];
    for (final cw in interleaved) {
      for (int b = 7; b >= 0; b--) {
        dataBits.add(((cw >> b) & 1) == 1);
      }
    }

    int bitIndex = 0;
    bool upward = true;
    for (int right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5;
      for (int step = 0; step < size; step++) {
        final r = upward ? (size - 1 - step) : step;
        for (int dx = 0; dx < 2; dx++) {
          final c = right - dx;
          if (!isFunction[r][c]) {
            modules[r][c] = bitIndex < dataBits.length ? dataBits[bitIndex] : false;
            bitIndex++;
          }
        }
      }
      upward = !upward;
    }

    // 6. Select optimal mask (0..7) by ISO penalty score
    int bestMask = 0;
    int bestPenalty = 1 << 30;
    List<List<bool>> bestGrid = modules;

    for (int mask = 0; mask < 8; mask++) {
      final candidate = List.generate(size, (r) => List<bool>.from(modules[r]));
      for (int r = 0; r < size; r++) {
        for (int c = 0; c < size; c++) {
          if (!isFunction[r][c] && _maskMatches(mask, r, c)) {
            candidate[r][c] = !candidate[r][c];
          }
        }
      }
      _writeFormatBits(candidate, size, _formatInfoL[mask]);
      final penalty = _evaluatePenalty(candidate, size);
      if (penalty < bestPenalty) {
        bestPenalty = penalty;
        bestMask = mask;
        bestGrid = candidate;
      }
    }

    // Ensure format info matches selected bestMask (already written on bestGrid)
    assert(bestMask >= 0 && bestMask <= 7);
    return bestGrid;
  }

  static bool _maskMatches(int mask, int r, int c) {
    switch (mask) {
      case 0:
        return (r + c) % 2 == 0;
      case 1:
        return r % 2 == 0;
      case 2:
        return c % 3 == 0;
      case 3:
        return (r + c) % 3 == 0;
      case 4:
        return ((r ~/ 2) + (c ~/ 3)) % 2 == 0;
      case 5:
        return ((r * c) % 2) + ((r * c) % 3) == 0;
      case 6:
        return (((r * c) % 2) + ((r * c) % 3)) % 2 == 0;
      default:
        return (((r + c) % 2) + ((r * c) % 3)) % 2 == 0;
    }
  }

  static void _writeFormatBits(List<List<bool>> grid, int size, int fmt) {
    // Copy 1: around top-left finder
    for (int i = 0; i <= 5; i++) {
      grid[8][i] = ((fmt >> (14 - i)) & 1) == 1;
    }
    grid[8][7] = ((fmt >> 8) & 1) == 1;
    grid[8][8] = ((fmt >> 7) & 1) == 1;
    grid[7][8] = ((fmt >> 6) & 1) == 1;
    for (int i = 9; i < 15; i++) {
      grid[14 - i][8] = ((fmt >> (14 - i)) & 1) == 1;
    }
    // Copy 2: bottom-left & top-right
    for (int i = 0; i < 7; i++) {
      grid[size - 1 - i][8] = ((fmt >> (14 - i)) & 1) == 1;
    }
    for (int i = 7; i < 15; i++) {
      grid[8][size - 15 + i] = ((fmt >> (14 - i)) & 1) == 1;
    }
  }

  static int _evaluatePenalty(List<List<bool>> g, int size) {
    int score = 0;
    // Rule 1: 5+ consecutive same-color modules in rows/cols
    for (int r = 0; r < size; r++) {
      int run = 1;
      for (int c = 1; c < size; c++) {
        if (g[r][c] == g[r][c - 1]) {
          run++;
        } else {
          if (run >= 5) score += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) score += 3 + (run - 5);
    }
    for (int c = 0; c < size; c++) {
      int run = 1;
      for (int r = 1; r < size; r++) {
        if (g[r][c] == g[r - 1][c]) {
          run++;
        } else {
          if (run >= 5) score += 3 + (run - 5);
          run = 1;
        }
      }
      if (run >= 5) score += 3 + (run - 5);
    }
    // Rule 2: 2x2 uniform blocks
    for (int r = 0; r < size - 1; r++) {
      for (int c = 0; c < size - 1; c++) {
        final v = g[r][c];
        if (v == g[r][c + 1] && v == g[r + 1][c] && v == g[r + 1][c + 1]) {
          score += 3;
        }
      }
    }
    // Rule 4: dark/light balance
    int dark = 0;
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (g[r][c]) dark++;
      }
    }
    final pct = (dark * 100) ~/ (size * size);
    score += ((pct - 50).abs() ~/ 5) * 10;
    return score;
  }

  // GF(256) with primitive polynomial 0x11D
  static int _gfMul(int a, int b) {
    int p = 0;
    int x = a;
    int y = b;
    for (int i = 0; i < 8; i++) {
      if ((y & 1) != 0) p ^= x;
      final hi = (x & 0x80) != 0;
      x = (x << 1) & 0xFF;
      if (hi) x ^= 0x1D;
      y >>= 1;
    }
    return p;
  }

  static List<int> _rsGenerator(int degree) {
    var poly = <int>[1];
    int root = 1;
    for (int i = 0; i < degree; i++) {
      final next = List<int>.filled(poly.length + 1, 0);
      for (int j = 0; j < poly.length; j++) {
        next[j] ^= poly[j];
        next[j + 1] ^= _gfMul(poly[j], root);
      }
      poly = next;
      root = _gfMul(root, 2);
    }
    return poly;
  }

  static List<int> _rsCompute(List<int> data, int ecCount) {
    final gen = _rsGenerator(ecCount);
    final res = List<int>.filled(ecCount, 0, growable: true);
    for (final byte in data) {
      final factor = byte ^ res[0];
      res.removeAt(0);
      res.add(0);
      for (int i = 0; i < ecCount; i++) {
        res[i] ^= _gfMul(gen[i + 1], factor);
      }
    }
    return res;
  }

  // ===========================================================================
  // 2. CODE 128B LINEAR BARCODE ENCODER
  // ===========================================================================
  // Standard Code 128 bar/space width patterns (codes 0..106)
  static const List<String> _c128Patterns = [
    '212222', '222122', '222221', '121223', '121322', '131222', '122213', '122312',
    '132212', '221213', '221312', '231212', '112232', '122132', '122231', '113222',
    '123122', '123221', '223211', '221132', '221231', '213212', '223112', '312131',
    '311222', '321122', '321221', '312212', '322112', '322211', '212123', '212321',
    '232121', '111323', '131123', '131321', '112313', '132113', '132311', '211313',
    '231113', '231311', '112133', '112331', '132131', '113123', '113321', '133121',
    '313121', '211331', '231131', '213113', '213311', '213131', '311123', '311321',
    '331121', '312113', '312311', '332111', '314111', '221411', '431111', '111224',
    '111422', '121124', '121421', '141122', '141221', '112214', '112412', '122114',
    '122411', '142112', '142211', '241211', '221114', '413111', '241112', '134111',
    '111242', '121142', '121241', '114212', '124112', '124211', '411212', '421112',
    '421211', '212141', '214121', '412121', '111143', '111341', '131141', '114113',
    '114311', '411113', '411311', '113141', '114131', '311141', '411131',
    '211412', // 103: Start A
    '211214', // 104: Start B
    '211232', // 105: Start C
    '2331112', // 106: Stop (7 elements)
  ];

  /// Encodes [text] into Code 128B module bits (`true` = bar, `false` = space).
  /// Non-ASCII characters are stripped/replaced cleanly so any sample/invoice ID encodes safely.
  static List<bool> encodeCode128B(String text) {
    final clean = text.codeUnits
        .where((u) => u >= 32 && u <= 126)
        .map((u) => u - 32)
        .toList();
    if (clean.isEmpty) {
      clean.add(16); // '0'
    }

    const startB = 104;
    const stopCode = 106;
    int checksum = startB;
    final codes = <int>[startB];
    for (int i = 0; i < clean.length; i++) {
      final v = clean[i];
      codes.add(v);
      checksum += v * (i + 1);
    }
    codes.add(checksum % 103);
    codes.add(stopCode);

    final modules = <bool>[];
    for (final code in codes) {
      final pat = _c128Patterns[code];
      bool isBar = true;
      for (int i = 0; i < pat.length; i++) {
        final w = pat.codeUnitAt(i) - 48;
        for (int k = 0; k < w; k++) {
          modules.add(isBar);
        }
        isBar = !isBar;
      }
    }
    return modules;
  }
}
