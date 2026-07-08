import 'package:flutter/material.dart';
import '../core/app_route.dart';
import '../core/service_locator.dart';
import '../models/landowner.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/skeleton.dart';
import '../widgets/formatters.dart';
import 'profile_screen.dart';
import 'create_listing_screen.dart';

class LandownerDashboardScreen extends StatefulWidget {
  const LandownerDashboardScreen({super.key});

  @override
  State<LandownerDashboardScreen> createState() => _LandownerDashboardScreenState();
}

class _LandownerDashboardScreenState extends State<LandownerDashboardScreen> {
  final Set<String> _resolved = {};

  Future<void> _respond(String inquirerName, bool accept) async {
    final result = await ServiceLocator.landowner.respondToInquiry(inquirerName, accept);
    result.when(
      ok: (_) {
        setState(() => _resolved.add(inquirerName));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(accept ? 'Inquiry accepted' : 'Inquiry declined')),
          );
        }
      },
      error: (m) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome back, Sarah'),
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
              child: Text('Landowner dashboard', style: AppType.body(size: 11, color: AppColors.textOnDarkMuted)),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
        children: [
          Text('My listings', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          AsyncBuilder<List<OwnedListing>>(
            load: () => ServiceLocator.landowner.getMyListings(),
            skeleton: const SkeletonList(count: 2),
            builder: (context, listings) => Column(
              children: listings.map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: _OwnedListingCard(listing: l),
                  )).toList(),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(AppRoute.to(const CreateListingScreen())),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add new listing'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
          ),
          const SizedBox(height: AppSpace.lg),
          Text('Recent inquiries', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          AsyncBuilder<List<LandInquiry>>(
            load: () => ServiceLocator.landowner.getInquiries(),
            skeleton: const SkeletonList(count: 2),
            builder: (context, inquiries) => Column(
              children: inquiries.map((inq) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm),
                    child: _InquiryCard(
                      inquiry: inq,
                      isResolved: _resolved.contains(inq.inquirerName),
                      onAccept: () => _respond(inq.inquirerName, true),
                      onDecline: () => _respond(inq.inquirerName, false),
                    ),
                  )).toList(),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text('Insights', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Row(
                children: [
                  Icon(Icons.bar_chart, size: 22, color: AppColors.forest),
                  const SizedBox(width: AppSpace.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total earnings this year', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                      Text(formatKsh(180000), style: AppType.display(size: 18)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OwnedListingCard extends StatelessWidget {
  final OwnedListing listing;
  const _OwnedListingCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text('${listing.title}, ${listing.county}', style: AppType.display(size: 15))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.verifiedBg, borderRadius: BorderRadius.circular(6)),
                  child: Text(listing.statusLabel, style: AppType.label(size: 10, color: AppColors.verifiedText)),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                Icon(Icons.mail_outline, size: 13, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${listing.inquiries} inquiries', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                const SizedBox(width: 14),
                Icon(Icons.visibility_outlined, size: 13, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text('${listing.views} views', style: AppType.body(size: 11, color: AppColors.textSecondary)),
                const Spacer(),
                Text(formatKsh(listing.priceKsh), style: AppType.data(size: 12)),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Edit'))),
                const SizedBox(width: 6),
                Expanded(child: OutlinedButton(onPressed: () {}, child: const Text('Pause'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  final LandInquiry inquiry;
  final bool isResolved;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _InquiryCard({
    required this.inquiry,
    required this.isResolved,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(inquiry.inquirerName, style: AppType.body(size: 13, weight: FontWeight.w500)),
            Text(inquiry.listingTitle, style: AppType.body(size: 11, color: AppColors.textSecondary)),
            const SizedBox(height: AppSpace.sm),
            if (isResolved)
              Text('Responded', style: AppType.body(size: 12, color: AppColors.forest))
            else
              Row(
                children: [
                  Expanded(child: ElevatedButton(onPressed: onAccept, child: const Text('Accept'))),
                  const SizedBox(width: 6),
                  Expanded(child: OutlinedButton(onPressed: onDecline, child: const Text('Decline'))),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: () {},
                    style: IconButton.styleFrom(side: BorderSide(color: AppColors.cardBorder, width: 0.75)),
                    icon: Icon(Icons.chat_bubble_outline, size: 15, color: AppColors.forest),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
