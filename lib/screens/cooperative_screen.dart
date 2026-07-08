import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../models/cooperative.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/skeleton.dart';
import '../widgets/formatters.dart';

class CooperativeScreen extends StatefulWidget {
  const CooperativeScreen({super.key});

  @override
  State<CooperativeScreen> createState() => _CooperativeScreenState();
}

class _CooperativeScreenState extends State<CooperativeScreen> {
  final Set<String> _joined = {};

  Future<void> _join(String name) async {
    final result = await ServiceLocator.cooperative.joinCooperative(name);
    result.when(
      ok: (_) {
        setState(() => _joined.add(name));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Joined $name')),
          );
        }
      },
      error: (m) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cooperatives and group buying')),
      body: AsyncBuilder<List<Cooperative>>(
        load: () => ServiceLocator.cooperative.listCooperatives(),
        skeleton: const SkeletonList(count: 3),
        builder: (context, cooperatives) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
            children: [
              Text(
                'Pool orders and savings with nearby farmers for better prices and bargaining power.',
                style: AppType.body(size: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpace.lg),
              ...cooperatives.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.md),
                  child: _CooperativeCard(
                    cooperative: c,
                    hasJoined: _joined.contains(c.name),
                    onJoin: () => _join(c.name),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CooperativeCard extends StatelessWidget {
  final Cooperative cooperative;
  final bool hasJoined;
  final VoidCallback onJoin;

  const _CooperativeCard({required this.cooperative, required this.hasJoined, required this.onJoin});

  IconData get _kindIcon {
    switch (cooperative.kind) {
      case CooperativeKind.inputBuying:
        return Icons.shopping_cart_outlined;
      case CooperativeKind.savings:
        return Icons.savings_outlined;
      case CooperativeKind.produceBulking:
        return Icons.inventory_2_outlined;
    }
  }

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
                Icon(_kindIcon, size: 18, color: AppColors.forest),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cooperative.name, style: AppType.display(size: 15)),
                      Text('${cooperative.kindLabel} · ${cooperative.county}', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(cooperative.description, style: AppType.body(size: 12)),
            const SizedBox(height: AppSpace.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: cooperative.progress,
                minHeight: 6,
                backgroundColor: AppColors.parchmentDeep,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatKsh(cooperative.raisedKsh)} of ${formatKsh(cooperative.targetKsh)}',
                  style: AppType.data(size: 11, color: AppColors.textSecondary, weight: FontWeight.w400),
                ),
                Text('${cooperative.memberCount} members', style: AppType.body(size: 11, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            SizedBox(
              width: double.infinity,
              child: hasJoined
                  ? OutlinedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.check, size: 14),
                      label: const Text('Joined'),
                    )
                  : ElevatedButton(onPressed: onJoin, child: const Text('Join')),
            ),
          ],
        ),
      ),
    );
  }
}
