import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../data/veyra_data.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';
import '../widgets/shopping_bag_sheet.dart';
import 'order_detail_screen.dart';

class CustomizationStudioScreen extends StatefulWidget {
  const CustomizationStudioScreen({
    super.key,
    this.initialProduct,
    this.initialColor,
    this.initialSize,
    this.isTabRoot = false,
  });

  final VeyraProduct? initialProduct;
  final Color? initialColor;
  final String? initialSize;
  final bool isTabRoot;

  @override
  State<CustomizationStudioScreen> createState() =>
      _CustomizationStudioScreenState();
}

class _CustomizationStudioScreenState extends State<CustomizationStudioScreen> {
  final GlobalKey<FormState> _studioFormKey = GlobalKey<FormState>();
  late VeyraProduct _selectedProduct;
  late Color _selectedColor;
  late String _selectedSize;
  final Set<String> _selectedOptionIds = {};
  final TextEditingController _nameController = TextEditingController(text: 'Aanya');
  final TextEditingController _ideaController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _deadlineController = TextEditingController(text: '15 Jan 2027');
  final TextEditingController _giftAddressController = TextEditingController();
  final TextEditingController _giftMessageController = TextEditingController();
  final List<String> _attachedRefs = ['Pastel Lavender Mood'];
  final List<PlacedStudioMotif> _placedMotifs = [];
  final GlobalKey _canvasKey = GlobalKey();
  bool _canvasDragHover = false;

  bool _requestSwatchFirst = false;
  bool _isBulkOrder = false;
  int _bulkQuantity = 10;
  bool _isGiftMode = false;

  static const List<Color> _studioPalette = [
    ...VeyraColors.rainbow7,
    Color(0xFFEC4899), // Rani Magenta
    Color(0xFFE4573D), // Terracotta Coral
    Color(0xFF0D8894), // Peacock Teal
    Color(0xFF62B89A), // Mint Sage
    Color(0xFFF3D8A8), // Champagne Zari
    Color(0xFFCBB6F8), // Lilac Mist
    Color(0xFF2B2735), // Longpi Charcoal
  ];

  static const List<String> _moodboardPresets = [
    'Reversible Chatai Border',
    'Pearl Edge Trim',
    'Pressed Botanicals',
    'Silver Zari Thread',
    'Calligraphy Foil',
    'Custom Motif Sketch',
  ];

  @override
  void initState() {
    super.initState();
    _selectedProduct = widget.initialProduct ?? VeyraData.products.first;
    _selectedColor = widget.initialColor ?? _selectedProduct.availableColors.first;
    _selectedSize = widget.initialSize ?? _selectedProduct.availableSizes.first;
    _budgetController.text = '${_selectedProduct.priceInr + 500}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ideaController.dispose();
    _instructionsController.dispose();
    _budgetController.dispose();
    _deadlineController.dispose();
    _giftAddressController.dispose();
    _giftMessageController.dispose();
    super.dispose();
  }

  void _selectProduct(VeyraProduct product) {
    setState(() {
      _selectedProduct = product;
      _selectedColor = product.availableColors.first;
      _selectedSize = product.availableSizes.first;
      _selectedOptionIds.clear();
      _budgetController.text = '${product.priceInr + 500}';
    });
  }

  void _runAiDesignAssistant() {
    final prompt = TextEditingController(text: 'Pastel wedding sangeet drape with subtle silver border');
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
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: VeyraColors.irisAccent),
                    const SizedBox(width: 8),
                    Text('AI Design Brief Assistant',
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Describe your occasion or reference vibe—GIVI generates a structured brief (colour, motif, border, finishing) for the maker.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: prompt,
                  maxLines: 2,
                  decoration: _studioInputDecoration(
                    'e.g. Haldi gift saree in champagne ivory with lotus motif',
                    Icons.auto_fix_high_rounded,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      final p = prompt.text.trim();
                      setState(() {
                        _selectedColor = const Color(0xFFCBB6F8);
                        _ideaController.text =
                            'AI Structured Brief (${p.isEmpty ? "Bespoke Occasion" : p}):\n• Body Colour: Soft Lilac Mist\n• Motif: Fine botanical / wildflower border\n• Border & Finish: Contrast silver-pearl trim with hand-finished edges';
                        if (!_attachedRefs.contains('AI Moodboard Brief')) {
                          _attachedRefs.add('AI Moodboard Brief');
                        }
                      });
                      Navigator.of(ctx).pop();
                    },
                    icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                    label: const Text('Generate Customization Brief'),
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
  }

