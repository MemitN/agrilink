import 'package:flutter/material.dart';
import '../core/haptics.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _titleController = TextEditingController();
  final _countyController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _listingType = 'Farmland';
  bool _isSubmitting = false;

  static const _types = ['Farmland', 'Greenhouse', 'Poultry unit', 'Dairy unit', 'Storage space'];

  @override
  void dispose() {
    _titleController.dispose();
    _countyController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty || _countyController.text.trim().isEmpty || _priceController.text.trim().isEmpty) {
      AppHaptics.warn();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in title, county, and price.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    AppHaptics.confirm();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listing submitted for verification.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add new listing')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.parchmentDeep,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder, width: 0.75),
                ),
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, size: 28, color: AppColors.textHint),
                      const SizedBox(height: 6),
                      Text('Add photos', style: AppType.body(size: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              Text('Listing type', style: AppType.label()),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _types.map((type) {
                  final selected = type == _listingType;
                  return ChoiceChip(
                    label: Text(type),
                    selected: selected,
                    onSelected: (_) {
                      AppHaptics.select();
                      setState(() => _listingType = type);
                    },
                    labelStyle: AppType.body(size: 12, color: selected ? AppColors.textOnDark : AppColors.textPrimary),
                    selectedColor: AppColors.forest,
                    backgroundColor: AppColors.white,
                    side: BorderSide(color: AppColors.cardBorder, width: 0.75),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpace.md),
              Text('Title', style: AppType.label()),
              const SizedBox(height: 6),
              TextField(controller: _titleController, decoration: const InputDecoration(hintText: 'e.g. 10 acres farm')),
              const SizedBox(height: AppSpace.md),
              Text('County', style: AppType.label()),
              const SizedBox(height: 6),
              TextField(controller: _countyController, decoration: const InputDecoration(hintText: 'e.g. Kisii county')),
              const SizedBox(height: AppSpace.md),
              Text('Price (KSh per year)', style: AppType.label()),
              const SizedBox(height: 6),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'e.g. 50000'),
              ),
              const SizedBox(height: AppSpace.md),
              Text('Description', style: AppType.label()),
              const SizedBox(height: 6),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(hintText: 'Describe the land, access, water source, soil type...'),
              ),
              const SizedBox(height: AppSpace.lg),
              Container(
                padding: const EdgeInsets.all(AppSpace.md),
                decoration: BoxDecoration(color: AppColors.pendingBg, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: AppColors.pendingText),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        'After submitting, your listing goes through the 4-tier verification process before it appears publicly.',
                        style: AppType.body(size: 12, color: AppColors.pendingText),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: _isSubmitting
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOnDark))
                    : const Text('Submit for verification'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
