import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../models/weather.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/skeleton.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather and climate risk')),
      body: AsyncBuilder<WeatherSnapshot>(
        load: () => ServiceLocator.weather.getSnapshot('Kisii county'),
        skeleton: const Padding(
          padding: EdgeInsets.all(AppSpace.lg),
          child: Column(
            children: [
              SkeletonCard(),
              SizedBox(height: AppSpace.lg),
              SkeletonCard(),
            ],
          ),
        ),
        builder: (context, snapshot) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
            children: [
              _CurrentConditions(snapshot: snapshot),
              const SizedBox(height: AppSpace.lg),
              const SectionHeader(title: '5-day forecast'),
              _ForecastRow(forecast: snapshot.forecast),
              const SizedBox(height: AppSpace.lg),
              const SectionHeader(title: 'Alerts for your area'),
              ...snapshot.alerts.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm),
                  child: _AlertCard(alert: a),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CurrentConditions extends StatelessWidget {
  final WeatherSnapshot snapshot;
  const _CurrentConditions({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Row(
          children: [
            Icon(Icons.cloud_outlined, size: 36, color: AppColors.forest),
            const SizedBox(width: AppSpace.lg),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(snapshot.county, style: AppType.body(size: 11, color: AppColors.textSecondary)),
                Text('${snapshot.currentTempC.round()}°C', style: AppType.display(size: 26)),
                Text(snapshot.currentCondition, style: AppType.body(size: 12, color: AppColors.textSecondary)),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(Icons.water_drop_outlined, size: 16, color: AppColors.textHint),
                Text('${snapshot.humidityPercent}%', style: AppType.data(size: 12, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ForecastRow extends StatelessWidget {
  final List<DailyForecast> forecast;
  const _ForecastRow({required this.forecast});

  IconData _iconFor(String condition) {
    switch (condition) {
      case 'sunny':
        return Icons.wb_sunny_outlined;
      case 'rain':
        return Icons.water_drop_outlined;
      case 'storm':
        return Icons.thunderstorm_outlined;
      default:
        return Icons.cloud_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: forecast.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (context, index) {
          final day = forecast[index];
          return Container(
            width: 84,
            padding: const EdgeInsets.symmetric(vertical: AppSpace.md, horizontal: AppSpace.sm),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border.all(color: AppColors.cardBorder, width: 0.75),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(day.dayLabel, style: AppType.body(size: 11, weight: FontWeight.w500)),
                const SizedBox(height: 6),
                Icon(_iconFor(day.condition), size: 18, color: AppColors.forest),
                const SizedBox(height: 6),
                Text('${day.highC.round()}°/${day.lowC.round()}°', style: AppType.data(size: 11)),
                Text('${day.rainChancePercent}%', style: AppType.body(size: 9, color: AppColors.textHint)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final WeatherAlert alert;
  const _AlertCard({required this.alert});

  @override
  Widget build(BuildContext context) {
    final isWarning = alert.level == WeatherAlertLevel.warning;
    final bg = isWarning ? AppColors.pendingBg : AppColors.verifiedBg;
    final fg = isWarning ? AppColors.pendingText : AppColors.verifiedText;

    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(isWarning ? Icons.warning_amber_rounded : Icons.info_outline, size: 18, color: fg),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: AppType.body(size: 13, weight: FontWeight.w500, color: fg)),
                const SizedBox(height: 2),
                Text(alert.message, style: AppType.body(size: 12, color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