  void _addReferenceDialog() {
    final controller = TextEditingController();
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
                Text('Attach Reference Photo & Swatches',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Pick a visual cue or attach your own reference photo filename.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _moodboardPresets.map((preset) {
                    final already = _attachedRefs.contains(preset);
                    return ActionChip(
                      label: Text(preset),
                      avatar: Icon(
                        already ? Icons.check_rounded : Icons.add_photo_alternate_outlined,
                        size: 16,
                      ),
                      backgroundColor:
                          already ? VeyraColors.softLavender : VeyraColors.softMist,
                      onPressed: () {
                        setState(() {
                          if (!already) _attachedRefs.add(preset);
                        });
                        Navigator.of(ctx).pop();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        decoration: InputDecoration(
                          hintText: 'e.g. Floral sketch IMG_204.jpg',
                          filled: true,
                          fillColor: VeyraColors.offWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(color: VeyraColors.borderSoft),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final text = controller.text.trim();
                        if (text.isNotEmpty && !_attachedRefs.contains(text)) {
                          setState(() => _attachedRefs.add(text));
                        }
                        Navigator.of(ctx).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: VeyraColors.inkPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Attach'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int _computeEstimatedTotal() {
    var optionsFee = 0;
    for (final opt in _selectedProduct.customizationOptions) {
      if (_selectedOptionIds.contains(opt.id)) {
        optionsFee += opt.extraPriceInr;
      }
    }
    final motifsFee =
        _placedMotifs.fold<int>(0, (sum, m) => sum + m.motif.extraPriceInr);
    final monogramFee = _nameController.text.trim().isNotEmpty ? 150 : 0;
    final swatchFee = _requestSwatchFirst ? 199 : 0;
    final unitPrice =
        _selectedProduct.priceInr + optionsFee + motifsFee + monogramFee;
    if (_isBulkOrder) {
      final gross = unitPrice * _bulkQuantity;
      final discountFactor = _bulkQuantity >= 100
          ? 0.72
          : _bulkQuantity >= 50
              ? 0.78
              : _bulkQuantity >= 25
                  ? 0.85
                  : 0.88;
      return (gross * discountFactor).round() + swatchFee;
    }
    return unitPrice + swatchFee;
  }

  void _addMotifToCanvas(StudioMotif motif, {Offset? globalDropOffset}) {
    var relX = 0.25 + ((_placedMotifs.length * 0.22) % 0.55);
    var relY = 0.28 + ((_placedMotifs.length * 0.16) % 0.45);
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (globalDropOffset != null && box != null && box.hasSize) {
      final local = box.globalToLocal(globalDropOffset);
      relX = ((local.dx + 32) / box.size.width).clamp(0.14, 0.84);
      relY = ((local.dy + 16) / box.size.height).clamp(0.18, 0.82);
    }
    setState(() {
      _placedMotifs.add(
        PlacedStudioMotif(
          instanceId:
              '${motif.id}_${DateTime.now().microsecondsSinceEpoch}',
          motif: motif,
          relX: relX,
          relY: relY,
        ),
      );
    });
  }

  void _submitRequest(VeyraAppState state) {
    if (!(_studioFormKey.currentState?.validate() ?? true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: VeyraColors.rainbowRed,
          content: Text(
            'Please fix highlighted fields in your custom brief before submitting.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
      return;
    }
    final creator = state.creatorById(_selectedProduct.creatorId);
    final estimated = _computeEstimatedTotal();
    final addOns = [
      ..._selectedProduct.customizationOptions
          .where((o) => _selectedOptionIds.contains(o.id))
          .map((o) => '${o.label} (+₹${o.extraPriceInr})'),
      ..._placedMotifs.map((m) => '${m.motif.label} Motif (+₹${m.motif.extraPriceInr})'),
    ];

    final req = CustomOrderRequest(
      id: 'ORD-${1000 + state.customOrders.length * 37 + 42}',
      productTitle: _selectedProduct.title,
      creatorId: creator.id,
      creatorName: creator.studioName,
      category: _selectedProduct.category,
      selectedColor: _selectedColor,
      selectedSize: _selectedSize,
      personalText: _nameController.text.trim(),
      ideaDescription: _ideaController.text.trim().isEmpty
          ? 'Bespoke ${VeyraColors.colorName(_selectedColor)} styling on ${_selectedProduct.title}'
          : _ideaController.text.trim(),
      specialInstructions: _instructionsController.text.trim(),
      referenceLabels: [
        ..._attachedRefs,
        ..._placedMotifs.map((m) => '${m.motif.symbol} ${m.motif.label}'),
      ],
      selectedAddOns: addOns,
      budgetInr: int.tryParse(_budgetController.text.trim()),
      deadlineLabel: _deadlineController.text.trim(),
      isBulkOrder: _isBulkOrder,
      bulkQuantity: _isBulkOrder ? _bulkQuantity : 1,
      requestSwatchFirst: _requestSwatchFirst,
      isGiftMode: _isGiftMode,
      giftReceiverAddress: _isGiftMode ? _giftAddressController.text.trim() : null,
      giftMessage: _isGiftMode ? _giftMessageController.text.trim() : null,
      estimatedPriceInr: estimated,
      stage: OrderStage.requested,
      createdAt: DateTime.now(),
      messages: [
        ChatMessage(
          id: 'msg_init_${DateTime.now().millisecondsSinceEpoch}',
          senderRole: AppRole.customer,
          senderName: state.userName,
          body:
              'Submitted custom brief for ${_selectedProduct.title} (${_isBulkOrder ? "$_bulkQuantity pcs bulk" : _selectedSize}). Target deadline: ${_deadlineController.text}.',
          timestampLabel: 'Just now',
        ),
      ],
    );

    state.submitCustomOrder(req);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
          decoration: const BoxDecoration(
            color: VeyraColors.pearlWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: VeyraColors.createAccentGradient,
                ),
                child: const Icon(Icons.auto_awesome_rounded,
                    color: Colors.white, size: 30),
              ),
              const SizedBox(height: 14),
              Text(
                'Custom Request Sent!',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                '${creator.studioName} received ${req.id} (Est. ₹${req.estimatedPriceInr}). Next: receive their quote, chat, and pay 40% via GIVI Escrow.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        if (!widget.isTabRoot && Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const Text('Keep Exploring'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(orderId: req.id),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: VeyraColors.inkPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      child: const Text('Open Quote & Chat'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final creator = state.creatorById(_selectedProduct.creatorId);
    final personalText = _nameController.text.trim();
    final estimatedTotal = _computeEstimatedTotal();

    return Scaffold(
      backgroundColor: VeyraColors.pageBgOf(context),
      body: Container(
        decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Studio Header + AI Design Assistant button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: Row(
                    children: [
                      if (!widget.isTabRoot) ...[
                        GlassPillButton(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CUSTOMIZATION STUDIO',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontSize: 10.5,
                                    letterSpacing: 1.6,
                                    color: VeyraColors.irisAccent,
                                  ),
                            ),
                            Text(
                              'Co-Create Your Piece',
                              style: Theme.of(context).textTheme.displayMedium,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _runAiDesignAssistant,
                        icon: const Icon(Icons.auto_fix_high_rounded, size: 15),
                        label: const Text('AI Brief'),
                        style: FilledButton.styleFrom(
                          backgroundColor: VeyraColors.softLavender,
                          foregroundColor: VeyraColors.inkPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Live Interactive Drag & Drop Preview Canvas
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DragTarget<Object>(
                        onWillAcceptWithDetails: (details) {
                          final ok = details.data is Color ||
                              details.data is StudioMotif;
                          if (ok && !_canvasDragHover) {
                            setState(() => _canvasDragHover = true);
                          }
                          return ok;
                        },
                        onLeave: (_) =>
                            setState(() => _canvasDragHover = false),
                        onAcceptWithDetails: (details) {
                          setState(() => _canvasDragHover = false);
                          final payload = details.data;
                          if (payload is Color) {
                            setState(() => _selectedColor = payload);
                          } else if (payload is StudioMotif) {
                            _addMotifToCanvas(payload,
                                globalDropOffset: details.offset);
                          }
                        },
                        builder: (context, candidateData, rejectedData) {
                          final active =
                              candidateData.isNotEmpty || _canvasDragHover;
                          return Container(
                            key: _canvasKey,
                            height: 256,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(32),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  VeyraColors.surfaceOf(context),
                                  _selectedColor.withValues(alpha: 0.56),
                                  VeyraColors.softSurfaceOf(context),
                                ],
                              ),
                              border: Border.all(
                                color: active
                                    ? VeyraColors.emeraldJade
                                    : _selectedColor.withValues(alpha: 0.7),
                                width: active ? 3.0 : 2.0,
                              ),
                              boxShadow: VeyraShadows.softFloat,
                            ),
                            child: LayoutBuilder(
                              builder: (context, boxConstraints) {
                                final w = boxConstraints.maxWidth;
                                final h = boxConstraints.maxHeight;
                                return Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Opacity(
                                        opacity: 0.88,
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          child: VeyraAssetImage(
                                            assetPath: _selectedProduct
                                                .imageAssets.first,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              _selectedColor.withValues(
                                                  alpha: 0.14),
                                              _selectedColor.withValues(
                                                  alpha: 0.46),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 14,
                                      left: 14,
                                      right: 14,
                                      child: Row(
                                        children: [
                                          Flexible(
                                              child: _StudioGlassTag(
                                                  label: _selectedSize)),
                                          const SizedBox(width: 8),
                                          Flexible(
                                              child: _StudioGlassTag(
                                                  label: creator.studioName)),
                                        ],
                                      ),
                                    ),
                                    if (personalText.isNotEmpty)
                                      Center(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(24),
                                          child: BackdropFilter(
                                            filter: ImageFilter.blur(
                                                sigmaX: 10, sigmaY: 10),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 22,
                                                      vertical: 10),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withValues(alpha: 0.82),
                                                borderRadius:
                                                    BorderRadius.circular(24),
                                                border: Border.all(
                                                    color: Colors.white),
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Text(
                                                    'LIVE PERSONALIZATION',
                                                    style: TextStyle(
                                                      fontSize: 9,
                                                      letterSpacing: 1.4,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: VeyraColors
                                                          .irisAccent,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    personalText,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .headlineMedium
                                                        ?.copyWith(
                                                          fontStyle:
                                                              FontStyle.italic,
                                                          color: VeyraColors
                                                              .inkPrimary,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    // Repositionable Dragged Craft Motifs on Canvas
                                    ..._placedMotifs.map((placed) {
                                      final px =
                                          (placed.relX * w - 42).clamp(8.0, w - 104);
                                      final py =
                                          (placed.relY * h - 16).clamp(38.0, h - 52);
                                      return Positioned(
                                        left: px,
                                        top: py,
                                        child: GestureDetector(
                                          onPanUpdate: (pan) {
                                            setState(() {
                                              final idx = _placedMotifs
                                                  .indexWhere((e) =>
                                                      e.instanceId ==
                                                      placed.instanceId);
                                              if (idx != -1) {
                                                _placedMotifs[idx] =
                                                    placed.copyWith(
                                                  relX: (placed.relX +
                                                          pan.delta.dx / w)
                                                      .clamp(0.12, 0.85),
                                                  relY: (placed.relY +
                                                          pan.delta.dy / h)
                                                      .clamp(0.18, 0.82),
                                                );
                                              }
                                            });
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 9, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: placed.motif.accentColor,
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                              border: Border.all(
                                                  color: Colors.white,
                                                  width: 1.5),
                                              boxShadow: VeyraShadows.pillGlow,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  '${placed.motif.symbol} ${placed.motif.label}',
                                                  style: const TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                GestureDetector(
                                                  onTap: () => setState(() =>
                                                      _placedMotifs.removeWhere(
                                                          (e) =>
                                                              e.instanceId ==
                                                              placed
                                                                  .instanceId)),
                                                  child: const Icon(
                                                      Icons.close_rounded,
                                                      size: 13,
                                                      color: Colors.white),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                    Positioned(
                                      bottom: 12,
                                      left: 12,
                                      right: 12,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 18,
                                            height: 18,
                                            decoration: BoxDecoration(
                                              color: _selectedColor,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.white,
                                                  width: 2),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: _StudioGlassTag(
                                              label: active
                                                  ? 'Release to apply!'
                                                  : '${VeyraColors.colorName(_selectedColor)} • ${_placedMotifs.length} motifs',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: VeyraColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(22),
                          border:
                              Border.all(color: VeyraColors.borderOf(context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.touch_app_rounded,
                                    size: 16,
                                    color: VeyraColors.roseberryPink),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'Drag & Drop Motifs onto Canvas (or tap)',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontSize: 13),
                                  ),
                                ),
                                if (_placedMotifs.isNotEmpty)
                                  TextButton(
                                    onPressed: () =>
                                        setState(() => _placedMotifs.clear()),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text('Clear',
                                        style: TextStyle(fontSize: 11.5)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: VeyraData.studioMotifs.map((motif) {
                                  final pill = Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 11, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: motif.accentColor
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(99),
                                      border:
                                          Border.all(color: motif.accentColor),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(motif.symbol,
                                            style:
                                                const TextStyle(fontSize: 13)),
                                        const SizedBox(width: 5),
                                        Text(
                                          '${motif.label} +₹${motif.extraPriceInr}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: VeyraColors.inkOf(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                  return Draggable<StudioMotif>(
                                    data: motif,
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: motif.accentColor,
                                          borderRadius:
                                              BorderRadius.circular(99),
                                          boxShadow: VeyraShadows.pillGlow,
                                        ),
                                        child: Text(
                                          '${motif.symbol} ${motif.label}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    child: GestureDetector(
                                      onTap: () => _addMotifToCanvas(motif),
                                      child: pill,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Choose Base Product
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text('1. Base Creation',
                          style: Theme.of(context).textTheme.titleMedium),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.products.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final p = state.products[index];
                          final selected = p.id == _selectedProduct.id;
                          return ChoiceChip(
                            label: Text(p.title),
                            selected: selected,
                            onSelected: (_) => _selectProduct(p),
                            selectedColor: VeyraColors.inkPrimary,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : VeyraColors.inkPrimary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Customization Controls Form
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '2. Craft Color & Glaze Palette',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _selectedColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: _selectedColor),
                            ),
                            child: Text(
                              VeyraColors.colorName(_selectedColor),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: VeyraColors.inkOf(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap or drag any color bubble onto the preview canvas above.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: VeyraColors.mutedInkOf(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: _studioPalette.map((color) {
                          final selected =
                              color.toARGB32() == _selectedColor.toARGB32();
                          final swatch = GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected
                                      ? VeyraColors.accentOf(context)
                                      : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: VeyraColors.borderOf(context)),
                                  boxShadow: VeyraShadows.softFloat,
                                ),
                              ),
                            ),
                          );
                          return Draggable<Color>(
                            data: color,
                            feedback: Material(
                              color: Colors.transparent,
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 3),
                                  boxShadow: VeyraShadows.pillGlow,
                                ),
                              ),
                            ),
                            child: Tooltip(
                              message: VeyraColors.colorName(color),
                              child: swatch,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      Text('3. Size / Length / Edition',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _selectedProduct.availableSizes.map((size) {
                          final selected = size == _selectedSize;
                          return ChoiceChip(
                            label: Text(size),
                            selected: selected,
                            onSelected: (_) => setState(() => _selectedSize = size),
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
                        }).toList(),
                      ),

                      // Craft-specific Add-ons with Extra Pricing
                      if (_selectedProduct.customizationOptions.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text('4. Craft Add-Ons & Extra Pricing',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _selectedProduct.customizationOptions.map((opt) {
                            final selected = _selectedOptionIds.contains(opt.id);
                            final priceTag =
                                opt.extraPriceInr == 0 ? 'Included' : '+₹${opt.extraPriceInr}';
                            return FilterChip(
                              label: Text('${opt.label} ($priceTag)'),
                              selected: selected,
                              onSelected: (v) {
                                setState(() {
                                  if (v) {
                                    _selectedOptionIds.add(opt.id);
                                  } else {
                                    _selectedOptionIds.remove(opt.id);
                                  }
                                });
                              },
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
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 20),

                      Text('5. Name, Monogram or Date (+₹150)',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Form(
                        key: _studioFormKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextFormField(
                              controller: _nameController,
                              onChanged: (_) => setState(() {}),
                              decoration: _studioInputDecoration(
                                'Enter initials, name, or short quote...',
                                Icons.edit_outlined,
                                label: 'Monogram / Personalization Text',
                              ),
                            ),
                            const SizedBox(height: 20),

                            Row(
                              children: [
                                Expanded(
                                  child: Text('6. Reference Photos & Swatches',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                ),
                                TextButton.icon(
                                  onPressed: _addReferenceDialog,
                                  icon: const Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 17),
                                  label: const Text('Upload Ref'),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _attachedRefs
                                  .map(
                                    (ref) => Chip(
                                      label: Text(ref),
                                      deleteIcon: const Icon(
                                          Icons.close_rounded,
                                          size: 15),
                                      onDeleted: () => setState(
                                          () => _attachedRefs.remove(ref)),
                                      backgroundColor:
                                          VeyraColors.softSurfaceOf(context),
                                      side: BorderSide(
                                          color: VeyraColors.borderOf(context)),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 20),

                            Text('7. Budget & Target Deadline',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _budgetController,
                                    keyboardType: TextInputType.number,
                                    validator: (v) {
                                      final parsed =
                                          int.tryParse((v ?? '').trim());
                                      if (parsed == null || parsed < 100) {
                                        return 'Min ₹100';
                                      }
                                      return null;
                                    },
                                    decoration: _studioInputDecoration(
                                      'Budget (₹)',
                                      Icons.currency_rupee_rounded,
                                      label: 'Budget (₹) *',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextFormField(
                                    controller: _deadlineController,
                                    validator: (v) =>
                                        (v == null || v.trim().length < 3)
                                            ? 'Enter date'
                                            : null,
                                    decoration: _studioInputDecoration(
                                      'Need by date',
                                      Icons.event_outlined,
                                      label: 'Target Date *',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            Text('8. Describe Your Idea',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _ideaController,
                              maxLines: 3,
                              decoration: _studioInputDecoration(
                                'Tell the creator the motif, thread shade, or occasion...',
                                Icons.lightbulb_outline_rounded,
                                label: 'Design Brief (Optional)',
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Swatch Sample, Bulk Wedding Order & Gift Mode Toggles
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: VeyraColors.surfaceOf(context),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                    color: VeyraColors.borderOf(context)),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: Column(
                                  children: [
                                    SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      value: _requestSwatchFirst,
                                      onChanged: (v) => setState(
                                          () => _requestSwatchFirst = v),
                                      title: const Text(
                                          'Request Fabric / Yarn Swatch First (+₹199)',
                                          style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600)),
                                      subtitle: const Text(
                                          'Maker mails a physical shade sample before weaving',
                                          style: TextStyle(fontSize: 11.5)),
                                    ),
                                    const Divider(height: 12),
                                    SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      value: _isBulkOrder,
                                      onChanged: (v) =>
                                          setState(() => _isBulkOrder = v),
                                      title: const Text(
                                          'Bulk / Wedding Group Order (10+ pcs • up to 28% off)',
                                          style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600)),
                                      subtitle: const Text(
                                          'Ideal for wedding favours, bridesmaids & boutiques',
                                          style: TextStyle(fontSize: 11.5)),
                                    ),
                                    if (_isBulkOrder) ...[
                                      Row(
                                        children: [
                                          const Text('Quantity:',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w600)),
                                          const SizedBox(width: 10),
                                          IconButton(
                                            onPressed: () {
                                              if (_bulkQuantity > 10) {
                                                setState(
                                                    () => _bulkQuantity -= 5);
                                              }
                                            },
                                            icon: const Icon(
                                                Icons.remove_circle_outline),
                                          ),
                                          Text('$_bulkQuantity pcs',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                          IconButton(
                                            onPressed: () => setState(
                                                () => _bulkQuantity += 5),
                                            icon: const Icon(
                                                Icons.add_circle_outline),
                                          ),
                                        ],
                                      ),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: const [
                                          (10, '10+ (-12%)'),
                                          (25, '25+ (-15%)'),
                                          (50, '50+ (-22%)'),
                                          (100, '100+ (-28%)'),
                                        ]
                                            .map(
                                              (tier) => ChoiceChip(
                                                label: Text(tier.$2,
                                                    style: const TextStyle(
                                                        fontSize: 11)),
                                                selected:
                                                    _bulkQuantity == tier.$1,
                                                onSelected: (_) => setState(
                                                    () =>
                                                        _bulkQuantity = tier.$1),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                      const SizedBox(height: 6),
                                    ],
                                    const Divider(height: 12),
                                    SwitchListTile.adaptive(
                                      contentPadding: EdgeInsets.zero,
                                      value: _isGiftMode,
                                      onChanged: (v) =>
                                          setState(() => _isGiftMode = v),
                                      title: const Text(
                                          'Gift Mode (Wrap, Card & Receiver Address)',
                                          style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600)),
                                    ),
                                    if (_isGiftMode) ...[
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _giftMessageController,
                                        decoration: _studioInputDecoration(
                                          'Handwritten card message...',
                                          Icons.card_giftcard_outlined,
                                          label: 'Gift Card Note',
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _giftAddressController,
                                        validator: (v) {
                                          if (!_isGiftMode) return null;
                                          if (v == null ||
                                              v.trim().length < 8) {
                                            return 'Enter complete receiver delivery address & PIN.';
                                          }
                                          return null;
                                        },
                                        decoration: _studioInputDecoration(
                                          'Receiver full delivery address & PIN...',
                                          Icons.location_on_outlined,
                                          label: 'Receiver Delivery Address *',
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Summary & Submit Bar
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: VeyraColors.surfaceOf(context),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: VeyraColors.borderOf(context)),
                          boxShadow: VeyraShadows.softFloat,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text('Estimated Custom Total',
                                      style: Theme.of(context).textTheme.bodyLarge),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '₹$estimatedTotal',
                                  style: Theme.of(context).textTheme.headlineMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: GestureDetector(
                                onTap: () => _submitRequest(state),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16, horizontal: 16),
                                  decoration: BoxDecoration(
                                    gradient: VeyraColors.createAccentGradient,
                                    borderRadius: BorderRadius.circular(99),
                                    boxShadow: VeyraShadows.pillGlow,
                                  ),
                                  alignment: Alignment.center,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.auto_awesome_rounded,
                                          size: 18, color: Colors.white),
                                      SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'Submit Custom Request & Get Quote',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  final motifLabels = _placedMotifs
                                      .map((m) => m.motif.label)
                                      .join(', ');
                                  state.addToBag(
                                    product: _selectedProduct,
                                    selectedSize: _selectedSize,
                                    selectedColor: _selectedColor,
                                    customNote: [
                                      VeyraColors.colorName(_selectedColor),
                                      if (_nameController.text.trim().isNotEmpty)
                                        'Text: ${_nameController.text.trim()}',
                                      if (motifLabels.isNotEmpty)
                                        'Motifs: $motifLabels',
                                    ].join(' • '),
                                  );
                                  showShoppingBagSheet(context);
                                },
                                icon: const Icon(Icons.shopping_bag_outlined,
                                    size: 17),
                                label: const Text(
                                  'Add Custom Design to Bag',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  foregroundColor: VeyraColors.inkOf(context),
                                  side: BorderSide(
                                      color: VeyraColors.borderOf(context)),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ),
                            ),
                          ],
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
    );
  }

  InputDecoration _studioInputDecoration(
    String hint,
    IconData icon, {
    String? label,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle:
          TextStyle(color: VeyraColors.mutedInkOf(context), fontSize: 13.5),
      prefixIcon: Icon(icon, size: 19, color: VeyraColors.accentOf(context)),
      filled: true,
      fillColor: VeyraColors.surfaceOf(context).withValues(alpha: 0.94),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: VeyraColors.borderOf(context)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide:
            BorderSide(color: VeyraColors.accentOf(context), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: VeyraColors.rainbowRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: VeyraColors.rainbowRed, width: 1.5),
      ),
    );
  }
}

class _StudioGlassTag extends StatelessWidget {
  const _StudioGlassTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: VeyraColors.inkPrimary,
        ),
      ),
    );
  }
}
