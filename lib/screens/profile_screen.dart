import 'package:flutter/material.dart';
import '../core/app_route.dart';
import 'package:provider/provider.dart';
import '../core/session_state.dart';
import '../core/theme_controller.dart';
import '../core/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import 'auth_screen.dart';
import 'notifications_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    final user = session.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile and settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          if (user != null)
            _AccountCard(name: user.name, phone: user.phone, role: user.role)
          else
            _SignedOutCard(
              onTap: () => Navigator.of(context).push(
                AppRoute.to(const AuthScreen()),
              ),
            ),
          const SizedBox(height: AppSpace.lg),
          Text('Preferences', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          Card(
            child: Column(
              children: [
                _SettingsRow(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: () => Navigator.of(context).push(
                    AppRoute.to(const NotificationsScreen()),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                const _ThemeRow(),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text('Account', style: AppType.label()),
          const SizedBox(height: AppSpace.sm),
          Card(
            child: Column(
              children: [
                const _SettingsRow(icon: Icons.lock_outline, label: 'Change password'),
                const Divider(height: 1, indent: 16, endIndent: 16),
                const _SettingsRow(icon: Icons.help_outline, label: 'Help and support'),
                if (user != null) ...[
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _SettingsRow(
                    icon: Icons.logout,
                    label: 'Log out',
                    isDestructive: true,
                    onTap: () {
                      AppHaptics.warn();
                      session.logOut();
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final String name;
  final String phone;
  final AppUserRole role;

  const _AccountCard({required this.name, required this.phone, required this.role});

  String get _roleLabel {
    switch (role) {
      case AppUserRole.landLeaser:
        return 'Land leaser';
      case AppUserRole.farmer:
        return 'Farmer';
      case AppUserRole.buyer:
        return 'Buyer';
      case AppUserRole.seller:
        return 'Seller';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: AppColors.parchmentDeep, shape: BoxShape.circle),
              child: Icon(Icons.person, color: AppColors.forest, size: 26),
            ),
            const SizedBox(width: AppSpace.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppType.display(size: 17)),
                Text(phone, style: AppType.body(size: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.verifiedBg, borderRadius: BorderRadius.circular(6)),
                  child: Text(_roleLabel, style: AppType.label(size: 10, color: AppColors.verifiedText)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedOutCard extends StatelessWidget {
  final VoidCallback onTap;
  const _SignedOutCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          children: [
            Icon(Icons.person_outline, size: 32, color: AppColors.textHint),
            const SizedBox(height: AppSpace.sm),
            Text("You're not signed in", style: AppType.display(size: 15)),
            const SizedBox(height: 4),
            Text(
              'Sign in to save listings, message sellers, and track your loans.',
              textAlign: TextAlign.center,
              style: AppType.body(size: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpace.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: onTap, child: const Text('Log in or sign up')),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;

  const _SettingsRow({required this.icon, required this.label, this.onTap, this.isDestructive = false});

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.terracotta : AppColors.textPrimary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isDestructive ? AppColors.terracotta : AppColors.forest),
            const SizedBox(width: AppSpace.md),
            Expanded(child: Text(label, style: AppType.body(size: 13, color: color))),
            if (onTap != null) Icon(Icons.chevron_right, size: 18, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

class _ThemeRow extends StatefulWidget {
  const _ThemeRow();

  @override
  State<_ThemeRow> createState() => _ThemeRowState();
}

class _ThemeRowState extends State<_ThemeRow> {
  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ThemeController>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
      child: Row(
        children: [
          Icon(Icons.dark_mode_outlined, size: 18, color: AppColors.forest),
          const SizedBox(width: AppSpace.md),
          Expanded(child: Text('Dark mode', style: AppType.body(size: 13))),
          DropdownButton<ThemeMode>(
            value: controller.mode,
            underline: const SizedBox.shrink(),
            style: AppType.body(size: 12),
            items: const [
              DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
            ],
            onChanged: (mode) {
              if (mode == null) return;
              AppHaptics.select();
              controller.setMode(mode, context);
            },
          ),
        ],
      ),
    );
  }
}
