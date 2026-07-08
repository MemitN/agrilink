import 'package:flutter/material.dart';
import '../core/app_route.dart';
import '../core/haptics.dart';
import '../core/service_locator.dart';
import '../models/land_listing.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/land_listing_card.dart';
import '../widgets/skeleton.dart';
import 'listing_detail_screen.dart';

class ListingsScreen extends StatelessWidget {
  const ListingsScreen({super.key});

  // Slight per-card rotation so the stamped seals don't look
  // mechanically identical down the list.
  static const _rotations = [-8.0, 6.0, -4.0];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verified agricultural spaces')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
        children: [
          const _SearchField(),
          const SizedBox(height: AppSpace.lg),
          AsyncBuilder<List<LandListing>>(
            load: () => ServiceLocator.listings.getListings(),
            skeleton: const SkeletonList(count: 3),
            builder: (context, listings) {
              return Column(
                children: [
                  ...listings.asMap().entries.map((entry) {
                    final index = entry.key;
                    final listing = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: LandListingCard(
                        listing: listing,
                        sealRotation: _rotations[index % _rotations.length],
                        onTap: () => Navigator.of(context).push(
                          AppRoute.to(ListingDetailScreen(listing: listing)),
                        ),
                        onRequestVisit: () => _requestVisit(context, listing.title),
                      ),
                    );
                  }),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                    child: Text('Load more', style: AppType.body(size: 13, weight: FontWeight.w500, color: AppColors.forest)),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _requestVisit(BuildContext context, String title) async {
    AppHaptics.confirm();
    final result = await ServiceLocator.listings.requestVisit(title);
    if (!context.mounted) return;
    result.when(
      ok: (_) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Visit requested for $title'))),
      error: (m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m))),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search county, size, type',
        prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textHint),
      ),
      style: AppType.body(size: 13),
    );
  }
}
