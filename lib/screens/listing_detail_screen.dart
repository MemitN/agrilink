import 'package:flutter/material.dart';
import '../core/haptics.dart';
import '../models/land_listing.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/formatters.dart';
import '../widgets/icon_map.dart';
import '../widgets/verification_seal.dart';

class ListingDetailScreen extends StatelessWidget {
  final LandListing listing;
  const ListingDetailScreen({super.key, required this.listing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.forestDark,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.forestDark,
                child: Center(
                  child: Icon(iconFor(listing.icon), size: 64, color: AppColors.clay.withValues(alpha: 0.5)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('${listing.title}, ${listing.county}', style: AppType.display(size: 20))),
                      VerificationSeal(checksPassed: listing.checksPassed, checksTotal: listing.checksTotal, size: 44),
                    ],
                  ),
                  const SizedBox(height: 4),
                  VerificationLabel(checksPassed: listing.checksPassed, checksTotal: listing.checksTotal),
                  const SizedBox(height: AppSpace.lg),
                  Row(
                    children: [
                      Icon(Icons.place_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${formatCoord(listing.latitude)}, ${formatCoord(listing.longitude)}',
                        style: AppType.data(size: 12, color: AppColors.textSecondary, weight: FontWeight.w400),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(listing.availability, style: AppType.body(size: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  RichText(
                    text: TextSpan(children: [
                      TextSpan(text: formatKsh(listing.priceKsh), style: AppType.data(size: 24)),
                      TextSpan(text: '/${listing.priceUnit}', style: AppType.data(size: 13, color: AppColors.textHint, weight: FontWeight.w400)),
                    ]),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Text('Verification breakdown', style: AppType.label()),
                  const SizedBox(height: AppSpace.sm),
                  Card(
                    child: Column(
                      children: listing.checks.asMap().entries.map((entry) {
                        final isLast = entry.key == listing.checks.length - 1;
                        final check = entry.value;
                        return Container(
                          padding: const EdgeInsets.all(AppSpace.md),
                          decoration: BoxDecoration(
                            border: isLast ? null : Border(bottom: BorderSide(color: AppColors.cardBorder, width: 0.75)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                check.passed ? Icons.check_circle : Icons.radio_button_unchecked,
                                size: 18,
                                color: check.passed ? AppColors.verifiedText : AppColors.textHint,
                              ),
                              const SizedBox(width: AppSpace.sm),
                              Expanded(child: Text(check.label, style: AppType.body(size: 13))),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Text('About this listing', style: AppType.label()),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    'This ${listing.title.toLowerCase()} in ${listing.county} has passed ${listing.checksPassed} of '
                    '${listing.checksTotal} Agrilink verification checks. Reach out to the owner to arrange a site '
                    'visit before committing, especially if any checks above are still pending.',
                    style: AppType.body(size: 13),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  Text('Listed by', style: AppType.label()),
                  const SizedBox(height: AppSpace.sm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.md),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: AppColors.parchmentDeep, shape: BoxShape.circle),
                            child: Icon(Icons.person_outline, color: AppColors.forest, size: 20),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Sarah Njeri', style: AppType.body(size: 13, weight: FontWeight.w500)),
                                Text('Landowner · ${listing.county}', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.forest),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: ElevatedButton(
            onPressed: () {
              AppHaptics.confirm();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Visit requested for ${listing.title}')),
              );
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: const Text('Request a visit'),
          ),
        ),
      ),
    );
  }
}
