import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// =============================================================================
// KONFIGURASI SUMBER DATA - ubah di sini jika endpoint / parameter berubah.
//
// Sumber: Panel Harga Pangan, Badan Pangan Nasional (Bapanas).
// Ini endpoint publik yang dipakai situs panelharga.badanpangan.go.id,
// BUKAN API resmi yang terdokumentasi, jadi bentuknya bisa berubah sewaktu-waktu.
// =============================================================================
class PriceConfig {
  static const String url =
      'https://api-panelhargav2.badanpangan.go.id/api/front/harga-pangan-informasi';

  /// Kode provinsi BPS: 32 = Jawa Barat.
  static const String provinceId = '32';

  /// Tingkat harga: 3 = konsumen/eceran, 1 = produsen. (Ubah bila hasilnya tidak sesuai.)
  static const String levelHargaId = '3';

  static const Duration timeout = Duration(seconds: 15);

  /// Data sumber diperbarui harian, jadi cukup disegarkan tiap beberapa menit.
  static const Duration staleAfter = Duration(minutes: 15);
}

/// Satu harga komoditas dari sumber, sudah dipetakan ke nama produk aplikasi.
class LivePrice {
  final String productName; // nama produk di aplikasi, mis. "Cabai Rawit Merah"
  final String sourceName; // nama asli dari sumber
  final double price;

  /// Perubahan dibanding hari sebelumnya, persen (+ naik, - turun).
  final double changePercent;

  /// true bila sumber belum melaporkan harga hari ini (today = 0), sehingga
  /// yang ditampilkan adalah harga terakhir yang dilaporkan.
  final bool stale;

  const LivePrice({
    required this.productName,
    required this.sourceName,
    required this.price,
    required this.changePercent,
    this.stale = false,
  });
}

enum PriceStatus { idle, loading, ready, error }

class PriceService extends ChangeNotifier {
  PriceService._();

  static final PriceService instance = PriceService._();

  PriceStatus status = PriceStatus.idle;
  String? errorMessage;
  DateTime? updatedAt;

  /// Kunci: nama produk aplikasi.
  Map<String, LivePrice> byProduct = {};

  Timer? _timer;

  bool get hasData => byProduct.isNotEmpty;

  /// Ambil data bila belum pernah / sudah lama. Aman dipanggil berkali-kali.
  Future<void> ensureFresh() async {
    _timer ??= Timer.periodic(PriceConfig.staleAfter, (_) => refresh());
    final last = updatedAt;
    final stale = last == null ||
        DateTime.now().difference(last) > PriceConfig.staleAfter;
    if (status != PriceStatus.loading && (stale || status == PriceStatus.error)) {
      await refresh();
    }
  }

  Future<void> refresh() async {
    if (status == PriceStatus.loading) return;
    status = PriceStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final uri = Uri.parse(PriceConfig.url).replace(queryParameters: {
        'province_id': PriceConfig.provinceId,
        'level_harga_id': PriceConfig.levelHargaId,
      });
      final res = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(PriceConfig.timeout);

      final body = utf8.decode(res.bodyBytes);
      // Bantu pelacakan: tampilkan awal respons di konsol.
      debugPrint('PriceService HTTP ${res.statusCode}: '
          '${body.length > 600 ? body.substring(0, 600) : body}');

      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }

