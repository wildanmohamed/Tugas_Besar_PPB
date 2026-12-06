import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/market_data.dart';

/// Peta kecil (OpenStreetMap) berisi lokasi pasar dan posisi pengguna.
class MarketMap extends StatelessWidget {
  final Market market;
  final LatLng? user;

  const MarketMap({super.key, required this.market, this.user});

  @override
  Widget build(BuildContext context) {
    final marketPoint = LatLng(market.lat, market.lng);
    final u = user;

    final options = u == null
        ? MapOptions(
            initialCenter: marketPoint,
            initialZoom: 15,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
            ),
          )
        : MapOptions(
            initialCameraFit: CameraFit.coordinates(
              coordinates: [marketPoint, u],
              padding: const EdgeInsets.all(48),
              maxZoom: 16,
            ),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
            ),
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 210,
        child: FlutterMap(
          // key supaya peta dibuat ulang saat posisi pengguna berubah jauh
          key: ValueKey('${market.name}-${u == null ? 'x' : 'u'}'),
          options: options,
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.pasar_jabar',
            ),
            if (u != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [u, marketPoint],
                    strokeWidth: 3,
                    color: const Color(0xFF07834F),
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: marketPoint,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: const Icon(
                    Icons.location_on,
                    color: Color(0xFFE53935),
                    size: 42,
                  ),
                ),
                if (u != null)
                  Marker(
                    point: u,
                    width: 24,
                    height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E88E5),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
