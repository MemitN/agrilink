import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_type.dart';

/// The verification seal: a stamped, slightly rotated circle that signals
/// trust the way a cooperative passbook or chief's stamp would, rather
/// than a generic checkmark badge.
///
/// Pass [rotationDegrees] per-listing so a list of seals doesn't look
/// mechanically identical — real stamps land at slightly different angles.
class VerificationSeal extends StatelessWidget {
  final int checksPassed;
  final int checksTotal;
  final double rotationDegrees;
  final double size;

  const VerificationSeal({
    super.key,
    required this.checksPassed,
    required this.checksTotal,
    this.rotationDegrees = -8,
    this.size = 38,
  });

  bool get isFullyVerified => checksPassed == checksTotal;

  @override
  Widget build(BuildContext context) {
    final color = isFullyVerified ? AppColors.forest : AppColors.clayDeep;

    return Transform.rotate(
      angle: rotationDegrees * 3.14159 / 180,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: color,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Icon(
            isFullyVerified ? Icons.check : Icons.access_time,
            color: color,
            size: size * 0.42,
          ),
        ),
      ),
    );
  }
}

/// The small text line under a seal: "4 of 4 checks passed".
class VerificationLabel extends StatelessWidget {
  final int checksPassed;
  final int checksTotal;

  const VerificationLabel({
    super.key,
    required this.checksPassed,
    required this.checksTotal,
  });

  @override
  Widget build(BuildContext context) {
    final isFull = checksPassed == checksTotal;
    final color = isFull ? AppColors.forest : AppColors.clayDeep;
    return Text(
      '$checksPassed of $checksTotal checks passed',
      style: AppType.label(size: 10, color: color, letterSpacing: 0.3),
    );
  }
}

/// Compact "Verified" pill used on marketplace produce cards.
class VerifiedPill extends StatelessWidget {
  const VerifiedPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.verifiedBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_outlined, size: 12, color: AppColors.verifiedText),
          const SizedBox(width: 4),
          Text(
            'Verified',
            style: AppType.label(size: 10, color: AppColors.verifiedText, letterSpacing: 0.2),
          ),
        ],
      ),
    );
  }
}
