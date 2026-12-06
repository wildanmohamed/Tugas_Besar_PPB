import 'package:flutter/material.dart';

import '../data/market_data.dart';
import 'package:latlong2/latlong.dart';

import '../services/location_service.dart';
import '../services/navigation_service.dart';
import '../services/price_service.dart';
import '../theme/colors.dart';
import '../widgets/app_images.dart';
import '../widgets/market_map.dart';
import '../widgets/price_status.dart';

/// Membuka halaman detail pasar (daftar produk + harga).
void openMarketDetail(BuildContext context, Market market) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MarketDetailPage(market: market),
    ),
  );
}

/// Format rupiah tanpa package tambahan: 38000 -> "Rp 38.000".
String formatRupiah(int value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final remaining = s.length - i;
    buffer.write(s[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write('.');
  }
  return 'Rp $buffer';
}

/// Ganti harga produk dengan data live bila tersedia.
List<Product> _applyLive(List<Product> base, Map<String, LivePrice> live) {
  return base.map((p) {
    final l = live[p.name];
    if (l == null) return p;
    return Product(
      name: p.name,
      category: p.category,
      price: l.price.round(),
      unit: p.unit,
      change: l.changePercent,
      keyword: p.keyword,
      live: true,
      stale: l.stale,
    );
  }).toList();
}

/// Gambar produk (aset lokal) dengan emoji kategori sebagai cadangan.
class ProductImage extends StatelessWidget {
  final Product product;
  final double size;
  final double radius;

  const ProductImage({
    super.key,
    required this.product,
    required this.size,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: context.appMint,
      child: Text(
        product.category.emoji,
        style: TextStyle(fontSize: size * 0.45),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        product.imageAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => fallback,
      ),
    );
  }
}

class MarketDetailPage extends StatefulWidget {
  final Market market;

  const MarketDetailPage({super.key, required this.market});

  @override
  State<MarketDetailPage> createState() => _MarketDetailPageState();
}

class _MarketDetailPageState extends State<MarketDetailPage> {
  final searchController = TextEditingController();
  late final List<Product> baseProducts;
  ProductCategory? selectedCategory; // null = semua kategori

  @override
  void initState() {
    super.initState();
    baseProducts = widget.market.products;
    PriceService.instance.addListener(_onPrices);
    PriceService.instance.ensureFresh();
  }

  void _onPrices() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    PriceService.instance.removeListener(_onPrices);
    searchController.dispose();
    super.dispose();
  }

  void _showProduct(Product product) {
    final market = widget.market;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ProductImage(product: product, size: 200, radius: 20),
            ),
            const SizedBox(height: 16),
            Text(
              product.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${product.category.emoji} ${product.category.label}',
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 12),
            Text(
              '${formatRupiah(product.price)} / ${product.unit}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: sheetContext.appAccent,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.stale
                  ? 'Harga terakhir yang dilaporkan (rata-rata Jawa Barat, Badan Pangan Nasional). Hari ini belum diperbarui oleh sumber.'
                  : product.live
                      ? 'Harga LIVE: rata-rata Jawa Barat dari Panel Harga Badan Pangan Nasional.'
                      : 'Harga contoh di ${market.name}, ${market.city}.',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final market = widget.market;
    final query = searchController.text.trim().toLowerCase();
    final products = _applyLive(baseProducts, PriceService.instance.byProduct);

    final filtered = products.where((p) {
      final categoryMatch =
          selectedCategory == null || p.category == selectedCategory;
      final searchMatch = query.isEmpty || p.name.toLowerCase().contains(query);
      return categoryMatch && searchMatch;
    }).toList();

    final categories = ProductCategory.values
        .where((c) => products.any((p) => p.category == c))
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ---------- Header ----------
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF087B4B), Color(0xFF005C38)],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(12, 8, 22, 24),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            market.name,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: Color(0xFFD8F1E3),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  market.city,
                                  style: const TextStyle(
                                    color: Color(0xFFD8F1E3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---------- Info pasar ----------
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(22, 18, 22, 6),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.appSurface,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: MarketImage(
                      market: market,
                      width: double.infinity,
                      height: 150,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    market.description,
                    style: const TextStyle(color: muted, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: context.appAccent,
                        size: 17,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          market.address,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: context.appAccent,
                        size: 17,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        market.hours,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ---------- Lokasi, jarak, peta, rute ----------
          SliverToBoxAdapter(child: _LocationCard(market: market)),

          // ---------- Pencarian produk ----------
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 4),
              child: TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari produk (cabai, beras, kaos...)',
                  prefixIcon: const Icon(Icons.search, color: muted),
                  filled: true,
                  fillColor: context.appSurface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          // ---------- Filter kategori ----------
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  _categoryChip(
                    context,
                    label: 'Semua',
                    selected: selectedCategory == null,
                    onTap: () => setState(() => selectedCategory = null),
                  ),
                  for (final c in categories)
                    _categoryChip(
                      context,
                      label: '${c.emoji} ${c.label}',
                      selected: selectedCategory == c,
                      onTap: () => setState(() => selectedCategory = c),
                    ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: PriceStatusBar()),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 8),
              child: Text(
                '${filtered.length} produk',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          // ---------- Daftar produk ----------
          if (filtered.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    'Produk tidak ditemukan.',
                    style: TextStyle(color: muted),
                  ),
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _ProductTile(
                  product: filtered[index],
                  onTap: () => _showProduct(filtered[index]),
                ),
                childCount: filtered.length,
              ),
            ),

          // ---------- Catatan ----------
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(22, 10, 22, 30),
              child: Text(
                'Catatan: produk berlabel LIVE memakai harga rata-rata Jawa Barat '
                'dari Badan Pangan Nasional (diperbarui harian, bukan harga '
                'per pasar). Produk lain memakai data contoh. Gambar produk '
                'berupa ilustrasi.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: context.appMint,
        backgroundColor: context.appSurface,
        labelStyle: TextStyle(
          color: selected ? context.appAccent : context.appText,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide(
          color: selected ? gold : context.appOutline,
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const _ProductTile({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final change = product.live ? product.change : 0.0;
    final Color changeColor;
    final IconData changeIcon;
    if (change > 0) {
      changeColor = const Color(0xFFE5645F);
      changeIcon = Icons.arrow_drop_up;
    } else if (change < 0) {
      changeColor = context.isDark ? darkAccent : gold;
      changeIcon = Icons.arrow_drop_down;
    } else {
      changeColor = muted;
      changeIcon = Icons.remove;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 6),
      child: Material(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ProductImage(product: product, size: 58),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            product.category.label,
                            style: const TextStyle(color: muted, fontSize: 12),
                          ),
                          if (product.live) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: context.appMint,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                product.stale ? 'TERAKHIR' : 'LIVE',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                  color: context.appAccent,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatRupiah(product.price),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: context.appAccent,
                      ),
                    ),
                    Text(
                      'per ${product.unit}',
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                    if (change != 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(changeIcon, color: changeColor, size: 18),
                          Text(
                            '${change.abs().toStringAsFixed(1)}%',
                            style: TextStyle(
                              color: changeColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


/// Kartu lokasi: jarak dari pengguna, peta, dan tombol rute.
class _LocationCard extends StatelessWidget {
  final Market market;

  const _LocationCard({required this.market});

  void _chooseRoute(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pilih moda perjalanan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.directions_car),
              title: const Text('Mobil'),
              onTap: () {
                Navigator.pop(sheetContext);
                openDirections(context, market, mode: 'driving');
              },
            ),
            ListTile(
              leading: const Icon(Icons.two_wheeler),
              title: const Text('Motor'),
              onTap: () {
                Navigator.pop(sheetContext);
                openDirections(context, market, mode: 'two-wheeler');
              },
            ),
            ListTile(
              leading: const Icon(Icons.directions_walk),
              title: const Text('Jalan kaki'),
              onTap: () {
                Navigator.pop(sheetContext);
                openDirections(context, market, mode: 'walking');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocationController.instance;
    return AnimatedBuilder(
      animation: loc,
      builder: (context, _) {
        final distance = loc.distanceTo(market);
        final p = loc.position;
        final user = p == null ? null : LatLng(p.latitude, p.longitude);

        return Container(
          margin: const EdgeInsets.fromLTRB(22, 6, 22, 6),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.appSurface,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.directions, color: context.appAccent),
                  const SizedBox(width: 8),
                  const Text(
                    'Lokasi & Jarak',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (distance != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatDistance(distance),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: context.appAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          'dari lokasi Anda (garis lurus)\n'
                          '${formatTravelTime(distance)} berkendara (perkiraan)',
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Aktifkan lokasi untuk melihat jarak dan rute ke pasar ini.',
                        style: TextStyle(color: muted, fontSize: 12.5),
                      ),
                    ),
                    TextButton(
                      onPressed: loc.status == LocationStatus.loading
                          ? null
                          : () => loc.locate(),
                      child: Text(
                        loc.status == LocationStatus.loading
                            ? 'Mencari...'
                            : 'Aktifkan',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              MarketMap(market: market, user: user),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _chooseRoute(context),
                      icon: const Icon(Icons.directions),
                      label: const Text('Rute'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => openMapPin(context, market),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Buka Peta'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Koordinat perkiraan: ${market.lat.toStringAsFixed(4)}, '
                '${market.lng.toStringAsFixed(4)}',
                style: const TextStyle(color: muted, fontSize: 11),
              ),
            ],
          ),
        );
      },
    );
  }
}
