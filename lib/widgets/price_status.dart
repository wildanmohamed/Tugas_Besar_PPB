import 'package:flutter/material.dart';

import '../services/price_service.dart';
import '../theme/colors.dart';

/// Baris status harga live (memuat / berhasil / gagal) + tombol segarkan.
class PriceStatusBar extends StatelessWidget {
  const PriceStatusBar({super.key});

  String _time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final service = PriceService.instance;
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        late final Widget leading;
        late final String text;
        VoidCallback? onRefresh = () => service.refresh();

        switch (service.status) {
          case PriceStatus.loading:
          case PriceStatus.idle:
            leading = const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            );
            text = 'Memuat harga terbaru...';
            onRefresh = null;
            break;
          case PriceStatus.ready:
            leading = Icon(Icons.circle, size: 12, color: context.appAccent);
            final stale = service.byProduct.values.where((p) => p.stale).length;
            text = 'LIVE • ${service.byProduct.length} komoditas dari Badan Pangan '
                'Nasional (rata-rata Jawa Barat) • ${_time(service.updatedAt!)}'
                '${stale > 0 ? '\n$stale komoditas belum dilaporkan hari ini, ditampilkan harga terakhir (label TERAKHIR).' : ''}';
            break;
          case PriceStatus.error:
            leading = const Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFF59E0B));
            text = 'Harga live gagal dimuat (${service.errorMessage ?? 'tidak diketahui'}). '
                'Memakai data contoh.';
            break;
        }

        return Container(
          margin: const EdgeInsets.fromLTRB(22, 4, 22, 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: context.appMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 8),
              Expanded(
                child: Text(text, style: const TextStyle(fontSize: 11.5, height: 1.3)),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Segarkan harga',
                onPressed: onRefresh,
                icon: Icon(Icons.refresh, size: 20, color: context.appAccent),
              ),
            ],
          ),
        );
      },
    );
  }
}
