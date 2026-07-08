import 'package:flutter/material.dart';
import '../core/result.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';

/// Wraps a `Future<Result<T>>` and renders loading / error / data states
/// consistently across every screen that calls a service. Avoids every
/// screen re-implementing its own FutureBuilder + error UI.
///
/// Pass [skeleton] for a shaped placeholder (e.g. `SkeletonList()`)
/// instead of the default spinner — screens whose loaded content is a
/// list of cards should always do this, since a skeleton communicates
/// "here's the shape of what's coming" rather than just "wait".
/// Transition between states crossfades rather than cutting instantly.
class AsyncBuilder<T> extends StatefulWidget {
  final Future<Result<T>> Function() load;
  final Widget Function(BuildContext context, T data) builder;
  final Widget? skeleton;

  const AsyncBuilder({super.key, required this.load, required this.builder, this.skeleton});

  @override
  State<AsyncBuilder<T>> createState() => _AsyncBuilderState<T>();
}

class _AsyncBuilderState<T> extends State<AsyncBuilder<T>> {
  late Future<Result<T>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _retry() {
    setState(() {
      _future = widget.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Result<T>>(
      future: _future,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState != ConnectionState.done;

        Widget child;
        if (isLoading) {
          child = widget.skeleton ??
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.xxl),
                child: Center(child: CircularProgressIndicator(color: AppColors.forest)),
              );
        } else {
          final result = snapshot.data;
          if (result == null) {
            child = _ErrorState(message: 'Something went wrong.', onRetry: _retry);
          } else {
            child = result.when(
              ok: (data) => widget.builder(context, data),
              error: (message) => _ErrorState(message: message, onRetry: _retry),
            );
          }
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: KeyedSubtree(key: ValueKey(isLoading), child: child),
        );
      },
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xxl),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: AppColors.terracotta, size: 28),
          const SizedBox(height: AppSpace.sm),
          Text(message, style: AppType.body(size: 13, color: AppColors.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: AppSpace.md),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

/// Simple section header used throughout the new feature screens.
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionHeader({super.key, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppType.label()),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
