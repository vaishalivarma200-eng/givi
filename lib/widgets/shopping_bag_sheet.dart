import 'package:material_ui/material_ui.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import 'editorial_components.dart';

void showShoppingBagSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _ShoppingBagSheet(),
  );
}

class _ShoppingBagSheet extends StatefulWidget {
  const _ShoppingBagSheet();

  @override
  State<_ShoppingBagSheet> createState() => _ShoppingBagSheetState();
}

class _ShoppingBagSheetState extends State<_ShoppingBagSheet> {
  final TextEditingController _couponCtrl = TextEditingController();
  String _paymentMethod = 'UPI / Cards (Instant)';
  String? _couponError;

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final items = state.bagItems;
    final subtotal = state.bagSubtotalInr;
    final freeShipProgress = (subtotal / 1499).clamp(0.0, 1.0);
    final remainingForFreeShip = (1499 - subtotal).clamp(0, 1499);
    final addr = state.savedAddresses.isNotEmpty
        ? '${state.savedAddresses.first.addressLine}, ${state.savedAddresses.first.cityPin}'
        : '402 Pearl Residency, Bandra West, Mumbai 400050';

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
        decoration: BoxDecoration(
          color: VeyraColors.surfaceOf(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your GIVI Bag (${state.bagCount})',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Savana-style Free Shipping Bar
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VeyraColors.softSurfaceOf(context),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      remainingForFreeShip == 0 && subtotal > 0
                          ? 'Unlocked FREE Express Shipping + 14-Day Easy Exchange ✓'
                          : 'Add ₹$remainingForFreeShip more for FREE Express Shipping',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: VeyraColors.accentOf(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: freeShipProgress,
                        minHeight: 5,
                        backgroundColor: VeyraColors.borderOf(context),
                        valueColor: AlwaysStoppedAnimation(VeyraColors.accentOf(context)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 38,
                          color: VeyraColors.accentOf(context),
                        ),
                        const SizedBox(height: 10),
                        Text('Your bag is empty',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Add ready-to-ship crafts, Jaipur pottery, or Shop-the-Look bundles.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                ...items.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: VeyraColors.pageBgOf(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: VeyraColors.borderOf(context)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: VeyraAssetImage(
                                assetPath: item.product.imageAssets.first),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontSize: 13.5),
                              ),
                              Text(
                                '${item.creatorName} • ${item.selectedSize}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontSize: 11.5,
                                      color: VeyraColors.mutedInkOf(context),
                                    ),
                              ),
                              Text(
                                '₹${item.lineTotalInr}${item.bulkDiscountPercent > 0 ? ' (${item.bulkDiscountPercent}% Bulk OFF)' : ''}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: item.bulkDiscountPercent > 0
                                      ? VeyraColors.emeraldJade
                                      : VeyraColors.inkOf(context),
                                ),
                              ),
                              if (item.bulkSavedInr > 0)
                                Text(
                                  'Bulk Pack Saved ₹${item.bulkSavedInr}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: VeyraColors.emeraldJade,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 28),
                              onPressed: () => state.updateBagQuantity(item.id, -1),
                              icon: const Icon(Icons.remove_circle_outline, size: 20),
                            ),
                            Text('${item.quantity}',
                                style: const TextStyle(fontWeight: FontWeight.w700)),
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 28),
                              onPressed: () => state.updateBagQuantity(item.id, 1),
                              icon: const Icon(Icons.add_circle_outline, size: 20),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Coupon Code Input + Quick Pills
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponCtrl,
                        decoration: InputDecoration(
                          hintText: 'Coupon (GIVI10, POTTERY15, FIRST150)',
                          errorText: _couponError,
                          filled: true,
                          fillColor: VeyraColors.softSurfaceOf(context),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(99),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final ok = state.applyCoupon(_couponCtrl.text);
                        setState(() {
                          _couponError = ok ? null : 'Try GIVI10 or POTTERY15';
                        });
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: VeyraColors.inkOf(context),
                        foregroundColor: VeyraColors.pageBgOf(context),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: ['GIVI10', 'POTTERY15', 'FIRST150']
                      .map(
                        (code) => ActionChip(
                          label: Text(code, style: const TextStyle(fontSize: 11)),
                          onPressed: () {
                            _couponCtrl.text = code;
                            state.applyCoupon(code);
                            setState(() => _couponError = null);
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Text('Payment Mode', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    'UPI / Cards (Instant)',
                    '40% Advance Escrow',
                    'Cash on Delivery',
                  ]
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m, style: const TextStyle(fontSize: 11.5)),
                          selected: _paymentMethod == m,
                          onSelected: (_) => setState(() => _paymentMethod = m),
                          selectedColor: VeyraColors.softSurfaceOf(context),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: VeyraColors.surfaceOf(context),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: VeyraColors.borderOf(context)),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: SwitchListTile.adaptive(
                      value: state.giftWrapSelected,
                      onChanged: state.toggleGiftWrap,
                      title: const Text(
                        'Add Silk Potli & Calligraphy Gift Wrap (+₹79)',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: VeyraColors.softSurfaceOf(context),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _BagSummaryRow('Total MRP', '₹${state.bagMrpTotalInr}'),
                      const SizedBox(height: 4),
                      _BagSummaryRow('Bag Subtotal', '₹${state.bagSubtotalInr}'),
                      if (state.bagDiscountInr > 0) ...[
                        const SizedBox(height: 4),
                        _BagSummaryRow(
                          'Coupon (${state.appliedCoupon})',
                          '-₹${state.bagDiscountInr}',
                          accent: true,
                        ),
                      ],
                      if (state.giftWrapFeeInr > 0) ...[
                        const SizedBox(height: 4),
                        _BagSummaryRow(
                          'Silk Potli Gift Wrap',
                          '+₹${state.giftWrapFeeInr}',
                        ),
                      ],
                      const SizedBox(height: 4),
                      _BagSummaryRow(
                        'Shipping & 14-Day Exchange',
                        remainingForFreeShip == 0 ? 'FREE' : '₹79',
                      ),
                      if (state.bagTotalSavingsInr > 0) ...[
                        const SizedBox(height: 4),
                        _BagSummaryRow(
                          'Total Craft Savings',
                          '₹${state.bagTotalSavingsInr}',
                          accent: true,
                        ),
                      ],
                      const Divider(height: 14),
                      _BagSummaryRow(
                        'Payable Total',
                        '₹${state.bagTotalInr + (remainingForFreeShip == 0 ? 0 : 79)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      state.checkoutBag(
                        paymentMethod: _paymentMethod,
                        deliveryAddress: addr,
                      );
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          behavior: SnackBarBehavior.floating,
                          content: Text('Order placed! Track progress in Profile.'),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: VeyraColors.inkOf(context),
                      foregroundColor: VeyraColors.pageBgOf(context),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    child: Text('Checkout • ₹${state.bagTotalInr}'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BagSummaryRow extends StatelessWidget {
  const _BagSummaryRow(
    this.label,
    this.value, {
    this.bold = false,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool bold;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 14 : 12.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold || accent ? FontWeight.w700 : FontWeight.w600,
            color: accent ? VeyraColors.accentOf(context) : null,
          ),
        ),
      ],
    );
  }
}

