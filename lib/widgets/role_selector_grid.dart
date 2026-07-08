import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';

enum UserRole { landLeaser, farmer, buyer, seller }

class RoleOption {
  final UserRole role;
  final String label;
  final IconData icon;

  const RoleOption({required this.role, required this.label, required this.icon});
}

const List<RoleOption> roleOptions = [
  RoleOption(role: UserRole.landLeaser, label: 'Land leaser', icon: Icons.place_outlined),
  RoleOption(role: UserRole.farmer, label: 'Farmer', icon: Icons.local_florist_outlined),
  RoleOption(role: UserRole.buyer, label: 'Buyer', icon: Icons.warehouse_outlined),
  RoleOption(role: UserRole.seller, label: 'Seller', icon: Icons.shopping_basket_outlined),
];

/// 2x2 grid of role entry points shown on the landing screen.
class RoleSelectorGrid extends StatelessWidget {
  final void Function(UserRole role) onSelect;

  const RoleSelectorGrid({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpace.sm,
      crossAxisSpacing: AppSpace.sm,
      childAspectRatio: 1.6,
      children: roleOptions.map((option) {
        return _RoleCard(option: option, onTap: () => onSelect(option.role));
      }).toList(),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final RoleOption option;
  final VoidCallback onTap;

  const _RoleCard({required this.option, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.cardBorder, width: 0.75),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(option.icon, size: 22, color: AppColors.forest),
              const SizedBox(height: 6),
              Text(
                option.label,
                style: AppType.body(size: 12, weight: FontWeight.w500, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
