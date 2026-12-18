import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';
import 'creator_storefront_screen.dart';
import 'order_detail_screen.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  int _sellerTab = 0;

  // Page Builder controllers
  final TextEditingController _phoneCtrl = TextEditingController(text: '+91 98260 55102');
  final TextEditingController _otpCtrl = TextEditingController(text: '1234');
  final TextEditingController _ownerCtrl = TextEditingController();
  final TextEditingController _studioCtrl = TextEditingController();
  final TextEditingController _craftCtrl = TextEditingController();
  final TextEditingController _cityCtrl = TextEditingController();
  final TextEditingController _instaCtrl = TextEditingController();
  final TextEditingController _taglineCtrl = TextEditingController();
  final TextEditingController _storyCtrl = TextEditingController();
  final TextEditingController _priceFromCtrl = TextEditingController(text: '1800');
  final TextEditingController _docTitleCtrl = TextEditingController();
  VeyraCategory _builderCategory = VeyraCategory.sarees;
  bool _otpVerifiedLocal = true;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _ownerCtrl.dispose();
    _studioCtrl.dispose();
    _craftCtrl.dispose();
    _cityCtrl.dispose();
    _instaCtrl.dispose();
    _taglineCtrl.dispose();
    _storyCtrl.dispose();
    _priceFromCtrl.dispose();
    _docTitleCtrl.dispose();
    super.dispose();
  }

  void _openSendQuoteSheet(
      BuildContext context, VeyraAppState state, CustomOrderRequest order) {
    final priceCtrl = TextEditingController(text: '${order.estimatedPriceInr}');
    final daysCtrl = TextEditingController(text: '14');
    final msgCtrl = TextEditingController(
      text: 'Confirmed! We can weave/craft this to your exact shade & measurements.',
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
            decoration: const BoxDecoration(
              color: VeyraColors.pearlWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Send Quote for ${order.id}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Quoted Total (₹)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: daysCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Delivery (days)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: msgCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Note to Customer'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      state.sendMakerQuote(
                        orderId: order.id,
                        quotedPriceInr:
                            int.tryParse(priceCtrl.text.trim()) ?? order.estimatedPriceInr,
                        deliveryDays: int.tryParse(daysCtrl.text.trim()) ?? 14,
                        makerMessage: msgCtrl.text.trim(),
                      );
                      Navigator.of(ctx).pop();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: VeyraColors.inkPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    child: const Text('Send Quote to Customer'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openQuickProgressSheet(
      BuildContext context, VeyraAppState state, CustomOrderRequest order) {
    final noteCtrl = TextEditingController(
      text: 'Loom/craft progress photo shared — finishing border details!',
    );
    final trackingCtrl = TextEditingController(text: 'SR-IN-992041');
    OrderStage nextStage = order.stage == OrderStage.advancePaid
        ? OrderStage.inMaking
        : order.stage == OrderStage.inMaking
            ? OrderStage.shipped
            : OrderStage.delivered;
    bool includePhoto = true;

    const presets = [
      'Yarn dyed & swatch ready',
      'Weaving / stitching 50% done',
      'Finishing & quality check done',
      'Packed & dispatched via Shiprocket',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
                decoration: const BoxDecoration(
                  color: VeyraColors.pearlWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('One-Tap Progress Update',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Quick status presets + photo for makers who prefer voice/tap updates over typing.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [OrderStage.inMaking, OrderStage.shipped, OrderStage.delivered]
                          .map(
                            (st) => ChoiceChip(
                              label: Text(st.label),
                              selected: nextStage == st,
                              onSelected: (_) => setModalState(() => nextStage = st),
                              selectedColor: VeyraColors.softLavender,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: presets
                          .map(
                            (p) => ActionChip(
                              label: Text(p, style: const TextStyle(fontSize: 11.5)),
                              onPressed: () => noteCtrl.text = p,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(labelText: 'Update Note'),
                    ),
                    if (nextStage == OrderStage.shipped) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: trackingCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Shiprocket Tracking ID'),
                      ),
                    ],
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: includePhoto,
                      onChanged: (v) => setModalState(() => includePhoto = v),
                      title: const Text('Attach studio progress photo'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          state.postOrderProgress(
                            orderId: order.id,
                            nextStage: nextStage,
                            note: noteCtrl.text.trim(),
                            photoAsset: includePhoto ? order.category.previewAsset : null,
                            trackingCode: nextStage == OrderStage.shipped
                                ? trackingCtrl.text.trim()
                                : null,
                          );
                          Navigator.of(ctx).pop();
                        },
                        icon: const Icon(Icons.send_rounded, size: 16),
                        label: const Text('Send Update to Customer (App + WhatsApp)'),
                        style: FilledButton.styleFrom(
                          backgroundColor: VeyraColors.inkPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAddProductSheet(BuildContext context, VeyraAppState state) {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '2400');
    final daysCtrl = TextEditingController(text: '10–18 days');
    final addOnCtrl = TextEditingController(text: 'Silver Zari Border');
    final addOnPriceCtrl = TextEditingController(text: '800');
    VeyraCategory cat = state.activeSellerCreator.specialties.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
                decoration: const BoxDecoration(
                  color: VeyraColors.pearlWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Add Customizable Product',
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 10),
                      TextField(
                        controller: titleCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Product Title (e.g. Custom Silk Saree)'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: subCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Short Customization Summary'),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Base Price (₹)'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: daysCtrl,
                              decoration:
                                  const InputDecoration(labelText: 'Delivery Window'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: VeyraCategory.values
                            .map(
                              (c) => ChoiceChip(
                                label: Text(c.shortLabel, style: const TextStyle(fontSize: 11)),
                                selected: cat == c,
                                onSelected: (_) => setModalState(() => cat = c),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: addOnCtrl,
                              decoration: const InputDecoration(
                                  labelText: 'Custom Option Label'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: addOnPriceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: '+Extra ₹'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            if (titleCtrl.text.trim().isEmpty) return;
                            state.addSellerProduct(
                              title: titleCtrl.text.trim(),
                              subtitle: subCtrl.text.trim().isEmpty
                                  ? 'Made to order with custom colours & sizing.'
                                  : subCtrl.text.trim(),
                              basePriceInr: int.tryParse(priceCtrl.text.trim()) ?? 2400,
                              category: cat,
                              deliveryDays: daysCtrl.text.trim(),
                              options: [
                                CustomizationOption(
                                  id: 'opt_${DateTime.now().millisecondsSinceEpoch}',
                                  groupLabel: 'Custom',
                                  label: addOnCtrl.text.trim().isEmpty
                                      ? 'Custom Colour Dyeing'
                                      : addOnCtrl.text.trim(),
                                  extraPriceInr:
                                      int.tryParse(addOnPriceCtrl.text.trim()) ?? 0,
                                ),
                              ],
                            );
                            Navigator.of(ctx).pop();
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: VeyraColors.inkPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          child: const Text('Publish Product to Storefront'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final seller = state.activeSellerCreator;
    final sellerProducts = state.productsByCreator(seller.id);
    final sellerOrders = state.customOrders;

    return Scaffold(
      backgroundColor: VeyraColors.pageBgOf(context),
      body: Container(
        decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Seller Header Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const VeyraBrandMark(compact: true),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: VeyraColors.softLavender,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: const Text(
                              'MAKER STUDIO',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: VeyraColors.irisAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: state.toggleRole,
                          icon: const Icon(Icons.swap_horiz_rounded, size: 15),
                          label: const Text('Customer', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: VeyraColors.inkPrimary,
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            side: const BorderSide(color: VeyraColors.borderSoft),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Sign Out & Switch Account',
                          onPressed: state.signOut,
                          icon: const Icon(Icons.logout_rounded, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Brand Account: ${state.userName} (${state.userEmail})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: VeyraColors.mutedInkOf(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Active Studio Card + Switcher
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: VeyraColors.softWashOf(context),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: VeyraColors.borderOf(context),
                          width: 1.5,
                        ),
                        boxShadow: VeyraShadows.softFloat,
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundImage: AssetImage(seller.avatarAsset),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PopupMenuButton<String>(
                                  initialValue: seller.id,
                                  onSelected: state.setActiveSellerCreator,
                                  itemBuilder: (_) => state.creators
                                      .map((c) => PopupMenuItem(
                                            value: c.id,
                                            child: Text('${c.studioName} (${c.cityShort})'),
                                          ))
                                      .toList(),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          seller.studioName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context).textTheme.titleMedium,
                                        ),
                                      ),
                                      const Icon(Icons.arrow_drop_down_rounded),
                                    ],
                                  ),
                                ),
                                VerificationBadgePill(
                                  level: seller.verificationLevel,
                                  compact: true,
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CreatorStorefrontScreen(creator: seller),
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Live Page →', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 4 Mobile-First Seller Tabs
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SellerTabChip(
                            label: 'Orders & Inbox (${sellerOrders.length})',
                            selected: _sellerTab == 0,
                            onTap: () => setState(() => _sellerTab = 0),
                          ),
                          const SizedBox(width: 8),
                          _SellerTabChip(
                            label: 'Catalog (${sellerProducts.length})',
                            selected: _sellerTab == 1,
                            onTap: () => setState(() => _sellerTab = 1),
                          ),
                          const SizedBox(width: 8),
                          _SellerTabChip(
                            label: 'Page Builder',
                            selected: _sellerTab == 2,
                            onTap: () => setState(() => _sellerTab = 2),
                          ),
                          const SizedBox(width: 8),
                          _SellerTabChip(
                            label: 'Earnings & Trust',
                            selected: _sellerTab == 3,
                            onTap: () => setState(() => _sellerTab = 3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 40),
                  child: switch (_sellerTab) {
                    0 => _buildOrdersAndInbox(context, state, sellerOrders),
                    1 => _buildCatalogManager(context, state, seller, sellerProducts),
                    2 => _buildPageBuilder(context, state),
                    _ => _buildEarningsAndAnalytics(context, state, seller, sellerProducts),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersAndInbox(
      BuildContext context, VeyraAppState state, List<CustomOrderRequest> orders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Customer Requests & Active Commissions',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        ...orders.map(
          (o) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: VeyraColors.borderSoft),
              boxShadow: VeyraShadows.softFloat,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('${o.id} • ${o.productTitle}',
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: VeyraColors.softLavender,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        o.stage.label,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: VeyraColors.irisAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Studio: ${o.creatorName} • ${o.selectedSize}${o.isBulkOrder ? " • Bulk ${o.bulkQuantity} pcs" : ""}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  o.ideaDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: VeyraColors.inkMuted, fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (o.stage == OrderStage.requested)
                      FilledButton.icon(
                        onPressed: () => _openSendQuoteSheet(context, state, o),
                        icon: const Icon(Icons.request_quote_outlined, size: 15),
                        label: const Text('Send Quote'),
                        style: FilledButton.styleFrom(
                          backgroundColor: VeyraColors.inkPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    if (o.stage == OrderStage.advancePaid ||
                        o.stage == OrderStage.inMaking ||
                        o.stage == OrderStage.shipped)
                      FilledButton.icon(
                        onPressed: () => _openQuickProgressSheet(context, state, o),
                        icon: const Icon(Icons.camera_alt_outlined, size: 15),
                        label: const Text('Post Progress / Ship'),
                        style: FilledButton.styleFrom(
                          backgroundColor: VeyraColors.irisAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OrderDetailScreen(orderId: o.id),
                        ),
                      ),
                      child: const Text('Open Chat & Details'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCatalogManager(BuildContext context, VeyraAppState state, Creator seller,
      List<VeyraProduct> products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Products & Pricing',
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    'Monthly capacity: ${seller.monthlyCapacity} custom orders/mo • Price from ₹${seller.priceFromInr}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openAddProductSheet(context, state),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Add Piece'),
              style: FilledButton.styleFrom(
                backgroundColor: VeyraColors.inkPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...products.map(
          (p) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: VeyraColors.borderSoft),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: VeyraAssetImage(assetPath: p.imageAssets.first),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title, style: Theme.of(context).textTheme.titleMedium),
                      Text(
                        '₹${p.priceInr} • ${p.deliveryDays} • ${p.customizationOptions.length} add-ons',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPageBuilder(BuildContext context, VeyraAppState state) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: VeyraColors.borderSoft),
        boxShadow: VeyraShadows.softFloat,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Auto-Generate Maker Storefront',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Fill basic craft details & verify Phone OTP—your storefront page is created automatically.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 80,
                child: TextField(
                  controller: _otpCtrl,
                  decoration: const InputDecoration(labelText: 'OTP'),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: () {
                  setState(() => _otpVerifiedLocal = true);
                  state.verifySellerPhone();
                },
                child: Text(_otpVerifiedLocal ? 'Verified ✓' : 'Verify'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _studioCtrl,
            decoration: const InputDecoration(labelText: 'Business / Studio Name'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ownerCtrl,
                  decoration: const InputDecoration(labelText: 'Maker Name'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(labelText: 'City, State'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _craftCtrl,
                  decoration: const InputDecoration(labelText: 'Craft Type'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _instaCtrl,
                  decoration: const InputDecoration(labelText: 'Instagram Handle'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _taglineCtrl,
            decoration: const InputDecoration(labelText: 'Tagline'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _storyCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Studio Story'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _priceFromCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price From (₹)'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _docTitleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Documentary Title / YouTube Link (Optional)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: VeyraCategory.values
                .map(
                  (c) => ChoiceChip(
                    label: Text(c.shortLabel, style: const TextStyle(fontSize: 11)),
                    selected: _builderCategory == c,
                    onSelected: (_) => setState(() => _builderCategory = c),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                final studio = _studioCtrl.text.trim().isEmpty
                    ? 'Kala Heritage Looms'
                    : _studioCtrl.text.trim();
                final created = state.registerAutoGeneratedMakerPage(
                  ownerName: _ownerCtrl.text.trim().isEmpty
                      ? 'Meera Artisan'
                      : _ownerCtrl.text.trim(),
                  studioName: studio,
                  craftType: _craftCtrl.text.trim().isEmpty
                      ? _builderCategory.fullLabel
                      : _craftCtrl.text.trim(),
                  city: _cityCtrl.text.trim().isEmpty
                      ? 'Maheshwar, MP'
                      : _cityCtrl.text.trim(),
                  instagramHandle: _instaCtrl.text.trim().isEmpty
                      ? '@${studio.toLowerCase().replaceAll(' ', '')}'
                      : _instaCtrl.text.trim(),
                  tagline: _taglineCtrl.text.trim(),
                  story: _storyCtrl.text.trim().isEmpty
                      ? 'Handcrafted to order with verified materials and step-by-step progress photos.'
                      : _storyCtrl.text.trim(),
                  primaryCategory: _builderCategory,
                  priceFromInr: int.tryParse(_priceFromCtrl.text.trim()) ?? 1800,
                  minDays: 7,
                  maxDays: 14,
                  monthlyCapacity: 20,
                  documentaryTitle: _docTitleCtrl.text.trim(),
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CreatorStorefrontScreen(creator: created),
                  ),
                );
              },
              icon: const Icon(Icons.auto_awesome_rounded, size: 17),
              label: const Text('Auto-Generate Live Maker Page'),
              style: FilledButton.styleFrom(
                backgroundColor: VeyraColors.inkPrimary,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsAndAnalytics(BuildContext context, VeyraAppState state,
      Creator seller, List<VeyraProduct> products) {
    final escrowHeld = state.sellerEscrowHeldInr;
    final released = state.sellerTotalEarningsInr + 24600;
    final topProduct = products.isNotEmpty ? products.first.title : 'Custom Saree';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Earnings & Escrow Cards
        Row(
          children: [
            Expanded(
              child: _AnalyticsCard(
                label: 'Released Payouts',
                value: '₹$released',
                sub: 'After 8% platform fee',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AnalyticsCard(
                label: 'Held in Escrow',
                value: '₹$escrowHeld',
                sub: 'Releases on delivery',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _AnalyticsCard(
                label: 'Storefront Views',
                value: '${state.sellerStorefrontViews}',
                sub: 'Conversion: 8.4%',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AnalyticsCard(
                label: 'Top Piece',
                value: '★ ${seller.rating}',
                sub: topProduct,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Verification Tier Application
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: VeyraColors.borderSoft),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Maker Verification Level',
                      style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  VerificationBadgePill(level: seller.verificationLevel),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '• Basic: Phone + Instagram handle\n• Verified Maker: ID / GST / Udyam + sample photos\n• Trusted Maker: Documentary + 10+ delivered orders + 4.0★+',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (seller.verificationLevel == VerificationLevel.basic)
                    FilledButton(
                      onPressed: () =>
                          state.upgradeSellerVerification(VerificationLevel.verified),
                      style: FilledButton.styleFrom(
                        backgroundColor: VeyraColors.inkPrimary,
                      ),
                      child: const Text('Submit ID/GST → Verified Maker'),
                    ),
                  if (seller.verificationLevel != VerificationLevel.trusted)
                    OutlinedButton(
                      onPressed: () =>
                          state.upgradeSellerVerification(VerificationLevel.trusted),
                      child: const Text('Request Documentary & Trusted Badge'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SellerTabChip extends StatelessWidget {
  const _SellerTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? VeyraColors.inkPrimary : Colors.white,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? VeyraColors.inkPrimary : VeyraColors.borderSoft,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : VeyraColors.inkPrimary,
          ),
        ),
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.label,
    required this.value,
    required this.sub,
  });

  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: VeyraColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: VeyraColors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: VeyraColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
