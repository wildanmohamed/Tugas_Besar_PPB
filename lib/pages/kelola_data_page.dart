import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/market_data.dart';
import '../services/auth_service.dart';
import '../services/produk_repository.dart';
import '../theme/colors.dart';
import '../utils/app_info.dart';
import '../widgets/crud_toolbar.dart';
import '../widgets/produk_table.dart';

enum _Mode { view, add, edit }

/// Halaman tugas kelompok:
/// - App Bar : [NamaKelompok] [Kelas] – [Nama Aplikasi]
/// - TabBar  : Data & List Data
/// - Ikon CRUD: First, Prev, Next, Last, Refresh, Tambah, Edit, Hapus, Cari
/// - Bottom bar: Home & Profile
class KelolaDataPage extends StatefulWidget {
  /// Dipanggil saat ikon Home (0) atau Profile (4) di bottom bar ditekan.
  final ValueChanged<int> onGoTab;

  const KelolaDataPage({super.key, required this.onGoTab});

  @override
  State<KelolaDataPage> createState() => _KelolaDataPageState();
}

class _KelolaDataPageState extends State<KelolaDataPage>
    with SingleTickerProviderStateMixin {
  final repo = ProdukRepository.instance;
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final _formKey = GlobalKey<FormState>();

  // isian form
  final _nama = TextEditingController();
  final _harga = TextEditingController();
  final _ket = TextEditingController();
  String _kategori = ProdukRepository.kategoriList.first;
  late String _pasar = markets.first.name;
  String _satuan = ProdukRepository.satuanList.first;
  bool _tersedia = true;
  String _foto = '';

  _Mode _mode = _Mode.view;
  String _query = '';
  int _index = 0;
  bool _saving = false;
  String? _selectAfterLoad;

  @override
  void initState() {
    super.initState();
    repo.addListener(_onRepo);
    repo.start();
    _loadCurrent();
  }

  @override
  void dispose() {
    repo.removeListener(_onRepo);
    _tabs.dispose();
    _nama.dispose();
    _harga.dispose();
    _ket.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ data
  List<Produk> get _list => repo.search(_query);

  int get _safeIndex {
    final n = _list.length;
    if (n == 0) return 0;
    if (_index < 0) return 0;
    if (_index >= n) return n - 1;
    return _index;
  }

  Produk? get _current {
    final l = _list;
    return l.isEmpty ? null : l[_safeIndex];
  }

  void _onRepo() {
    if (!mounted) return;
    setState(() {
      final sel = _selectAfterLoad;
      if (sel != null) {
        final i = _list.indexWhere((p) => p.id == sel);
        if (i >= 0) {
          _index = i;
          _selectAfterLoad = null;
        }
      }
      if (_mode == _Mode.view) _loadCurrent();
    });
  }

  void _clearForm() {
    _nama.clear();
    _harga.clear();
    _ket.clear();
    _kategori = ProdukRepository.kategoriList.first;
    _pasar = markets.first.name;
    _satuan = ProdukRepository.satuanList.first;
    _tersedia = true;
    _foto = '';
  }

  void _loadCurrent() {
    final p = _current;
    if (p == null) {
      _clearForm();
      return;
    }
    _nama.text = p.nama;
    _harga.text = p.harga.toString();
    _ket.text = p.keterangan;
    _kategori = ProdukRepository.kategoriList.contains(p.kategori)
        ? p.kategori
        : ProdukRepository.kategoriList.first;
    _pasar = markets.any((m) => m.name == p.pasar) ? p.pasar : markets.first.name;
    _satuan = ProdukRepository.satuanList.contains(p.satuan)
        ? p.satuan
        : ProdukRepository.satuanList.first;
    _tersedia = p.tersedia;
    _foto = p.foto;
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // ----------------------------------------------------------- aksi CRUD
  void _go(int i) {
    final n = _list.length;
    if (n == 0) return;
    setState(() {
      _index = i < 0 ? 0 : (i >= n ? n - 1 : i);
      _loadCurrent();
    });
  }

  void _add() {
    setState(() {
      _mode = _Mode.add;
      _clearForm();
    });
    _tabs.animateTo(0);
  }

  void _edit() {
    if (_current == null) return;
    setState(() => _mode = _Mode.edit);
    _tabs.animateTo(0);
  }

  void _cancel() {
    setState(() {
      _mode = _Mode.view;
      _loadCurrent();
    });
  }

  Future<void> _refresh() async {
    await repo.refresh();
    if (!mounted) return;
    setState(() {
      _query = '';
      _index = 0;
      _loadCurrent();
    });
    _snack('Data dimuat ulang.');
  }

  Future<void> _search() async {
    final controller = TextEditingController(text: _query);
    final q = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cari Data'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Nama produk, kategori, atau pasar',
          ),
          onSubmitted: (v) => Navigator.pop(dialogContext, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, ''),
            child: const Text('Hapus Filter'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Cari'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (q == null) return;
    setState(() {
      _query = q.trim();
      _index = 0;
      _loadCurrent();
    });
    if (_query.isNotEmpty && _list.isEmpty) _snack('Data tidak ditemukan.');
  }

  Future<void> _delete() async {
    final p = _current;
    if (p == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus data?'),
        content: Text('"${p.nama}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await repo.delete(p.id);
      if (!mounted) return;
      setState(() {
        _index = _index > 0 ? _index - 1 : 0;
        _loadCurrent();
      });
      _snack('Data dihapus.');
    } catch (e) {
      _snack('Gagal menghapus: $e');
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = AuthService.instance.user;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      final base = _current;
      final isEdit = _mode == _Mode.edit && base != null;
      final produk = Produk(
        id: isEdit ? base!.id : '',
        nama: _nama.text.trim(),
        kategori: _kategori,
        pasar: _pasar,
        harga: int.parse(_harga.text.trim()),
        satuan: _satuan,
        tersedia: _tersedia,
        keterangan: _ket.text.trim(),
        foto: _foto,
        ownerUid: isEdit ? base!.ownerUid : user.uid,
      );

      if (isEdit) {
        await repo.update(produk);
      } else {
        final id = await repo.add(produk);
        _selectAfterLoad = id;
        final i = _list.indexWhere((p) => p.id == id);
        if (i >= 0) {
          _index = i;
          _selectAfterLoad = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _mode = _Mode.view;
        _saving = false;
        _loadCurrent();
      });
      _snack(isEdit ? 'Data diperbarui.' : 'Data ditambahkan.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(
        'Gagal menyimpan. Pastikan Firestore Rules untuk koleksi "produk" '
        'sudah dipublikasikan. ($e)',
      );
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        imageQuality: 60,
      );
      if (x == null) return;
      final bytes = await x.readAsBytes();
      if (bytes.length > 600 * 1024) {
        _snack('Foto terlalu besar. Pilih foto yang lebih kecil.');
        return;
      }
      setState(() => _foto = base64Encode(bytes));
    } catch (e) {
      _snack('Tidak dapat memilih foto: $e');
    }
  }

  // ------------------------------------------------------------- tampilan
  @override
  Widget build(BuildContext context) {
    final list = _list;
    final total = list.length;
    final idx = _safeIndex;
    final editing = _mode != _Mode.view;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          kAppBarTitle,
          maxLines: 2,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.edit_note), text: 'Data'),
            Tab(icon: Icon(Icons.table_chart_outlined), text: 'List Data'),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_query.isNotEmpty)
            Container(
              width: double.infinity,
              color: context.appMint,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.filter_alt, size: 18, color: context.appAccent),
                  const SizedBox(width: 6),
                  Expanded(child: Text('Filter: "$_query" • $total data')),
                  TextButton(
                    onPressed: () => setState(() {
                      _query = '';
                      _index = 0;
                      _loadCurrent();
                    }),
                    child: const Text('Hapus'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _formTab(editing),
                repo.loading
                    ? const Center(child: CircularProgressIndicator())
                    : ProdukTable(
                        items: list,
                        selectedIndex: idx,
                        onSelect: (i) {
                          if (editing) return;
                          setState(() {
                            _index = i;
                            _loadCurrent();
                          });
                          _tabs.animateTo(0);
                        },
                      ),
              ],
            ),
          ),
          Container(
            color: context.appSurface,
            padding: const EdgeInsets.only(top: 6, bottom: 2),
            child: Column(
              children: [
                Text(
                  editing
                      ? (_mode == _Mode.add ? 'Mode: Tambah data baru' : 'Mode: Edit data')
                      : (total == 0 ? 'Belum ada data' : 'Data ${idx + 1} dari $total'),
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                CrudToolbar(
                  canPrev: total > 0 && idx > 0,
                  canNext: total > 0 && idx < total - 1,
                  hasData: total > 0,
                  editing: editing,
                  onFirst: () => _go(0),
                  onPrev: () => _go(idx - 1),
                  onNext: () => _go(idx + 1),
                  onLast: () => _go(total - 1),
                  onRefresh: _refresh,
                  onAdd: _add,
                  onEdit: _edit,
                  onDelete: _delete,
                  onSearch: _search,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        type: BottomNavigationBarType.fixed,
        backgroundColor: context.appSurface,
        selectedItemColor: muted,
        unselectedItemColor: muted,
        onTap: (i) {
          widget.onGoTab(i == 0 ? 0 : 4);
          Navigator.of(context).pop();
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _formTab(bool editing) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        children: [
          if (repo.error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0x1FE53935),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Data belum bisa dimuat. Pastikan Firestore Rules untuk koleksi '
                '"produk" sudah dipublikasikan.\n${repo.error}',
                style: const TextStyle(color: Color(0xFFE53935), fontSize: 12),
              ),
            ),
          TextFormField(
            controller: _nama,
            enabled: editing,
            decoration: const InputDecoration(
              labelText: 'Nama Produk',
              prefixIcon: Icon(Icons.shopping_basket_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nama produk wajib diisi' : null,
          ),
          const SizedBox(height: 14),
          const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final k in ProdukRepository.kategoriList)
                ChoiceChip(
                  label: Text(k),
                  selected: _kategori == k,
                  onSelected: editing ? (_) => setState(() => _kategori = k) : null,
                ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _pasar,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Pasar',
              prefixIcon: Icon(Icons.storefront_outlined),
              border: OutlineInputBorder(),
            ),
            items: [
              for (final m in markets)
                DropdownMenuItem(value: m.name, child: Text(m.name, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: editing ? (v) => setState(() => _pasar = v ?? _pasar) : null,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _harga,
                  enabled: editing,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      int.tryParse((v ?? '').trim()) == null ? 'Isi harga (angka)' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<String>(
                  value: _satuan,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Satuan',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final s in ProdukRepository.satuanList)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: editing ? (v) => setState(() => _satuan = v ?? _satuan) : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Stok tersedia'),
            value: _tersedia,
            onChanged: editing ? (v) => setState(() => _tersedia = v) : null,
          ),
          TextFormField(
            controller: _ket,
            enabled: editing,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Keterangan',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Foto', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              ProdukFoto(foto: _foto, size: 110, radius: 14),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: editing ? _pickPhoto : null,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Pilih Foto'),
                  ),
                  if (editing && _foto.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() => _foto = ''),
                      child: const Text('Hapus Foto'),
                    ),
                ],
              ),
            ],
          ),
          if (editing) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : _cancel,
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(_saving ? 'Menyimpan...' : 'Simpan'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
