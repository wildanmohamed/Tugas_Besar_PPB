import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/market_data.dart';

Future<void> _open(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) throw Exception('Tidak dapat membuka tautan');
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Tidak dapat membuka aplikasi peta.')),
    );
  }
}

/// Membuka rute ke pasar di Google Maps (titik awal = lokasi pengguna).
/// mode: driving | two-wheeler | walking | bicycling | transit
Future<void> openDirections(
  BuildContext context,
  Market market, {
  String mode = 'driving',
}) {
  return _open(
    context,
    'https://www.google.com/maps/dir/?api=1'
    '&destination=${market.lat},${market.lng}&travelmode=$mode',
  );
}

/// Membuka lokasi pasar di aplikasi peta.
Future<void> openMapPin(BuildContext context, Market market) {
  return _open(
    context,
    'https://www.google.com/maps/search/?api=1&query=${market.lat},${market.lng}',
  );
}

/// Membuka tautan apa pun di aplikasi/browser bawaan perangkat.
Future<void> openExternal(BuildContext context, String url) => _open(context, url);
