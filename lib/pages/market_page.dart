import 'package:flutter/material.dart';

import '../data/market_data.dart';
import '../services/location_service.dart';
import '../theme/colors.dart';
import '../widgets/form_fields.dart';
import '../widgets/market_card.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  final searchController = TextEditingController();
  String selectedCity = 'Semua daerah';

  final cities = ['Semua daerah', ...jabarRegions];
  bool sortNearest = true;

  @override
  void initState() {
    super.initState();
    LocationController.instance.addListener(_onLocationChanged);
  }

  void _onLocationChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    LocationController.instance.removeListener(_onLocationChanged);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = markets.where((market) {
      final cityMatch =
          selectedCity == 'Semua daerah' || market.city == selectedCity;
      final query = searchController.text.toLowerCase();
      final searchMatch =
          '${market.name} ${market.city} ${market.address}'
              .toLowerCase()
              .contains(query);
      return cityMatch && searchMatch;
    }).toList();

    final loc = LocationController.instance;
    if (sortNearest && loc.hasLocation) {
      results.sort(
        (a, b) => loc.distanceTo(a)!.compareTo(loc.distanceTo(b)!),
      );
    }

    return CustomScrollView(
      slivers: [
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
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Daftar Pasar',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Temukan pasar tradisional di berbagai daerah Jawa Barat.',
                    style: TextStyle(color: Color(0xFFD8F1E3)),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: inputDecoration(
                      context,
                      'Cari nama pasar atau daerah...',
                      Icons.search,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCity,
                    decoration: inputDecoration(
                      context,
                      'Pilih daerah',
                      Icons.location_on_outlined,
                    ),
                    items: cities
                        .map(
                          (city) => DropdownMenuItem(
                            value: city,
                            child: Text(city),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(
                      () => selectedCity = value ?? 'Semua daerah',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${results.length} pasar ditemukan',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (loc.hasLocation)
                  FilterChip(
                    avatar: Icon(Icons.near_me, size: 16, color: context.appAccent),
                    label: const Text('Terdekat'),
                    selected: sortNearest,
                    onSelected: (v) => setState(() => sortNearest = v),
                  )
                else
                  TextButton.icon(
                    onPressed: () => loc.locate(),
                    icon: const Icon(Icons.my_location, size: 18),
                    label: const Text('Gunakan lokasi'),
                  ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => MarketCard(market: results[index]),
            childCount: results.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }
}
