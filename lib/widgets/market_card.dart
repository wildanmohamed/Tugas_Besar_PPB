import 'package:flutter/material.dart';

import '../data/market_data.dart';
import '../pages/market_detail_page.dart';
import '../theme/colors.dart';
import 'app_images.dart';
import 'location_widgets.dart';

class MarketCard extends StatelessWidget {
  final Market market;

  const MarketCard({super.key, required this.market});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(22, 5, 22, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: MarketImage(
              market: market,
              width: double.infinity,
              height: 130,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: gold.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.storefront,
                  color: context.appAccent,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      market.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      market.city,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            market.description,
            style: const TextStyle(color: muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: context.appAccent,
                size: 17,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  market.address,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.access_time, color: context.appAccent, size: 17),
              const SizedBox(width: 5),
              Text(
                market.hours,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          DistanceChip(market: market),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => openMarketDetail(context, market),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Lihat produk & harga'),
            ),
          ),
        ],
      ),
    );
  }
}
