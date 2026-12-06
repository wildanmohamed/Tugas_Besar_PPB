import 'package:flutter/material.dart';

import '../data/market_data.dart';
import '../services/location_service.dart';
import '../theme/colors.dart';

/// Kartu "Lokasi Saya" untuk beranda: status GPS + pasar terdekat.
class LocationBanner extends StatelessWidget {
  final void Function(Market market) onOpenMarket;

  const LocationBanner({super.key, required this.onOpenMarket});

  @override
  Widget build(BuildContext context) {
    final loc = LocationController.instance;
    return AnimatedBuilder(
      animation: loc,
      builder: (context, _) {
        return Container(
          margin: const EdgeInsets.fromLTRB(22, 14, 22, 0),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.appSurface,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: context.appOutline),
          ),
          child: _content(context, loc),
        );
      },
    );
  }

  Widget _content(BuildContext context, LocationController loc) {
    switch (loc.status) {
      case LocationStatus.loading:
        return Row(
          children: [
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Mencari lokasi Anda...')),
          ],
        );
      case LocationStatus.ready:
        return _ready(context, loc);
      case LocationStatus.serviceOff:
        return _message(
          context,
          'GPS / layanan lokasi sedang mati. Nyalakan agar jarak ke pasar bisa dihitung.',
          'Buka Pengaturan Lokasi',
          loc.openLocationSettings,
        );
      case LocationStatus.denied:
        return _message(
          context,
          'Izin lokasi ditolak. Izinkan lokasi untuk melihat pasar terdekat.',
          'Izinkan Lokasi',
          loc.locate,
        );
      case LocationStatus.deniedForever:
        return _message(
          context,
          'Izin lokasi diblokir. Aktifkan lewat pengaturan aplikasi.',
          'Buka Pengaturan',
          loc.openAppSettings,
        );
      case LocationStatus.error:
        return _message(
          context,
          'Lokasi belum berhasil didapat. Pastikan GPS aktif dan coba lagi.',
          'Coba Lagi',
          loc.locate,
        );
      case LocationStatus.idle:
        return _message(
          context,
          'Aktifkan lokasi untuk melihat jarak dan pasar terdekat dari Anda.',
          'Aktifkan Lokasi',
          loc.locate,
        );
    }
  }

  Widget _message(
    BuildContext context,
    String text,
    String button,
    Future<void> Function() onPressed,
  ) {
    return Row(
      children: [
        _icon(context, Icons.location_searching),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: const TextStyle(fontSize: 12.5, height: 1.35)),
              const SizedBox(height: 4),
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => onPressed(),
                child: Text(button),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ready(BuildContext context, LocationController loc) {
    final p = loc.position!;
    final nearest = loc.nearestMarket;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _icon(context, Icons.my_location),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lokasi Anda terdeteksi',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${p.latitude.toStringAsFixed(5)}, '
                    '${p.longitude.toStringAsFixed(5)}  •  akurasi ± ${p.accuracy.round()} m',
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Perbarui lokasi',
              onPressed: () => loc.locate(),
              icon: Icon(Icons.refresh, color: context.appAccent),
            ),
          ],
        ),
        if (nearest != null) ...[
          const Divider(height: 18),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onOpenMarket(nearest),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  const Text('Pasar terdekat', style: TextStyle(color: muted, fontSize: 12)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      nearest.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    formatDistance(loc.distanceTo(nearest)!),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: context.appAccent,
                    ),
                  ),
                  Icon(Icons.chevron_right, color: context.appAccent),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _icon(BuildContext context, IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: context.appMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: context.appAccent, size: 22),
    );
  }
}

/// Chip jarak + perkiraan waktu. Tidak tampil bila lokasi belum diketahui.
class DistanceChip extends StatelessWidget {
  final Market market;

  const DistanceChip({super.key, required this.market});

  @override
  Widget build(BuildContext context) {
    final loc = LocationController.instance;
    return AnimatedBuilder(
      animation: loc,
      builder: (context, _) {
        final d = loc.distanceTo(market);
        if (d == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: context.appMint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.near_me, size: 14, color: context.appAccent),
                  const SizedBox(width: 5),
                  Text(
                    '${formatDistance(d)}  •  ${formatTravelTime(d)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: context.appAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Teks jarak singkat (mis. "2,3 km") untuk kartu kecil.
class DistanceText extends StatelessWidget {
  final Market market;
  final double fontSize;

  const DistanceText({super.key, required this.market, this.fontSize = 10});

  @override
  Widget build(BuildContext context) {
    final loc = LocationController.instance;
    return AnimatedBuilder(
      animation: loc,
      builder: (context, _) {
        final d = loc.distanceTo(market);
        if (d == null) return const SizedBox.shrink();
        return Text(
          '📍 ${formatDistance(d)}',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: context.appAccent,
          ),
        );
      },
    );
  }
}
