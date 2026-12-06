import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../data/market_data.dart';

enum LocationStatus {
  idle,
  loading,
  ready,
  serviceOff,
  denied,
  deniedForever,
  error,
}

/// Mengelola GPS: izin, posisi pengguna, dan pembaruan posisi.
/// Dipakai lewat `LocationController.instance`. Widget cukup mendengarkan
/// (AnimatedBuilder / addListener) untuk ikut diperbarui.
class LocationController extends ChangeNotifier {
  LocationController._();

  static final LocationController instance = LocationController._();

  LocationStatus status = LocationStatus.idle;
  Position? position;
  StreamSubscription<Position>? _subscription;

  bool get hasLocation => position != null;

  void _setStatus(LocationStatus value) {
    status = value;
    notifyListeners();
  }

  /// Dipanggil saat aplikasi dibuka. Hanya berjalan bila izin SUDAH pernah
  /// diberikan, jadi tidak memunculkan dialog izin yang mengejutkan.
  Future<void> tryAuto() async {
    if (status == LocationStatus.loading || hasLocation) return;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        await locate();
      }
    } catch (_) {
      // abaikan: pengguna masih bisa menekan tombol "Aktifkan Lokasi".
    }
  }

  /// Meminta izin (bila perlu) lalu mengambil posisi saat ini.
  Future<void> locate() async {
    if (status == LocationStatus.loading) return;
    _setStatus(LocationStatus.loading);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _setStatus(LocationStatus.serviceOff);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        _setStatus(LocationStatus.denied);
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        _setStatus(LocationStatus.deniedForever);
        return;
      }

      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      _setStatus(LocationStatus.ready);
      _startTracking();
    } catch (_) {
      // Bila sudah punya posisi sebelumnya, tetap pakai posisi itu.
      _setStatus(hasLocation ? LocationStatus.ready : LocationStatus.error);
    }
  }

  void _startTracking() {
    if (_subscription != null) return;
    _subscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 50, // perbarui tiap bergerak >= 50 m
      ),
    ).listen(
      (p) {
        position = p;
        status = LocationStatus.ready;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  /// Jarak garis lurus (meter) dari pengguna ke pasar, atau null bila
  /// lokasi belum diketahui.
  double? distanceTo(Market market) {
    final p = position;
    if (p == null) return null;
    return Geolocator.distanceBetween(
      p.latitude,
      p.longitude,
      market.lat,
      market.lng,
    );
  }

  /// Pasar terdekat dari posisi pengguna.
  Market? get nearestMarket {
    if (!hasLocation) return null;
    Market? best;
    var bestDistance = double.infinity;
    for (final m in markets) {
      final d = distanceTo(m)!;
      if (d < bestDistance) {
        bestDistance = d;
        best = m;
      }
    }
    return best;
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }
}

/// 850 -> "850 m", 2345 -> "2,3 km"
String formatDistance(double meters) {
  if (meters < 1000) return '${meters.round()} m';
  final km = (meters / 1000).toStringAsFixed(1).replaceAll('.', ',');
  return '$km km';
}

/// Perkiraan waktu tempuh berkendara. Jarak jalan dianggap 1,3x garis lurus
/// dengan kecepatan rata-rata 35 km/jam. Hanya perkiraan kasar.
String formatTravelTime(double meters) {
  final minutes = ((meters / 1000 * 1.3) / 35 * 60).round();
  if (minutes < 1) return '< 1 mnt';
  if (minutes < 60) return '± $minutes mnt';
  return '± ${minutes ~/ 60} j ${minutes % 60} mnt';
}
