import 'package:flutter/material.dart';
import '../core/app_route.dart';
import '../models/farm_dashboard.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/formatters.dart';
import '../widgets/icon_map.dart';
import 'weather_screen.dart';
import 'diagnosis_screen.dart';
import 'cooperative_screen.dart';
import 'soil_test_screen.dart';
import 'advisory_screen.dart';
import 'storage_screen.dart';
import 'insurance_logistics_screen.dart';
import 'community_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome back, James'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(AppRoute.to(const ProfileScreen())),
            icon: const Icon(Icons.person_outline),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Farmer dashboard',
                style: AppType.body(size: 11, color: AppColors.textOnDarkMuted),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
        children: [
          Text('Tools for your farm', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          const _QuickActionsGrid(),
          const SizedBox(height: AppSpace.lg),
          Text('My farms', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: FarmPlot.sample.map((plot) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: AppSpace.sm),
                  child: _FarmPlotCard(plot: plot),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpace.lg),
          Text('Active loans', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          const _LoansCard(loans: FarmLoan.sample),
          const SizedBox(height: AppSpace.lg),
          Text('Available land near you', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          const _NearbyLandRow(title: '15 acres, Machakos', priceKsh: 80000),
          const SizedBox(height: AppSpace.sm),
          const _NearbyLandRow(title: '8 acres, Embu', priceKsh: 45000),
          const SizedBox(height: AppSpace.lg),
          Text('Notifications', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          ...FarmNotification.sample.map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: _NotificationBanner(notification: n),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid();

  static const _actions = [
    (Icons.camera_alt_outlined, 'Diagnose', DiagnosisScreen()),
    (Icons.cloud_outlined, 'Weather', WeatherScreen()),
    (Icons.groups_outlined, 'Cooperatives', CooperativeScreen()),
    (Icons.science_outlined, 'Soil test', SoilTestScreen()),
    (Icons.support_agent_outlined, 'Ask expert', AdvisoryScreen()),
    (Icons.warehouse_outlined, 'Storage', StorageScreen()),
    (Icons.shield_outlined, 'Insure', InsuranceLogisticsScreen()),
    (Icons.forum_outlined, 'Community', CommunityScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _actions.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (context, index) {
          final (icon, label, screen) = _actions[index];
          return Material(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => Navigator.of(context).push(AppRoute.to(screen)),
              child: Container(
                width: 76,
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.cardBorder, width: 0.75),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 20, color: AppColors.forest),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppType.body(size: 10, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FarmPlotCard extends StatelessWidget {
  final FarmPlot plot;
  const _FarmPlotCard({required this.plot});

  @override
  Widget build(BuildContext context) {
    final isReady = plot.status == FarmStatus.readyToHarvest;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              iconFor(plot.icon),
              size: 18,
              color: isReady ? AppColors.terracotta : AppColors.forest,
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              '${plot.crop}, ${formatQuantity(plot.acres)} acres',
              style: AppType.body(size: 12, weight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Text(
              plot.statusLabel,
              style: AppType.body(
                size: 10,
                color: isReady ? AppColors.terracotta : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoansCard extends StatelessWidget {
  final List<FarmLoan> loans;
  const _LoansCard({required this.loans});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          children: [
            for (int i = 0; i < loans.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                decoration: BoxDecoration(
                  border: i < loans.length - 1
                      ? Border(bottom: BorderSide(color: AppColors.cardBorder, width: 0.75))
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(loans[i].label, style: AppType.body(size: 13)),
                    Text(formatKsh(loans[i].principalKsh), style: AppType.data(size: 13)),
                  ],
                ),
              ),
            const SizedBox(height: AppSpace.sm),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.phone_iphone, size: 16),
                label: const Text('Repay via M-PESA'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyLandRow extends StatelessWidget {
  final String title;
  final int priceKsh;

  const _NearbyLandRow({required this.title, required this.priceKsh});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm + 2),
        child: Row(
          children: [
            Icon(Icons.grass, size: 16, color: AppColors.forest),
            const SizedBox(width: AppSpace.sm),
            Expanded(child: Text(title, style: AppType.body(size: 13))),
            RichText(
              text: TextSpan(children: [
                TextSpan(text: formatKsh(priceKsh), style: AppType.data(size: 13)),
                TextSpan(text: '/year', style: AppType.data(size: 10, color: AppColors.textHint, weight: FontWeight.w400)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationBanner extends StatelessWidget {
  final FarmNotification notification;
  const _NotificationBanner({required this.notification});

  @override
  Widget build(BuildContext context) {
    final isApproval = notification.kind == NotificationKind.approval;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm + 2),
      decoration: BoxDecoration(
        color: isApproval ? AppColors.pendingBg : AppColors.verifiedBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            isApproval ? Icons.check_circle_outline : Icons.trending_up,
            size: 15,
            color: isApproval ? AppColors.pendingText : AppColors.verifiedText,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              notification.message,
              style: AppType.body(
                size: 12,
                color: isApproval ? AppColors.pendingText : AppColors.verifiedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
