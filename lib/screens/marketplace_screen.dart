import 'package:flutter/material.dart';
import '../core/app_route.dart';
import '../core/haptics.dart';
import '../core/service_locator.dart';
import '../models/produce_listing.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_type.dart';
import '../widgets/async_builder.dart';
import '../widgets/formatters.dart';
import '../widgets/icon_map.dart';
import '../widgets/skeleton.dart';
import '../widgets/verification_seal.dart';
import 'marketplace_chat_screen.dart';

enum MarketplaceMode { buy, sell }

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  MarketplaceMode _mode = MarketplaceMode.buy;

  void _openChat(BuildContext context, String farmerName, String contextLabel) {
    AppHaptics.select();
    Navigator.of(context).push(
      AppRoute.to(MarketplaceChatScreen(counterpartyName: farmerName, contextLabel: contextLabel)),
    );
  }

  void _buy(BuildContext context, ProduceListing listing) {
    AppHaptics.confirm();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Purchase request sent for ${listing.crop}')),
    );
  }

  void _openPostForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.parchment,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => const _PostProduceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Soko marketplace')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.xxl),
        children: [
          Row(
            children: [
              Expanded(
                child: _ModeButton(
                  label: 'Buy',
                  selected: _mode == MarketplaceMode.buy,
                  onTap: () {
                    AppHaptics.select();
                    setState(() => _mode = MarketplaceMode.buy);
                  },
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _ModeButton(
                  label: 'Sell',
                  selected: _mode == MarketplaceMode.sell,
                  onTap: () {
                    AppHaptics.select();
                    setState(() => _mode = MarketplaceMode.sell);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          if (_mode == MarketplaceMode.buy)
            AsyncBuilder<List<ProduceListing>>(
              load: () => ServiceLocator.marketplace.getListings(),
              skeleton: const SkeletonList(count: 2),
              builder: (context, listings) => Column(
                children: listings.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.md),
                      child: _ProduceCard(
                        listing: p,
                        onChat: () => _openChat(context, '${p.crop} seller', '${p.crop}, ${p.county}'),
                        onBuy: () => _buy(context, p),
                      ),
                    )).toList(),
              ),
            )
          else
            _SellPrompt(onPost: () => _openPostForm(context)),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.forest : AppColors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: selected ? null : Border.all(color: AppColors.cardBorder, width: 0.75),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppType.body(
              size: 13,
              weight: FontWeight.w500,
              color: selected ? AppColors.textOnDark : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProduceCard extends StatelessWidget {
  final ProduceListing listing;
  final VoidCallback onChat;
  final VoidCallback onBuy;
  const _ProduceCard({required this.listing, required this.onChat, required this.onBuy});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(iconFor(listing.icon), size: 18, color: AppColors.forest),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${listing.crop}, ${listing.county}', style: AppType.display(size: 15)),
                      const SizedBox(height: 2),
                      Text(
                        '${formatQuantity(listing.quantity)} ${listing.quantityUnit} available',
                        style: AppType.body(size: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (listing.farmerVerified) const VerifiedPill(),
              ],
            ),
            const SizedBox(height: AppSpace.sm + 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(children: [
                    TextSpan(text: formatKsh(listing.priceKsh), style: AppType.data(size: 14)),
                    TextSpan(text: '/${listing.priceUnit}', style: AppType.data(size: 10, color: AppColors.textHint, weight: FontWeight.w400)),
                  ]),
                ),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: onChat,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(8),
                        minimumSize: Size.zero,
                      ),
                      child: Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.forest),
                    ),
                    const SizedBox(width: 6),
                    ElevatedButton(
                      onPressed: onBuy,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        minimumSize: Size.zero,
                      ),
                      child: Text('Buy', style: AppType.body(size: 12, weight: FontWeight.w500, color: AppColors.textOnDark)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SellPrompt extends StatelessWidget {
  final VoidCallback onPost;
  const _SellPrompt({required this.onPost});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          children: [
            Icon(Icons.add_box_outlined, size: 28, color: AppColors.forest),
            const SizedBox(height: AppSpace.sm),
            Text(
              'List your produce',
              style: AppType.display(size: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Reach verified buyers across Kenya directly.',
              style: AppType.body(size: 12, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpace.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPost,
                child: const Text('Post your produce'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PostProduceSheet extends StatefulWidget {
  const _PostProduceSheet();

  @override
  State<_PostProduceSheet> createState() => _PostProduceSheetState();
}

class _PostProduceSheetState extends State<_PostProduceSheet> {
  final _cropController = TextEditingController();
  final _countyController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _cropController.dispose();
    _countyController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final quantity = double.tryParse(_quantityController.text) ?? 0;
    final price = int.tryParse(_priceController.text) ?? 0;

    setState(() => _isSubmitting = true);
    final result = await ServiceLocator.marketplace.postProduce(
      crop: _cropController.text,
      county: _countyController.text,
      quantity: quantity,
      unit: 'kg',
      priceKsh: price,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    result.when(
      ok: (_) {
        AppHaptics.confirm();
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produce posted to the marketplace.')),
        );
      },
      error: (m) {
        AppHaptics.warn();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Post your produce', style: AppType.display(size: 17)),
            const SizedBox(height: AppSpace.lg),
            Text('Crop', style: AppType.label()),
            const SizedBox(height: 6),
            TextField(controller: _cropController, decoration: const InputDecoration(hintText: 'e.g. Maize')),
            const SizedBox(height: AppSpace.md),
            Text('County', style: AppType.label()),
            const SizedBox(height: 6),
            TextField(controller: _countyController, decoration: const InputDecoration(hintText: 'e.g. Kisii county')),
            const SizedBox(height: AppSpace.md),
            Text('Quantity (kg)', style: AppType.label()),
            const SizedBox(height: 6),
            TextField(controller: _quantityController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'e.g. 200')),
            const SizedBox(height: AppSpace.md),
            Text('Price per kg (KSh)', style: AppType.label()),
            const SizedBox(height: 6),
            TextField(controller: _priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'e.g. 60')),
            const SizedBox(height: AppSpace.xl),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: _isSubmitting
                  ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textOnDark))
                  : const Text('Post produce'),
            ),
          ],
        ),
      ),
    );
  }
}
