import 'package:flutter/material.dart';
import '../core/app_route.dart';
import 'package:provider/provider.dart';
import '../core/language_state.dart';
import '../core/session_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/role_selector_grid.dart';
import 'listings_screen.dart';
import 'dashboard_screen.dart';
import 'marketplace_screen.dart';
import 'auth_screen.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  void _handleRoleSelect(BuildContext context, UserRole role) {
    switch (role) {
      case UserRole.landLeaser:
      case UserRole.seller:
        Navigator.of(context).push(
          AppRoute.to(const ListingsScreen()),
        );
        break;
      case UserRole.farmer:
        Navigator.of(context).push(
          AppRoute.to(const DashboardScreen()),
        );
        break;
      case UserRole.buyer:
        Navigator.of(context).push(
          AppRoute.to(const MarketplaceScreen()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Header(),
              Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RoleSelectorGrid(onSelect: (role) => _handleRoleSelect(context, role)),
                    const SizedBox(height: AppSpace.lg),
                    const _SearchField(),
                    const SizedBox(height: AppSpace.lg),
                    const _TrustIndicators(),
                    const SizedBox(height: AppSpace.lg),
                    const _HowItWorks(),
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

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageState>();

    return Container(
      color: AppColors.forestDark,
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.clay, width: 1.5),
                    ),
                    child: Icon(Icons.eco_outlined, size: 14, color: AppColors.clay),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Text('Agrilink', style: AppType.display(size: 19, color: AppColors.textOnDark)),
                ],
              ),
              Row(
                children: [
                  _LanguageTab(
                    label: 'EN',
                    selected: lang.language == AppLanguage.english,
                    onTap: () => lang.setLanguage(AppLanguage.english),
                  ),
                  const SizedBox(width: 10),
                  _LanguageTab(
                    label: 'SW',
                    selected: lang.language == AppLanguage.kiswahili,
                    onTap: () => lang.setLanguage(AppLanguage.kiswahili),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            lang.t('app_tagline'),
            style: AppType.body(size: 12, color: AppColors.textOnDarkMuted),
          ),
          const SizedBox(height: AppSpace.md),
          Consumer<SessionState>(
            builder: (context, session, _) {
              if (session.isLoggedIn) {
                return Row(
                  children: [
                    Icon(Icons.person, size: 16, color: AppColors.clay),
                    const SizedBox(width: 6),
                    Text(
                      session.user!.name,
                      style: AppType.body(size: 13, weight: FontWeight.w500, color: AppColors.textOnDark),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).push(AppRoute.to(const AuthScreen())),
                    child: Text(lang.t('log_in'), style: AppType.body(size: 13, weight: FontWeight.w500, color: AppColors.textOnDark)),
                  ),
                  Text('|', style: AppType.body(size: 13, color: AppColors.textOnDarkMuted)),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(AppRoute.to(const AuthScreen())),
                    child: Text(lang.t('sign_up'), style: AppType.body(size: 13, weight: FontWeight.w500, color: AppColors.clay)),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LanguageTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? AppColors.clay : Colors.transparent,
              width: 1,
            ),
          ),
        ),
        child: Text(
          label,
          style: AppType.body(
            size: 11,
            color: selected ? AppColors.clay : AppColors.textOnDarkMuted,
            weight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageState>();
    return TextField(
      decoration: InputDecoration(
        hintText: lang.t('search_hint'),
        prefixIcon: Icon(Icons.search, size: 18, color: AppColors.textHint),
      ),
      style: AppType.body(size: 13),
    );
  }
}

class _TrustIndicators extends StatelessWidget {
  const _TrustIndicators();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageState>();
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 0.75),
          bottom: BorderSide(color: AppColors.cardBorder, width: 0.75),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
      child: Row(
        children: [
          Expanded(child: _TrustItem(icon: Icons.verified_outlined, label: lang.t('trust_verified'))),
          const _VDivider(),
          Expanded(child: _TrustItem(icon: Icons.shield_outlined, label: lang.t('trust_secure'))),
          const _VDivider(),
          Expanded(child: _TrustItem(icon: Icons.chat_bubble_outline, label: lang.t('trust_direct'))),
        ],
      ),
    );
  }
}

class _VDivider extends StatelessWidget {
  const _VDivider();
  @override
  Widget build(BuildContext context) {
    return Container(width: 0.75, height: 28, color: AppColors.cardBorder);
  }
}

class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 16, color: AppColors.forest),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppType.body(size: 10, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageState>();
    final steps = [
      ('i', lang.t('step_register')),
      ('ii', lang.t('step_verify')),
      ('iii', lang.t('step_connect')),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(lang.t('how_it_works'), style: AppType.label()),
        const SizedBox(height: AppSpace.sm),
        Row(
          children: steps.map((step) {
            return Expanded(
              child: Row(
                children: [
                  Text(step.$1, style: AppType.display(size: 15, color: AppColors.clay)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      step.$2,
                      style: AppType.body(size: 11, color: AppColors.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
