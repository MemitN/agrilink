import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../models/storage_and_prices.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/formatters.dart';
import '../widgets/skeleton.dart';

class StorageScreen extends StatelessWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Storage and price tracking')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
        children: [
          const SectionHeader(title: 'Price trends, avoid selling into a crash'),
          AsyncBuilder<List<CropPricePoint>>(
            load: () => ServiceLocator.storage.getPriceTrends(),
            skeleton: const SkeletonList(count: 3),
            builder: (context, prices) => Column(
              children: prices.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: _PriceCard(price: p),
                  )).toList(),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          const SectionHeader(title: 'Storage facilities near you'),
          AsyncBuilder<List<StorageFacility>>(
            load: () => ServiceLocator.storage.findFacilities('Kisii county'),
            skeleton: const SkeletonList(count: 2),
            builder: (context, facilities) => Column(
              children: facilities.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: _StorageCard(facility: f),
                  )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final CropPricePoint price;
  const _PriceCard({required this.price});

  Color get _trendColor {
    switch (price.trend) {
      case PriceTrend.rising:
        return AppColors.verifiedText;
      case PriceTrend.falling:
        return AppColors.terracotta;
      case PriceTrend.stable:
        return AppColors.textSecondary;
    }
  }

  IconData get _trendIcon {
    switch (price.trend) {
      case PriceTrend.rising:
        return Icons.trending_up;
      case PriceTrend.falling:
        return Icons.trending_down;
      case PriceTrend.stable:
        return Icons.trending_flat;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(price.cropName, style: AppType.body(size: 13, weight: FontWeight.w500)),
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(text: formatKsh(price.currentPriceKsh), style: AppType.data(size: 14)),
                      TextSpan(text: '/${price.unit}', style: AppType.data(size: 10, color: AppColors.textHint, weight: FontWeight.w400)),
                    ]),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 70,
              height: 28,
              child: CustomPaint(painter: _SparklinePainter(values: price.last7Days, color: _trendColor)),
            ),
            const SizedBox(width: AppSpace.sm),
            Row(
              children: [
                Icon(_trendIcon, size: 14, color: _trendColor),
                Text('${price.changePercent.abs().toStringAsFixed(1)}%', style: AppType.data(size: 11, color: _trendColor, weight: FontWeight.w400)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  _SparklinePainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final range = (maxV - minV).abs() < 1e-6 ? 1 : (maxV - minV);

    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height - ((values[i] - minV) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StorageCard extends StatelessWidget {
  final StorageFacility facility;
  const _StorageCard({required this.facility});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Row(
          children: [
            Icon(Icons.warehouse_outlined, size: 20, color: AppColors.forest),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(facility.name, style: AppType.body(size: 13, weight: FontWeight.w500)),
                  Text('${facility.type} · ${facility.distanceKm} km away', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                  Text('${formatKsh(facility.pricePerBagPerMonthKsh)}/bag/month', style: AppType.data(size: 11, color: AppColors.textSecondary, weight: FontWeight.w400)),
                ],
              ),
            ),
            facility.hasAvailability
                ? ElevatedButton(onPressed: () {}, child: const Text('Reserve'))
                : Text('Full', style: AppType.body(size: 11, color: AppColors.textHint)),
          ],
        ),
      ),
    );
  }
}
