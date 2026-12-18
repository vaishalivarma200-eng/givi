import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';
import 'creator_storefront_screen.dart';
import 'customization_studio_screen.dart';
import 'order_detail_screen.dart';
import '../widgets/shopping_bag_sheet.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final VeyraProduct product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _activeImageIndex = 0;
  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 0;
  bool _bulkMode = false;
  int _bulkQty = 25;
  String _bulkOccasion = 'Wedding Favors';
  final TextEditingController _bulkNoteCtrl = TextEditingController();
  final TextEditingController _pinController =
      TextEditingController(text: '302001');
  String _pinStatus =
      'Express delivery in 2–4 days to Jaipur (302001) • COD & 14-day exchange available';

  int _bulkDiscountFor(int qty) {
    if (qty >= 100) return 28;
    if (qty >= 50) return 22;
    if (qty >= 25) return 15;
    if (qty >= 10) return 10;
    return 0;
  }

  @override
  void dispose() {
    _pinController.dispose();
    _bulkNoteCtrl.dispose();
    super.dispose();
  }

  void _checkPincode() {
    final pin = _pinController.text.trim();
    setState(() {
      if (pin.length == 6 && int.tryParse(pin) != null) {
        final days = widget.product.isFastShip48h ? '2–3 days (48h Express)' : widget.product.deliveryDays;
        _pinStatus =
            '✓ Serviceable to PIN $pin • Estimated arrival in $days • COD eligible';
      } else {
        _pinStatus = 'Please enter a valid 6-digit Indian PIN code.';
      }
    });
  }

  void _openSizeGuide(BuildContext context, VeyraProduct product) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          decoration: BoxDecoration(
            color: VeyraColors.surfaceOf(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Size & Custom Fit Guide',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Indian boutique sizing + custom made-to-measure support for ${product.category.shortLabel}.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Table(
                border: TableBorder.all(color: VeyraColors.borderOf(context)),
                children: const [
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('Size', style: TextStyle(fontWeight: FontWeight.w700))),
                    Padding(padding: EdgeInsets.all(8), child: Text('Bust (in)', style: TextStyle(fontWeight: FontWeight.w700))),
                    Padding(padding: EdgeInsets.all(8), child: Text('Waist (in)', style: TextStyle(fontWeight: FontWeight.w700))),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('XS / S')),
                    Padding(padding: EdgeInsets.all(8), child: Text('32–36"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('26–30"')),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('M / L')),
                    Padding(padding: EdgeInsets.all(8), child: Text('38–42"')),
                    Padding(padding: EdgeInsets.all(8), child: Text('32–36"')),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8), child: Text('Saree / Craft')),
                    Padding(padding: EdgeInsets.all(8), child: Text('5.5m / 6.3m')),
                    Padding(padding: EdgeInsets.all(8), child: Text('Custom Fit')),
                  ]),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                '✓ 14-Day Free Alteration & Exchange Guarantee on standard sizes.',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final state = VeyraScope.of(context);
    final creator = state.creatorById(product.creatorId);
    final reviews = state.reviewsForProduct(product);
    final isWishlisted = state.isWishlisted(product.id);
    final colorsPalette = <Color>[
      ...product.availableColors,
      ...VeyraColors.rainbow7.where(
        (rc) => !product.availableColors
            .any((pc) => pc.toARGB32() == rc.toARGB32()),
      ),
    ];
    final activeColor = colorsPalette[_selectedColorIndex % colorsPalette.length];

    return Scaffold(
      backgroundColor: VeyraColors.pageBgOf(context),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Large Product Image Gallery
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 430,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: product.imageAssets.length,
                        onPageChanged: (i) => setState(() => _activeImageIndex = i),
                        itemBuilder: (context, index) {
                          return VeyraAssetImage(
                            assetPath: product.imageAssets[index],
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                      Positioned(
                        left: 16,
                        bottom: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: activeColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 1.5),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                VeyraColors.colorName(activeColor),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Subtle pearl fade at bottom of gallery
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 60,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                VeyraColors.pageBgOf(context).withValues(alpha: 0.95),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Top Back & Wishlist Controls
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            children: [
                              GlassPillButton(
                                icon: Icons.arrow_back_rounded,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              const Spacer(),
                              GlassPillButton(
                                icon: isWishlisted
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                onTap: () => state.toggleWishlist(product.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Gallery Indicator Dots
                      Positioned(
                        bottom: 18,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            product.imageAssets.length,
                            (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _activeImageIndex ? 22 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == _activeImageIndex
                                    ? VeyraColors.irisAccent
                                    : Colors.white.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 130),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category & Delivery Pill Row
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                              decoration: BoxDecoration(
                                color: VeyraColors.softLavender,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                product.category.fullLabel.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                  color: VeyraColors.irisAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.star_rounded, size: 17, color: VeyraColors.irisAccent),
                          const SizedBox(width: 4),
                          Text(
                            '${product.rating} (${product.reviewCount})',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Text(
                        product.title,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '₹${product.priceInr}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: VeyraColors.inkOf(context),
                            ),
                          ),
                          Text(
                            '₹${product.mrpInr}',
                            style: TextStyle(
                              fontSize: 14,
                              decoration: TextDecoration.lineThrough,
                              color: VeyraColors.mutedInkOf(context),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: product.category.vividColor,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${product.discountPercent}% OFF • Save ₹${product.savingsInr}',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.subtitle,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 18),

                      // Creator Mini Profile Link
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CreatorStorefrontScreen(creator: creator),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: VeyraColors.surfaceOf(context),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: VeyraColors.borderOf(context)),
                            boxShadow: VeyraShadows.softFloat,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundImage: AssetImage(creator.avatarAsset),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      creator.studioName,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${creator.location} • Custom orders open',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontSize: 12,
                                            color: VeyraColors.inkMuted,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Savana-style Delivery, FSSAI & Guarantee Pills
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (product.foodSafety != null ||
                              creator.foodCompliance != null)
                            FssaiVerifiedBadge(
                              info:
                                  (product.foodSafety ?? creator.foodCompliance)!,
                            ),
                          if (product.isFastShip48h)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: VeyraColors.softSurfaceOf(context),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.bolt_rounded, size: 13),
                                  SizedBox(width: 4),
                                  Flexible(
                                    child: Text('48h Express Dispatch',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            ),
                          if (product.hasEasyExchange)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: VeyraColors.softSurfaceOf(context),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.swap_horiz_rounded, size: 13),
                                  SizedBox(width: 4),
                                  Flexible(
                                    child: Text('14-Day Alteration & Exchange',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Customization Options Preview + Size Guide
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Personalize Palette & Fit',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _openSizeGuide(context, product),
                            icon: const Icon(Icons.straighten_rounded, size: 16),
                            label: const Text('Size Guide'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(colorsPalette.length, (i) {
                          final color = colorsPalette[i];
                          final selected = i == _selectedColorIndex;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedColorIndex = i),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? color
                                      : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: VeyraColors.borderOf(context)),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Selected Rainbow Shade: ${VeyraColors.colorName(activeColor)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: VeyraColors.mutedInkOf(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(product.availableSizes.length, (i) {
                          final selected = i == _selectedSizeIndex;
                          return ChoiceChip(
                            label: Text(product.availableSizes[i]),
                            selected: selected,
                            onSelected: (_) => setState(() => _selectedSizeIndex = i),
                            selectedColor: VeyraColors.softLavender,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: selected
                                  ? VeyraColors.irisAccent
                                  : VeyraColors.borderSoft,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: product.customPrompts
                            .map(
                              (prompt) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: VeyraColors.softMist,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.auto_awesome_rounded,
                                        size: 13, color: VeyraColors.irisAccent),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        prompt,
                                        style: const TextStyle(
                                            fontSize: 12, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),

                      const SizedBox(height: 24),
                      Text('The Piece & Craft Story',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(product.description, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 8),
                      Text(
                        product.craftStory,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                      const SizedBox(height: 20),

                      // Delivery & Pincode Checker Panel
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: VeyraColors.softWashOf(context),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: VeyraColors.borderOf(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.local_shipping_outlined,
                                    color: VeyraColors.accentOf(context)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Crafted & Delivered in ${product.deliveryDays}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      Text(
                                        'Includes creator studio progress photo before dispatch.',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _pinController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText: 'Enter 6-digit PIN code',
                                      filled: true,
                                      fillColor: VeyraColors.surfaceOf(context),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 10),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(99),
                                        borderSide: BorderSide(
                                            color:
                                                VeyraColors.borderOf(context)),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: _checkPincode,
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        VeyraColors.inkOf(context),
                                    foregroundColor:
                                        VeyraColors.pageBgOf(context),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                  child: const Text('Check'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _pinStatus,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _pinStatus.startsWith('Please')
                                    ? VeyraColors.rainbowRed
                                    : VeyraColors.emeraldJade,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (product.foodSafety != null ||
                          creator.foodCompliance != null) ...[
                        const SizedBox(height: 18),
                        FoodSafetyComplianceCard(
                          info:
                              (product.foodSafety ?? creator.foodCompliance)!,
                        ),
                      ],

                      const SizedBox(height: 18),
                      // Bulk, Wedding & Corporate Order Options Card
                      _buildBulkOrderCard(
                        context: context,
                        product: product,
                        creator: creator,
                        state: state,
                        activeColor: activeColor,
                      ),

                      const SizedBox(height: 24),
                      Text('Pair With & Similar Crafts',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 292,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: state.products
                              .where((p) => p.id != product.id)
                              .take(6)
                              .length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final similar = state.products
                                .where((p) => p.id != product.id)
                                .take(6)
                                .toList()[index];
                            return ArchProductShowcase(
                              product: similar,
                              creator: state.creatorById(similar.creatorId),
                              width: 184,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ProductDetailScreen(product: similar),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),
                      Text('Customer Reviews', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 12),
                      ...reviews.map(
                        (review) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: VeyraColors.surfaceOf(context),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: VeyraColors.borderOf(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      review.authorName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      review.authorHandle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(color: VeyraColors.inkMuted),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.star_rounded,
                                      size: 15, color: VeyraColors.irisAccent),
                                  Text(' ${review.rating}'),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: VeyraColors.softMist,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  review.customNote,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: VeyraColors.irisAccent,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(review.comment,
                                  style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Sticky Bottom "Make It Yours" Bar
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 9, 9, 9),
                    decoration: BoxDecoration(
                      color: VeyraColors.surfaceOf(context).withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: VeyraColors.borderOf(context)),
                      boxShadow: VeyraShadows.softFloat,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '₹${product.priceInr}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                product.deliveryDays,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: VeyraColors.mutedInkOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 7,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      state.addToBag(
                                        product: product,
                                        selectedSize: product
                                            .availableSizes[_selectedSizeIndex],
                                        selectedColor: activeColor,
                                      );
                                      showShoppingBagSheet(context);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: VeyraColors.inkOf(context),
                                      side: BorderSide(
                                          color: VeyraColors.borderOf(context)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 10),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                    child: const Text(
                                      'Add to Bag',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11.5),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              CustomizationStudioScreen(
                                            initialProduct: product,
                                            initialColor: activeColor,
                                            initialSize: product.availableSizes[
                                                _selectedSizeIndex],
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 11),
                                      decoration: BoxDecoration(
                                        gradient:
                                            VeyraColors.createAccentGradient,
                                        borderRadius: BorderRadius.circular(99),
                                        boxShadow: VeyraShadows.pillGlow,
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.auto_awesome_rounded,
                                              size: 14, color: Colors.white),
                                          SizedBox(width: 5),
                                          Text(
                                            'Make It Yours',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkOrderCard({
    required BuildContext context,
    required VeyraProduct product,
    required Creator creator,
    required VeyraAppState state,
    required Color activeColor,
  }) {
    final pct = _bulkDiscountFor(_bulkQty);
    final unitInr = (product.priceInr * (1 - pct / 100)).round();
    final totalInr = unitInr * _bulkQty;
    final savedInr = (product.priceInr * _bulkQty) - totalInr;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VeyraColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _bulkMode
              ? VeyraColors.emeraldJade
              : VeyraColors.borderOf(context),
          width: _bulkMode ? 1.8 : 1.0,
        ),
        boxShadow: VeyraShadows.softFloat,
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _bulkMode,
              onChanged: (v) => setState(() => _bulkMode = v),
              title: const Text(
                'Bulk, Wedding & Corporate Orders',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                '10+ pcs: 10% off • 25+ pcs: 15% off • 50+ pcs: 22% off • 100+ pcs: 28% off',
                style: TextStyle(fontSize: 11.5),
              ),
            ),
            if (_bulkMode) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: const [
                  (10, '10 pcs (-10%)'),
                  (25, '25 pcs (-15%)'),
                  (50, '50 pcs (-22%)'),
                  (100, '100 pcs (-28%)'),
                ]
                    .map(
                      (t) => ChoiceChip(
                        label: Text(t.$2, style: const TextStyle(fontSize: 11)),
                        selected: _bulkQty == t.$1,
                        onSelected: (_) => setState(() => _bulkQty = t.$1),
                        selectedColor: VeyraColors.jadeSoft,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    child: Text('Custom Qty:',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 12.5)),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    onPressed: () {
                      if (_bulkQty > 10) setState(() => _bulkQty -= 5);
                    },
                    icon: const Icon(Icons.remove_circle_outline, size: 20),
                  ),
                  Text('$_bulkQty pcs',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    onPressed: () => setState(() => _bulkQty += 5),
                    icon: const Icon(Icons.add_circle_outline, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  'Wedding Favors',
                  'Sangeet / Mehendi',
                  'Corporate Gifting',
                  'Festive Hamper',
                ]
                    .map(
                      (occ) => ChoiceChip(
                        label: Text(occ, style: const TextStyle(fontSize: 11)),
                        selected: _bulkOccasion == occ,
                        onSelected: (_) => setState(() => _bulkOccasion = occ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _bulkNoteCtrl,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Add couple initials, company logo or ribbon note...',
                  filled: true,
                  fillColor: VeyraColors.softSurfaceOf(context),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Bulk Price: ₹$unitInr/pc × $_bulkQty = ₹$totalInr ($pct% OFF • Save ₹$savedInr)',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: VeyraColors.emeraldJade,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        state.addToBag(
                          product: product,
                          selectedSize: product.availableSizes[_selectedSizeIndex],
                          selectedColor: activeColor,
                          quantity: _bulkQty,
                          customNote:
                              'Bulk $_bulkOccasion (${_bulkNoteCtrl.text.trim()})',
                        );
                        showShoppingBagSheet(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: VeyraColors.emeraldJade,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 11),
                        side: const BorderSide(color: VeyraColors.emeraldJade),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Add Bulk to Bag',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final reqId =
                            'ORD-${1000 + state.customOrders.length * 37 + 49}';
                        state.submitCustomOrder(
                          CustomOrderRequest(
                            id: reqId,
                            productTitle: product.title,
                            creatorId: creator.id,
                            creatorName: creator.studioName,
                            category: product.category,
                            selectedColor: activeColor,
                            selectedSize:
                                product.availableSizes[_selectedSizeIndex],
                            personalText: _bulkNoteCtrl.text.trim().isEmpty
                                ? _bulkOccasion
                                : _bulkNoteCtrl.text.trim(),
                            ideaDescription:
                                'Bulk Order ($_bulkQty pcs • $_bulkOccasion) with $pct% tier discount.',
                            specialInstructions: _bulkNoteCtrl.text.trim(),
                            referenceLabels: ['$_bulkQty pcs Bulk', _bulkOccasion],
                            isBulkOrder: true,
                            bulkQuantity: _bulkQty,
                            estimatedPriceInr: totalInr,
                            stage: OrderStage.requested,
                            createdAt: DateTime.now(),
                            messages: [
                              ChatMessage(
                                id: 'm_bulk_${DateTime.now().millisecondsSinceEpoch}',
                                senderRole: AppRole.customer,
                                senderName: state.userName,
                                body:
                                    'Requesting bulk quote for $_bulkQty pcs (${product.title}) for $_bulkOccasion.',
                                timestampLabel: 'Just now',
                              ),
                            ],
                          ),
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(orderId: reqId),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: VeyraColors.emeraldJade,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Request Bulk Quote',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

