import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../models/insurance_logistics.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/skeleton.dart';
import '../widgets/formatters.dart';

class InsuranceLogisticsScreen extends StatelessWidget {
  const InsuranceLogisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Insurance and logistics'),
          bottom: const TabBar(tabs: [Tab(text: 'Insurance'), Tab(text: 'Logistics')]),
        ),
        body: TabBarView(
          children: [
            AsyncBuilder<List<InsurancePlan>>(
              load: () => ServiceLocator.insuranceLogistics.listInsurancePlans(),
              skeleton: const SkeletonList(count: 3),
              builder: (context, plans) => ListView(
                padding: const EdgeInsets.all(AppSpace.lg),
                children: plans.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: _InsuranceCard(plan: p),
                    )).toList(),
              ),
            ),
            AsyncBuilder<List<LogisticsProvider>>(
              load: () => ServiceLocator.insuranceLogistics.listLogisticsProviders(),
              skeleton: const SkeletonList(count: 3),
              builder: (context, providers) => ListView(
                padding: const EdgeInsets.all(AppSpace.lg),
                children: providers.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: _LogisticsCard(provider: p),
                    )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsuranceCard extends StatelessWidget {
  final InsurancePlan plan;
  const _InsuranceCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shield_outlined, size: 18, color: AppColors.forest),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.name, style: AppType.display(size: 15)),
                      Text('${plan.provider} · ${plan.coverageType}', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(plan.description, style: AppType.body(size: 12)),
            const SizedBox(height: AppSpace.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Premium', style: AppType.label(size: 10)),
                    Text('${formatKsh(plan.premiumKshPerSeason)}/season', style: AppType.data(size: 13)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Coverage', style: AppType.label(size: 10)),
                    Text(formatKsh(plan.coverageKsh), style: AppType.data(size: 13)),
                  ],
                ),
                ElevatedButton(onPressed: () {}, child: const Text('Get cover')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LogisticsCard extends StatelessWidget {
  final LogisticsProvider provider;
  const _LogisticsCard({required this.provider});

  IconData get _icon {
    switch (provider.vehicleType) {
      case 'Lorry':
        return Icons.local_shipping_outlined;
      case 'Motorbike':
        return Icons.moped_outlined;
      default:
        return Icons.directions_car_filled_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md + 2),
        child: Row(
          children: [
            Icon(_icon, size: 22, color: AppColors.forest),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(provider.name, style: AppType.body(size: 13, weight: FontWeight.w500)),
                  Text('${provider.vehicleType} · up to ${provider.capacityTons} tons', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                  Text('${formatKsh(provider.pricePerKmKsh)}/km', style: AppType.data(size: 12, color: AppColors.textSecondary, weight: FontWeight.w400)),
                ],
              ),
            ),
            provider.isAvailableNow
                ? ElevatedButton(onPressed: () {}, child: const Text('Book'))
                : Text('Unavailable', style: AppType.body(size: 11, color: AppColors.textHint)),
          ],
        ),
      ),
    );
  }
}
