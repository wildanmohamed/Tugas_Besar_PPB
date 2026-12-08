import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/news_data.dart';

/// Berita buatan admin (Firestore: news/{id}) + dokumen aslinya.
class RemoteNews {
  final String docId;
  final NewsItem item;

  const RemoteNews({required this.docId, required this.item});
}

class NewsRepository extends ChangeNotifier {
  NewsRepository._();

  static final NewsRepository instance = NewsRepository._();

  List<RemoteNews> remote = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  static const categories = [
    'Harga Pangan',
    'Infrastruktur',
    'Aktivitas Pasar',
    'Kebijakan',
    'UMKM',
  ];

  /// Berita admin (terbaru di atas) lalu berita bawaan aplikasi.
  List<NewsItem> get all => [...remote.map((r) => r.item), ...newsItems];

  void start() {
    if (_sub != null) return;
    _sub = FirebaseFirestore.instance
        .collection('news')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snap) {
        remote = snap.docs.map((d) {
          final data = d.data();
          final created = (data['createdAt'] as Timestamp?)?.toDate();
          return RemoteNews(
            docId: d.id,
            item: NewsItem(
              id: (data['id'] as num?)?.toInt() ?? d.id.hashCode,
              title: (data['title'] as String?) ?? '',
              category: (data['category'] as String?) ?? 'Aktivitas Pasar',
              summary: (data['summary'] as String?) ?? '',
              date: _relative(created),
              location: (data['location'] as String?) ?? 'Jawa Barat',
              image: (data['image'] as String?) ?? '',
              videoId: (data['videoId'] as String?) ?? '',
            ),
          );
        }).toList();
        notifyListeners();
      },
      onError: (Object e) => debugPrint('NewsRepository error: $e'),
    );
  }

  String _relative(DateTime? t) {
    if (t == null) return 'Baru saja';
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    if (diff.inDays < 14) return '${diff.inDays} hari lalu';
    return '${(diff.inDays / 7).floor()} minggu lalu';
  }

  // ----------------------------------------------------- khusus admin
  Future<void> add({
    required String title,
    required String category,
    required String location,
    required String summary,
    required String image,
    required String video,
    required String authorUid,
  }) {
    final vid = youtubeId(video);
    return FirebaseFirestore.instance.collection('news').add({
      'id': DateTime.now().millisecondsSinceEpoch,
      'title': title,
      'category': category,
      'location': location,
      'summary': summary,
      'image': image.isEmpty && vid.isNotEmpty ? youtubeThumbnail(vid) : image,
      'videoId': vid,
      'author': authorUid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(
    String docId, {
    required String title,
    required String category,
    required String location,
    required String summary,
    required String image,
    required String video,
  }) {
    final vid = youtubeId(video);
    return FirebaseFirestore.instance.collection('news').doc(docId).update({
      'title': title,
      'category': category,
      'location': location,
      'summary': summary,
      'image': image.isEmpty && vid.isNotEmpty ? youtubeThumbnail(vid) : image,
      'videoId': vid,
    });
  }

  Future<void> delete(String docId) {
    return FirebaseFirestore.instance.collection('news').doc(docId).delete();
  }
}
