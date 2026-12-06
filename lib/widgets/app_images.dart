import 'package:flutter/material.dart';

import '../data/market_data.dart';
import '../theme/colors.dart';

/// Gambar pasar (aset lokal) dengan ikon toko sebagai cadangan.
class MarketImage extends StatelessWidget {
  final Market market;
  final double? width;
  final double? height;

  const MarketImage({
    super.key,
    required this.market,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: context.appMint,
      alignment: Alignment.center,
      child: Icon(Icons.storefront_rounded, size: 42, color: context.appAccent),
    );

    return Image.asset(
      market.imageAsset,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}

/// Gambar berita. Alamat "http..." dimuat dari internet, selain itu dari aset.
class NewsImage extends StatelessWidget {
  final String source;
  final double? width;
  final double height;

  const NewsImage(this.source, {super.key, this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: gold.withOpacity(0.2),
      alignment: Alignment.center,
      child: Icon(
        Icons.storefront,
        size: height > 150 ? 70 : 35,
        color: context.appAccent,
      ),
    );

    if (source.startsWith('http')) {
      return Image.network(
        source,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => fallback,
      );
    }
    return Image.asset(
      source,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}
