import 'package:flutter/material.dart';

import '../services/news_repository.dart';
import '../theme/colors.dart';
import '../widgets/news_card.dart';

class SavedPage extends StatelessWidget {
  final Set<int> savedIds;
  final ValueChanged<int> onSave;
  final VoidCallback onExplore;

  const SavedPage({
    super.key,
    required this.savedIds,
    required this.onSave,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final items =
        NewsRepository.instance.all.where((item) => savedIds.contains(item.id)).toList();

    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF087B4B), Color(0xFF005C38)],
            ),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.17),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.bookmark,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Favorit',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${items.length} berita',
                      style: const TextStyle(color: Color(0xFFD8F1E3)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.bookmark_border,
                        size: 82,
                        color: Color(0xFFBDBDBD),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Belum Ada Berita Tersimpan',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 35),
                        child: Text(
                          'Simpan berita favorit agar mudah ditemukan kembali.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted, fontSize: 15),
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: onExplore,
                        icon: const Icon(Icons.explore),
                        label: const Text('Jelajahi Berita'),
                        style: FilledButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: ink,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView(
                  children: items
                      .map(
                        (item) => NewsCard(
                          item: item,
                          saved: true,
                          onSave: () => onSave(item.id),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}