      final parsed = _parse(jsonDecode(body));
      if (parsed.isEmpty) {
        throw Exception('Data harga tidak dikenali');
      }
      byProduct = parsed;
      updatedAt = DateTime.now();
      status = PriceStatus.ready;
    } catch (e) {
      debugPrint('PriceService error: $e');
      errorMessage = _friendly(e);
      status = PriceStatus.error;
    }
    notifyListeners();
  }

  String _friendly(Object e) {
    final text = e.toString();
    if (e is TimeoutException) return 'waktu habis';
    if (text.contains('XMLHttpRequest') || text.contains('Failed to fetch')) {
      return 'diblokir browser (CORS), coba di HP/emulator Android';
    }
    if (text.contains('SocketException')) return 'tidak ada koneksi';
    return text.replaceFirst('Exception: ', '');
  }

  // ---------------------------------------------------------------- parsing
  static const _nameKeys = ['name', 'nama', 'komoditas', 'commodity', 'nama_komoditas'];
  static const _priceKeys = ['today', 'harga', 'price', 'rata_rata', 'geomean', 'average', 'nilai', 'current'];
  static const _percentKeys = ['gap_percentage', 'gap_percent', 'percentage', 'persen', 'change_percent', 'perubahan_persen'];

  Map<String, LivePrice> _parse(dynamic json) {
    final items = <Map<String, dynamic>>[];
    _collect(json, items, 0);

    final result = <String, LivePrice>{};
    for (final item in items) {
      final sourceName = _firstString(item, _nameKeys);
      if (sourceName == null) continue;

      final productName = _matchProduct(sourceName);
      if (productName == null) continue;

      double? price = _firstPositive(item, _priceKeys);
      double? change;
      var stale = false;

      if (price != null) {
        change = _firstNum(item, _percentKeys);
        if (change == null) {
          final yesterday = _firstNum(item, const ['yesterday', 'kemarin']);
          final gap = _firstNum(item, const ['gap', 'selisih', 'perubahan']);
          if (yesterday != null && yesterday > 0) {
            change = (price - yesterday) / yesterday * 100;
          } else if (gap != null && price - gap > 0) {
            change = gap / (price - gap) * 100;
          }
        }
      } else {
        // Hari ini belum ada laporan (today = 0): pakai harga terakhir
        // (kolom "yesterday"). Persen perubahan tidak dapat dihitung.
        price = _firstPositive(item, const ['yesterday', 'kemarin']);
        stale = true;
      }
      if (price == null) continue;

      result.putIfAbsent(
        productName,
        () => LivePrice(
          productName: productName,
          sourceName: sourceName,
          price: price!,
          changePercent: stale ? 0 : (change ?? 0),
          stale: stale,
        ),
      );
    }
    return result;
  }

  /// Kumpulkan semua objek yang punya "nama" dan "harga", di kedalaman mana pun.
  void _collect(dynamic node, List<Map<String, dynamic>> out, int depth) {
    if (depth > 6) return;
    if (node is Map) {
      final map = node.cast<String, dynamic>();
      if (_firstString(map, _nameKeys) != null && _firstNum(map, _priceKeys) != null) {
        out.add(map);
      }
      for (final v in map.values) {
        _collect(v, out, depth + 1);
      }
    } else if (node is List) {
      for (final v in node) {
        _collect(v, out, depth + 1);
      }
    }
  }

  String? _firstString(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  double? _firstNum(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      final n = _toNum(v);
      if (n != null) return n;
    }
    return null;
  }

  /// Nilai pertama yang LEBIH DARI 0 (nilai 0 berarti "belum ada data").
  double? _firstPositive(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final n = _toNum(m[k]);
      if (n != null && n > 0) return n;
    }
    return null;
  }

  double? _toNum(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) {
      var s = v.replaceAll(RegExp(r'[^0-9,.\-]'), '');
      if (s.isEmpty) return null;
      if (s.contains(',')) {
        s = s.replaceAll('.', '').replaceAll(',', '.');
      } else if (RegExp(r'^\-?\d{1,3}(\.\d{3})+$').hasMatch(s)) {
        s = s.replaceAll('.', '');
      }
      return double.tryParse(s);
    }
    return null;
  }

  /// Memetakan nama komoditas sumber -> nama produk aplikasi.
  /// Hanya komoditas pangan strategis yang tersedia; buah, sayur lain, pakaian,
  /// dan kebutuhan rumah tangga tidak ada di sumber ini.
  String? _matchProduct(String source) {
    final s = source.toLowerCase();
    if (s.contains('cabai rawit merah')) return 'Cabai Rawit Merah';
    if (s.contains('cabai merah keriting')) return 'Cabai Merah Keriting';
    if (s.contains('bawang merah')) return 'Bawang Merah';
    if (s.contains('bawang putih')) return 'Bawang Putih';
    if (s.contains('beras premium')) return 'Beras Premium';
    if (s.contains('beras medium')) return 'Beras Medium';
    if (s.contains('minyakita')) return 'Minyak Goreng';
    if (s.contains('gula')) return 'Gula Pasir';
    if (s.contains('tepung terigu') && !s.contains('curah')) return 'Tepung Terigu';
    if (s.contains('telur ayam')) return 'Telur Ayam Ras';
    if (s.contains('daging ayam')) return 'Daging Ayam Ras';
    if (s.contains('daging sapi')) return 'Daging Sapi';
    if (s.contains('ikan tongkol')) return 'Ikan Tongkol';
    return null;
  }
}
