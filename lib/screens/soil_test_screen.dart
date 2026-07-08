import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../models/soil_test.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/skeleton.dart';

class SoilTestScreen extends StatelessWidget {
  const SoilTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Soil testing and fertilizer advice')),
      body: AsyncBuilder<List<SoilTestResult>>(
        load: () => ServiceLocator.soil.getTestResults(),
        skeleton: const SkeletonCard(),
        builder: (context, results) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
            children: [
              ...results.map(
                (r) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.lg),
                  child: _SoilResultCard(result: r),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _showRequestSheet(context),
                icon: const Icon(Icons.science_outlined, size: 16),
                label: const Text('Request a new soil test'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRequestSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.parchment,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Request a soil test', style: AppType.display(size: 17)),
              const SizedBox(height: AppSpace.sm),
              Text(
                'A field agent will visit your plot with a portable soil meter and share results within 48 hours.',
                style: AppType.body(size: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpace.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Soil test requested. A field agent will be in touch.')),
                    );
                  },
                  child: const Text('Confirm request'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SoilResultCard extends StatelessWidget {
  final SoilTestResult result;
  const _SoilResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(result.plotName, style: AppType.display(size: 16))),
                Text('pH ${result.ph} · ${result.phLabel}', style: AppType.data(size: 12, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            ...result.nutrients.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm),
                  child: _NutrientBar(nutrient: n),
                )),
            const SizedBox(height: AppSpace.sm),
            Text('Recommendations', style: AppType.label()),
            const SizedBox(height: AppSpace.sm),
            ...result.recommendations.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Icon(Icons.circle, size: 5, color: AppColors.forest),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(r, style: AppType.body(size: 13))),
                    ],
                  ),
                )),
            const SizedBox(height: AppSpace.sm),
            Text('Recommended fertilizers', style: AppType.label()),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: result.recommendedFertilizers.map((f) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.parchmentDeep, borderRadius: BorderRadius.circular(8)),
                  child: Text(f, style: AppType.body(size: 11, color: AppColors.textSecondary)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutrientBar extends StatelessWidget {
  final SoilNutrient nutrient;
  const _NutrientBar({required this.nutrient});

  Color get _color {
    switch (nutrient.level) {
      case NutrientLevel.low:
        return AppColors.terracotta;
      case NutrientLevel.adequate:
        return AppColors.forest;
      case NutrientLevel.high:
        return AppColors.clayDeep;
    }
  }

  double get _fraction {
    switch (nutrient.level) {
      case NutrientLevel.low:
        return 0.3;
      case NutrientLevel.adequate:
        return 0.65;
      case NutrientLevel.high:
        return 0.95;
    }
  }

  String get _label {
    switch (nutrient.level) {
      case NutrientLevel.low:
        return 'Low';
      case NutrientLevel.adequate:
        return 'Adequate';
      case NutrientLevel.high:
        return 'High';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(nutrient.name, style: AppType.body(size: 12, weight: FontWeight.w500)),
            Text('${nutrient.value} · $_label', style: AppType.data(size: 11, color: _color, weight: FontWeight.w400)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: _fraction, minHeight: 5, backgroundColor: AppColors.parchmentDeep, color: _color),
        ),
      ],
    );
  }
}
