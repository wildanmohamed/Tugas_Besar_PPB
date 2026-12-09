import 'package:flutter/material.dart';

import 'kelola_data_page.dart';

import '../data/market_data.dart';
import 'market_detail_page.dart';
import '../services/location_service.dart';
import '../services/news_repository.dart';
import '../services/price_service.dart';
import '../theme/colors.dart';
import '../utils/dialogs.dart';
import '../widgets/app_images.dart';
import '../widgets/location_widgets.dart';
import '../widgets/news_card.dart';

class HomePage extends StatefulWidget {
  final Set<int> savedIds;
  final ValueChanged<int> onSave;
  final ValueChanged<int> onTab;

  const HomePage({
    super.key,
    required this.savedIds,
    required this.onSave,
    required this.onTab,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    LocationController.instance.tryAuto();
    PriceService.instance.ensureFresh();
    NewsRepository.instance.addListener(_onNews);
  }

  void _onNews() {
    if (mounted) setState(() {});
  }

  final searchController = TextEditingController();
  String category = 'Semua';

  final categories = const [
    'Semua',
    'Video',
    'Harga Pangan',
    'Infrastruktur',
    'Aktivitas Pasar',
    'Kebijakan',
    'UMKM',
  ];

  @override
  void dispose() {
    NewsRepository.instance.removeListener(_onNews);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = NewsRepository.instance.all.where((item) {
      final matchesCategory =
          category == 'Semua' ||
              (category == 'Video' ? item.isVideo : item.category == category);
      final query = searchController.text.toLowerCase();
      final matchesSearch =
          '${item.title} ${item.summary} ${item.location}'
              .toLowerCase()
              .contains(query);
      return matchesCategory && matchesSearch;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF087B4B), Color(0xFF005C38)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(34),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 27),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PasarJabar',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Informasi Pasar Tradisional di Jawa Barat',
                              style: TextStyle(
                                color: Color(0xFFD8F1E3),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => showMessage(
                          context,
                          'Belum ada notifikasi baru.',
                        ),
                        icon: const Icon(
                          Icons.notifications,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Kenali Pasarnya,\nTemukan Informasinya!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(color: context.appText),
                    decoration: InputDecoration(
                      hintText: 'Cari pasar atau berita di Jawa Barat...',
                      prefixIcon: const Icon(Icons.search, color: muted),
                      filled: true,
                      fillColor: context.appSurface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 19, 20, 10),
            child: Row(
              children: [
                _homeShortcut(
                  context,
                  Icons.storefront_rounded,
                  'Daftar\nPasar',
                  () => widget.onTab(1),
                ),
                _homeShortcut(
                  context,
                  Icons.location_on_rounded,
                  'Lokasi\nPasar',
                  () => widget.onTab(1),
                ),
                _homeShortcut(
                  context,
                  Icons.favorite_rounded,
                  'Favorit',
                  () => widget.onTab(2),
                ),
                _homeShortcut(
                  context,
                  Icons.info_rounded,
                  'Tentang',
                  () => widget.onTab(3),
                ),
                _homeShortcut(
                  context,
                  Icons.table_chart_rounded,
                  'Kelola\nData',
                  () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => KelolaDataPage(onGoTab: widget.onTab),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: LocationBanner(
            onOpenMarket: (market) => openMarketDetail(context, market),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 13, 22, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pasar Populer',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                ),
                TextButton(
                  onPressed: () => widget.onTab(1),
                  child: const Text('Lihat Semua ›'),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 166,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: popularMarkets.length,
              itemBuilder: (context, index) {
                final market = popularMarkets[index];
                return InkWell(
                  onTap: () => openMarketDetail(context, market),
                  borderRadius: BorderRadius.circular(17),
                  child: Container(
                    width: 145,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: context.appSurface,
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(17),
                            ),
                            child: MarketImage(
                              market: market,
                              width: double.infinity,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(9),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                market.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                market.city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: muted,
                                ),
                              ),
                              DistanceText(market: market),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 23, 22, 10),
            child: Text(
              'Berita Terbaru',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 43,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 17),
              children: categories.map((item) {
                final selected = category == item;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(item),
                    selected: selected,
                    selectedColor: const Color(0xFF07834F),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : context.appText,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal,
                    ),
                    backgroundColor: context.appSurface,
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF07834F)
                          : context.appOutline,
                    ),
                    onSelected: (_) => setState(() => category = item),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        if (filtered.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: Text('Berita tidak ditemukan.')),
            ),
          ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = filtered[index];
              return NewsCard(
                item: item,
                saved: widget.savedIds.contains(item.id),
                onSave: () => widget.onSave(item.id),
              );
            },
            childCount: filtered.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }

  Widget _homeShortcut(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Container(
            height: 94,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            decoration: BoxDecoration(
              color: context.appSurface,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: context.appOutline),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: const Color(0xFF07834F), size: 27),
                const SizedBox(height: 7),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
