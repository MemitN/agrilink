import 'package:flutter/material.dart';

/// A page route with a subtle slide-up + fade transition instead of the
/// platform default. Used in place of `MaterialPageRoute` throughout the
/// app for a more deliberate, "premium" feel on every navigation.
///
/// Usage: `Navigator.of(context).push(AppRoute.to(const SomeScreen()))`
class AppRoute<T> extends PageRouteBuilder<T> {
  AppRoute.to(Widget page)
      : super(
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 260),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}
