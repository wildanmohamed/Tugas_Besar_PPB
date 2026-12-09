import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Satu data produk pasar (koleksi Firestore: produk/{id}).
class Produk {
  final String id;
  final String nama;
  final String kategori;
  final String pasar;
  final int harga;
  final String satuan;
  final bool tersedia;
  final String keterangan;

  /// Foto dalam bentuk teks base64 (kecil, hasil kompres). Kosong = tanpa foto.
  final String foto;
  final String ownerUid;

  const Produk({
    this.id = '',
    required this.nama,
    required this.kategori,
    required this.pasar,
    required this.harga,
    required this.satuan,
    required this.tersedia,
    required this.keterangan,
    required this.foto,
    required this.ownerUid,
  });

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'kategori': kategori,
        'pasar': pasar,
        'harga': harga,
        'satuan': satuan,
        'tersedia': tersedia,
        'keterangan': keterangan,
        'foto': foto,
        'ownerUid': ownerUid,
      };

  factory Produk.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Produk(
      id: d.id,
      nama: (m['nama'] as String?) ?? '',
      kategori: (m['kategori'] as String?) ?? '',
      pasar: (m['pasar'] as String?) ?? '',
      harga: (m['harga'] as num?)?.toInt() ?? 0,
      satuan: (m['satuan'] as String?) ?? 'kg',
      tersedia: (m['tersedia'] as bool?) ?? true,
      keterangan: (m['keterangan'] as String?) ?? '',
      foto: (m['foto'] as String?) ?? '',
      ownerUid: (m['ownerUid'] as String?) ?? '',
    );
  }
}

/// Akses data produk: baca (realtime), tambah, ubah, hapus, cari.
class ProdukRepository extends ChangeNotifier {
  ProdukRepository._();

  static final ProdukRepository instance = ProdukRepository._();

  static const kategoriList = ['Sayur', 'Buah', 'Sembako', 'Ikan & Daging', 'Pakaian'];
  static const satuanList = ['kg', 'ikat', 'buah', 'liter', 'pcs', 'pasang'];

  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('produk');

  List<Produk> items = [];
  bool loading = true;
  String? error;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  void start() {
    if (_sub != null) return;
    _listen();
  }

  void _listen() {
    _sub = _col.orderBy('createdAt').snapshots().listen(
      (snap) {
        items = snap.docs.map(Produk.fromDoc).toList();
        loading = false;
        error = null;
        notifyListeners();
      },
      onError: (Object e) {
        loading = false;
        error = '$e';
        notifyListeners();
      },
    );
  }

  /// Muat ulang data dari server.
  Future<void> refresh() async {
    await _sub?.cancel();
    _sub = null;
    loading = true;
    notifyListeners();
    _listen();
  }

  List<Produk> search(String query) {
    final k = query.trim().toLowerCase();
    if (k.isEmpty) return items;
    return items
        .where((p) => '${p.nama} ${p.kategori} ${p.pasar}'.toLowerCase().contains(k))
        .toList();
  }

  Future<String> add(Produk p) async {
    final ref = await _col.add({
      ...p.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> update(Produk p) => _col.doc(p.id).update(p.toMap());

  Future<void> delete(String id) => _col.doc(id).delete();
}
