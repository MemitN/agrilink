import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// A shimmering placeholder box, used in place of a spinner while content
/// loads. Built on a single repeating [AnimationController] driving a
/// gradient sweep — no external shimmer package, to keep the dependency
/// footprint small.
class Skeleton extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const Skeleton({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.borderRadius,
  });

  /// Convenience for circular avatars/icons.
  const Skeleton.circle({super.key, required double size})
      : width = size,
        height = size,
        borderRadius = null;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCircle = widget.borderRadius == null && widget.width == widget.height;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isCircle ? null : (widget.borderRadius ?? BorderRadius.circular(6)),
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, 0),
              end: Alignment(1 + 2 * t, 0),
              colors: [
                AppColors.parchmentDeep,
                AppColors.cardBorder,
                AppColors.parchmentDeep,
              ],
              stops: const [0.35, 0.5, 0.65],
            ),
          ),
        );
      },
    );
  }
}

/// A skeleton shaped like [LandListingCard] / produce cards: image-less
/// content card with a title line, a couple of detail lines, and a price
/// row. Used by screens that list cards while their AsyncBuilder loads.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Skeleton(width: 90, height: 10),
            const SizedBox(height: 10),
            const Skeleton(width: 180, height: 16),
            const SizedBox(height: 8),
            const Skeleton(width: 140, height: 11),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Skeleton(width: 70, height: 16),
                Skeleton(width: 90, height: 32, borderRadius: BorderRadius.circular(10)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A vertical list of [SkeletonCard]s, for screens whose loaded content
/// is a scrolling list of cards.
class SkeletonList extends StatelessWidget {
  final int count;
  const SkeletonList({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        count,
        (i) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: SkeletonCard(),
        ),
      ),
    );
  }
}
