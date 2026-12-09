import 'dart:convert';

import 'package:flutter/material.dart';

import '../pages/market_detail_page.dart';
import '../services/produk_repository.dart';
import '../theme/colors.dart';

/// Foto produk dari teks base64 (dengan ikon cadangan bila kosong/rusak).
class ProdukFoto extends StatelessWidget {
  final String foto;
  final double size;
  final double radius;

  const ProdukFoto({
    super.key,
    required this.foto,
    required this.size,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      color: context.appMint,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: context.appAccent,
        size: size * 0.45,
      ),
    );
    if (foto.isEmpty)
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: fallback,
      );
    try {
      final bytes = base64Decode(foto);
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => fallback,
        ),
      );
    } catch (_) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: fallback,
      );
    }
  }
}

/// Tabel "List Data". Ketuk baris untuk memilih data.
class ProdukTable extends StatelessWidget {
  final List<Produk> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const ProdukTable({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Belum ada data.\nGunakan ikon Tambah (+) di bawah untuk menambah data.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, height: 1.5),
          ),
        ),
      );
    }
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          showCheckboxColumn: false,
          columnSpacing: 22,
          headingRowHeight: 44,
          dataRowMinHeight: 52,
          dataRowMaxHeight: 52,
          columns: const [
            DataColumn(label: Text('No')),
            DataColumn(label: Text('Foto')),
            DataColumn(label: Text('Nama Produk')),
            DataColumn(label: Text('Kategori')),
            DataColumn(label: Text('Pasar')),
            DataColumn(label: Text('Harga'), numeric: true),
            DataColumn(label: Text('Satuan')),
            DataColumn(label: Text('Tersedia')),
          ],
          rows: [
            for (var i = 0; i < items.length; i++)
              DataRow(
                selected: i == selectedIndex,
                onSelectChanged: (_) => onSelect(i),
                cells: [
                  DataCell(Text('${i + 1}')),
                  DataCell(ProdukFoto(foto: items[i].foto, size: 38)),
                  DataCell(
                    Text(
                      items[i].nama,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  DataCell(Text(items[i].kategori)),
                  DataCell(Text(items[i].pasar)),
                  DataCell(Text(formatRupiah(items[i].harga))),
                  DataCell(Text(items[i].satuan)),
                  DataCell(
                    Icon(
                      items[i].tersedia ? Icons.check_circle : Icons.cancel,
                      color: items[i].tersedia
                          ? context.appAccent
                          : const Color(0xFFE53935),
                      size: 20,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
