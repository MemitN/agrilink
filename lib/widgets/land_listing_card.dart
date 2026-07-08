import 'package:flutter/material.dart';
import '../models/land_listing.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import 'formatters.dart';
import 'icon_map.dart';
import 'verification_seal.dart';

/// A single land listing card, styled as a ledger entry: a seal stamped
/// top-right, the price set in mono, and a request-visit action.
class LandListingCard extends StatelessWidget {
  final LandListing listing;
  final double sealRotation;
  final VoidCallback? onRequestVisit;
  final VoidCallback? onTap;

  const LandListingCard({
    super.key,
    required this.listing,
    this.sealRotation = -8,
    this.onRequestVisit,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
        padding: const EdgeInsets.all(AppSpace.md + 2),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              child: VerificationSeal(
                checksPassed: listing.checksPassed,
                checksTotal: listing.checksTotal,
                rotationDegrees: sealRotation,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VerificationLabel(
                    checksPassed: listing.checksPassed,
                    checksTotal: listing.checksTotal,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(iconFor(listing.icon), size: 16, color: AppColors.forest),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${listing.title}, ${listing.county}',
                          style: AppType.display(size: 15),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.place_outlined, size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${formatCoord(listing.latitude)}, ${formatCoord(listing.longitude)}',
                        style: AppType.data(size: 11, color: AppColors.textSecondary, weight: FontWeight.w400),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          listing.availability,
                          style: AppType.body(size: 11, color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: formatKsh(listing.priceKsh),
                              style: AppType.data(size: 14),
                            ),
                            TextSpan(
                              text: '/${listing.priceUnit}',
                              style: AppType.data(size: 10, color: AppColors.textHint, weight: FontWeight.w400),
                            ),
                          ],
                        ),
                      ),
                      listing.isFullyVerified
                          ? ElevatedButton(
                              onPressed: onRequestVisit,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: Size.zero,
                                textStyle: AppType.body(size: 11, weight: FontWeight.w500, color: AppColors.textOnDark),
                              ),
                              child: const Text('Request visit'),
                            )
                          : OutlinedButton(
                              onPressed: onRequestVisit,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                minimumSize: Size.zero,
                              ),
                              child: Text('Request visit', style: AppType.body(size: 11, weight: FontWeight.w500, color: AppColors.forest)),
                            ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
