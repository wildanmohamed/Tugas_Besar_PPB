import 'package:flutter/material.dart';

import '../data/news_data.dart';
import '../theme/colors.dart';
import '../widgets/app_images.dart';
import '../widgets/news_video.dart';

class NewsDetailPage extends StatelessWidget {
  final NewsItem item;
  final bool saved;
  final VoidCallback onSave;

  const NewsDetailPage({
    super.key,
    required this.item,
    required this.saved,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Berita'),
        actions: [
          IconButton(
            onPressed: onSave,
            icon: Icon(
              saved ? Icons.bookmark : Icons.bookmark_border,
              color: context.appAccent,
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          if (item.isVideo)
            NewsVideo(videoId: item.videoId, source: item.videoSource)
          else
            NewsImage(item.image, width: double.infinity, height: 235),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  label: Text(item.category),
                  backgroundColor: gold.withOpacity(0.2),
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${item.date} • ${item.location}',
                  style: const TextStyle(color: muted),
                ),
                const Divider(height: 30),
                Text(
                  item.summary,
                  style: const TextStyle(fontSize: 16, height: 1.7),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Informasi PasarJabar',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Konten ini merupakan contoh informasi untuk demonstrasi. '
                  'Periksa sumber resmi pemerintah daerah atau pengelola pasar '
                  'untuk memastikan informasi terbaru.',
                  style: TextStyle(color: muted, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
