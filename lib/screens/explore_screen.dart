import 'package:material_ui/material_ui.dart';
import '../data/veyra_data.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';
import 'creator_storefront_screen.dart';
import 'product_detail_screen.dart';

enum PriceBracket { all, under2000, mid2to4k, luxury4kPlus }

enum DeliveryFilter { all, fast10Days, heirloom }

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _makerFirstView = true;
  bool _onlyCustomizable = true;
  bool _onlyWithDocumentary = false;
  bool _onlyFast48h = false;
  bool _onlyBulkReady = false;
  bool _minRating47 = false;
  PriceBracket _priceBracket = PriceBracket.all;
  DeliveryFilter _deliveryFilter = DeliveryFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCompareSheet(BuildContext context, VeyraAppState state) {
    final makers = state.comparedCreators;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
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
                  Expanded(
                    child: Text('Compare Makers Side-by-Side',
                        style: Theme.of(context).textTheme.headlineMedium),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Compare price from, turnaround, verification, and documentary proof.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              if (makers.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('Tap "Compare" on any 2–3 makers to compare them here.'),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: makers
                        .map(
                          (m) => Container(
                            width: 196,
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: VeyraColors.softMist,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: VeyraColors.borderSoft),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    ClipOval(
                                      child: SizedBox(
                                        width: 40,
                                        height: 40,
                                        child: VeyraAssetImage(assetPath: m.avatarAsset),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: const Icon(Icons.close_rounded, size: 16),
                                      onPressed: () {
                                        state.toggleCompareCreator(m.id);
                                        if (state.comparedCreators.isEmpty) {
                                          Navigator.of(ctx).pop();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(m.studioName,
                                    style: Theme.of(context).textTheme.titleMedium),
                                Text(m.cityShort,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          fontSize: 12,
                                          color: VeyraColors.inkMuted,
                                        )),
                                const Divider(height: 18),
                                _CompareRow('Price From', '₹${m.priceFromInr}'),
                                _CompareRow('Delivery', m.deliveryWindowLabel),
                                _CompareRow('Rating', '${m.rating} ★ (${m.reviewCount})'),
                                _CompareRow('Tier', m.verificationLevel.label),
                                _CompareRow(
                                  'Documentary',
                                  m.hasDocumentary ? 'Available ✓' : 'Coming soon',
                                ),
                                _CompareRow('Team', m.teamSummary),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: () {
                                      Navigator.of(ctx).pop();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              CreatorStorefrontScreen(creator: m),
                                        ),
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: VeyraColors.inkPrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                    child: const Text('Open Page',
                                        style: TextStyle(fontSize: 12)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openCraftMapSheet(BuildContext context, VeyraAppState state) {
    final makers = state.creators;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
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
                  Expanded(
                    child: Text('India Craft Origin Map',
                        style: Theme.of(context).textTheme.headlineMedium),
                  ),
                  if (state.exploreCityFilter != null)
                    TextButton(
                      onPressed: () {
                        state.setExploreCityFilter(null);
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Clear city'),
                    ),
                ],
              ),
              Text(
                'Explore authentic regional craft hubs—tap a city cluster to filter makers.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                height: 290,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: VeyraColors.softLavenderWash,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: VeyraColors.borderSoft),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        // Decorative lat/lon lines
                        Positioned.fill(
                          child: CustomPaint(painter: _CraftMapGridPainter()),
                        ),
                        ...makers.map((m) {
                          final selected = state.exploreCityFilter == m.cityShort;
                          return Positioned(
                            left: (constraints.maxWidth - 110) * m.mapX.clamp(0.05, 0.85),
                            top: (constraints.maxHeight - 40) * m.mapY.clamp(0.08, 0.85),
                            child: GestureDetector(
                              onTap: () {
                                state.setExploreCityFilter(
                                  selected ? null : m.cityShort,
                                );
                                Navigator.of(ctx).pop();
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? VeyraColors.irisAccent
                                      : Colors.white.withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: selected
                                        ? Colors.white
                                        : VeyraColors.borderSoft,
                                  ),
                                  boxShadow: VeyraShadows.softFloat,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_on_rounded,
                                      size: 12,
                                      color: selected
                                          ? Colors.white
                                          : VeyraColors.irisAccent,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      m.cityShort,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? Colors.white
                                            : VeyraColors.inkPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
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
    final selectedCategory = state.exploreCategory;
    final cityFilter = state.exploreCityFilter;
    if (_searchController.text != state.exploreSearchQuery) {
      _searchController.text = state.exploreSearchQuery;
    }

    final query = state.exploreSearchQuery.trim();
    final qLower = query.toLowerCase();
    final isUnder999Query = qLower == 'under 999';
    final isExpressQuery = qLower == 'express';
    final isBulkQuery = qLower == 'bulk';

    final filteredProducts = state.products.where((p) {
      if (selectedCategory != null && p.category != selectedCategory) return false;
      if (_onlyCustomizable && !p.isCustomizable) return false;
      if ((_onlyFast48h || isExpressQuery) && !p.isFastShip48h) return false;
      if (isUnder999Query && p.priceInr > 999) return false;
      final creator = state.creatorById(p.creatorId);
      if ((_onlyBulkReady || isBulkQuery) && !creator.supportsBulkOrders) {
        return false;
      }
      if (_onlyWithDocumentary && !creator.hasDocumentary) return false;
      if (_minRating47 && p.rating < 4.7) return false;
      if (cityFilter != null && creator.cityShort != cityFilter) return false;

      if (_deliveryFilter == DeliveryFilter.fast10Days && creator.minDeliveryDays > 10) {
        return false;
      }
      if (_deliveryFilter == DeliveryFilter.heirloom && creator.maxDeliveryDays <= 10) {
        return false;
      }

      switch (_priceBracket) {
        case PriceBracket.all:
          break;
        case PriceBracket.under2000:
          if (p.priceInr >= 2000) return false;
        case PriceBracket.mid2to4k:
          if (p.priceInr < 2000 || p.priceInr > 4000) return false;
        case PriceBracket.luxury4kPlus:
          if (p.priceInr <= 4000) return false;
      }

      if (query.isNotEmpty &&
          !isUnder999Query &&
          !isExpressQuery &&
          !isBulkQuery) {
        final searchable =
            '${p.title} ${p.subtitle} ${p.regionTag} ${p.category.fullLabel} ${creator.studioName} ${creator.craftType} ${creator.location}';
        if (!VeyraSearch.matches(query, searchable)) return false;
      }
      return true;
    }).toList();

    final matchingCreators = state.creators.where((c) {
      if (selectedCategory != null && !c.specialties.contains(selectedCategory)) {
        return false;
      }
      if (_onlyWithDocumentary && !c.hasDocumentary) return false;
      if ((_onlyFast48h || isExpressQuery) && c.minDeliveryDays > 3) return false;
      if ((_onlyBulkReady || isBulkQuery) && !c.supportsBulkOrders) return false;
      if (isUnder999Query && c.priceFromInr > 999) return false;
      if (_minRating47 && c.rating < 4.7) return false;
      if (cityFilter != null && c.cityShort != cityFilter) return false;
      if (_deliveryFilter == DeliveryFilter.fast10Days && c.minDeliveryDays > 10) {
        return false;
      }
      if (_deliveryFilter == DeliveryFilter.heirloom && c.maxDeliveryDays <= 10) {
        return false;
      }
      switch (_priceBracket) {
        case PriceBracket.all:
          break;
        case PriceBracket.under2000:
          if (c.priceFromInr >= 2000) return false;
        case PriceBracket.mid2to4k:
          if (c.priceFromInr < 2000 || c.priceFromInr > 4000) return false;
        case PriceBracket.luxury4kPlus:
          if (c.priceFromInr <= 4000) return false;
      }
      if (query.isNotEmpty && !isUnder999Query && !isExpressQuery) {
        final makerProducts = state.productsByCreator(c.id).map((p) => p.title).join(' ');
        final searchable =
            '${c.studioName} ${c.name} ${c.craftType} ${c.location} ${c.tagline} $makerProducts';
        if (!VeyraSearch.matches(query, searchable)) return false;
      }
      return true;
    }).toList();

    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 900 ? 3 : 2;

    return Container(
      decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DISCOVER CUSTOM MAKERS',
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      fontSize: 10.5,
                                      letterSpacing: 1.6,
                                      color: VeyraColors.irisAccent,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Curated Worlds of Craft',
                                style: Theme.of(context).textTheme.displayMedium,
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _openCraftMapSheet(context, state),
                          icon: const Icon(Icons.map_outlined, size: 16),
                          label: Text(cityFilter ?? 'Craft Map'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: VeyraColors.inkOf(context),
                            backgroundColor: VeyraColors.surfaceOf(context),
                            side: BorderSide(color: VeyraColors.borderOf(context)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Synonym & Typo-tolerant Search Input
                    Container(
                      decoration: BoxDecoration(
                        color: VeyraColors.surfaceOf(context).withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: VeyraColors.borderOf(context)),
                        boxShadow: VeyraShadows.softFloat,
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: state.setExploreQuery,
                        decoration: InputDecoration(
                          hintText:
                              'Try "customizable saree", "sari", "maheshwar", "crochet"...',
                          hintStyle: const TextStyle(
                            color: VeyraColors.inkMuted,
                            fontSize: 13.5,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: VeyraColors.irisAccent,
                          ),
                          suffixIcon: query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    state.setExploreQuery('');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Makers vs Pieces Switcher + Compare Button
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ChoiceChip(
                          label: Text('Makers (${matchingCreators.length})'),
                          selected: _makerFirstView,
                          onSelected: (_) => setState(() => _makerFirstView = true),
                          selectedColor: VeyraColors.inkPrimary,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _makerFirstView ? Colors.white : VeyraColors.inkPrimary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        ChoiceChip(
                          label: Text('Pieces (${filteredProducts.length})'),
                          selected: !_makerFirstView,
                          onSelected: (_) => setState(() => _makerFirstView = false),
                          selectedColor: VeyraColors.inkPrimary,
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: !_makerFirstView ? Colors.white : VeyraColors.inkPrimary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        if (state.comparedCreators.isNotEmpty)
                          FilledButton.tonalIcon(
                            onPressed: () => _openCompareSheet(context, state),
                            icon: const Icon(Icons.compare_arrows_rounded, size: 15),
                            label: Text('Compare (${state.comparedCreators.length})'),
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
                  ],
                ),
              ),
            ),
          ),

          // Category Pill Selector
          SliverToBoxAdapter(
            child: SizedBox(
              height: 44,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChipPill(
                    label: 'All Crafts',
                    selected: selectedCategory == null,
                    onTap: () => state.setExploreCategory(null),
                  ),
                  const SizedBox(width: 8),
                  ...VeyraCategory.values.map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _FilterChipPill(
                        label: cat.shortLabel,
                        icon: cat.icon,
                        selected: selectedCategory == cat,
                        onTap: () => state.setExploreCategory(
                          selectedCategory == cat ? null : cat,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Blueprint Filters: Customizable, Documentary, Budget, Delivery Time, Rating
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Customizable'),
                      selected: _onlyCustomizable,
                      onSelected: (v) => setState(() => _onlyCustomizable = v),
                      selectedColor: VeyraColors.softLavender,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: VeyraColors.borderSoft),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.play_circle_outline_rounded,
                          size: 16),
                      label: const Text('Documentary'),
                      selected: _onlyWithDocumentary,
                      onSelected: (v) => setState(() => _onlyWithDocumentary = v),
                      selectedColor: VeyraColors.softLavender,
                      backgroundColor: VeyraColors.surfaceOf(context),
                      side: BorderSide(color: VeyraColors.borderOf(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.bolt_rounded, size: 16),
                      label: const Text('Express 48h'),
                      selected: _onlyFast48h,
                      onSelected: (v) => setState(() => _onlyFast48h = v),
                      selectedColor: VeyraColors.softSurfaceOf(context),
                      backgroundColor: VeyraColors.surfaceOf(context),
                      side: BorderSide(color: VeyraColors.borderOf(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.inventory_2_outlined, size: 16),
                      label: const Text('Bulk & Corporate'),
                      selected: _onlyBulkReady,
                      onSelected: (v) => setState(() => _onlyBulkReady = v),
                      selectedColor: VeyraColors.jadeSoft,
                      backgroundColor: VeyraColors.surfaceOf(context),
                      side: BorderSide(color: VeyraColors.borderOf(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('4.7★+'),
                      selected: _minRating47,
                      onSelected: (v) => setState(() => _minRating47 = v),
                      selectedColor: VeyraColors.softLavender,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: VeyraColors.borderSoft),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CompactDropdownPill<PriceBracket>(
                      value: _priceBracket,
                      labelFor: (b) => switch (b) {
                        PriceBracket.all => 'Budget: All',
                        PriceBracket.under2000 => 'Under ₹2,000',
                        PriceBracket.mid2to4k => '₹2,000–₹4,000',
                        PriceBracket.luxury4kPlus => '₹4,000+',
                      },
                      items: PriceBracket.values,
                      onChanged: (v) => setState(() => _priceBracket = v),
                    ),
                    const SizedBox(width: 8),
                    _CompactDropdownPill<DeliveryFilter>(
                      value: _deliveryFilter,
                      labelFor: (d) => switch (d) {
                        DeliveryFilter.all => 'Delivery: Any',
                        DeliveryFilter.fast10Days => '≤ 10 days',
                        DeliveryFilter.heirloom => 'Heirloom (10d+)',
                      },
                      items: DeliveryFilter.values,
                      onChanged: (v) => setState(() => _deliveryFilter = v),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Main Results: Maker-first List OR Custom Pieces Grid
          if (_makerFirstView)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
              sliver: matchingCreators.isEmpty
                  ? SliverToBoxAdapter(
                      child: _EmptySearchBanner(
                        onReset: () {
                          _searchController.clear();
                          state.setExploreQuery('');
                          state.setExploreCategory(null);
                          state.setExploreCityFilter(null);
                          setState(() {
                            _onlyWithDocumentary = false;
                            _minRating47 = false;
                            _priceBracket = PriceBracket.all;
                            _deliveryFilter = DeliveryFilter.all;
                          });
                        },
                      ),
                    )
                  : SliverList.builder(
                      itemCount: matchingCreators.length,
                      itemBuilder: (context, index) {
                        final maker = matchingCreators[index];
                        final compared = state.isCompared(maker.id);
                        return _MakerResultCard(
                          maker: maker,
                          compared: compared,
                          onToggleCompare: () => state.toggleCompareCreator(maker.id),
                          onOpen: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CreatorStorefrontScreen(creator: maker),
                            ),
                          ),
                        );
                      },
                    ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
              sliver: filteredProducts.isEmpty
                  ? SliverToBoxAdapter(
                      child: _EmptySearchBanner(
                        onReset: () {
                          _searchController.clear();
                          state.setExploreQuery('');
                          state.setExploreCategory(null);
                        },
                      ),
                    )
                  : SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        mainAxisSpacing: 18,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.65,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final p = filteredProducts[index];
                          final c = state.creatorById(p.creatorId);
                          return ArchProductShowcase(
                            product: p,
                            creator: c,
                            width: double.infinity,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProductDetailScreen(product: p),
                              ),
                            ),
                          );
                        },
                        childCount: filteredProducts.length,
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class _MakerResultCard extends StatelessWidget {
  const _MakerResultCard({
    required this.maker,
    required this.compared,
    required this.onToggleCompare,
    required this.onOpen,
  });

  final Creator maker;
  final bool compared;
  final VoidCallback onToggleCompare;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: VeyraColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: VeyraColors.borderOf(context)),
          boxShadow: VeyraShadows.softFloat,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: VeyraAssetImage(assetPath: maker.avatarAsset),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          VerificationBadgePill(
                              level: maker.verificationLevel, compact: true),
                          DocumentaryBadgePill(hasDocumentary: maker.hasDocumentary),
                          if (maker.foodCompliance != null)
                            FssaiVerifiedBadge(
                                info: maker.foodCompliance!, compact: true),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        maker.studioName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${maker.craftType} • ${maker.cityShort}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              color: VeyraColors.inkMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'From ₹${maker.priceFromInr}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${maker.deliveryWindowLabel} • ★ ${maker.rating} (${maker.reviewCount})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: VeyraColors.inkSecondary),
                  ),
                ),
                TextButton(
                  onPressed: onToggleCompare,
                  style: TextButton.styleFrom(
                    foregroundColor:
                        compared ? VeyraColors.irisAccent : VeyraColors.inkMuted,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    compared ? 'Compared ✓' : '+ Compare',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: VeyraColors.inkMuted,
              letterSpacing: 1.0,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: VeyraColors.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySearchBanner extends StatelessWidget {
  const _EmptySearchBanner({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: VeyraColors.borderSoft),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 34, color: VeyraColors.irisAccent),
          const SizedBox(height: 10),
          Text('No makers matched those filters',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          TextButton(onPressed: onReset, child: const Text('Reset all filters')),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? VeyraColors.inkOf(context)
              : VeyraColors.surfaceOf(context).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected
                ? VeyraColors.inkOf(context)
                : VeyraColors.borderOf(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected
                    ? VeyraColors.pageBgOf(context)
                    : VeyraColors.accentOf(context),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected
                    ? VeyraColors.pageBgOf(context)
                    : VeyraColors.inkOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactDropdownPill<T> extends StatelessWidget {
  const _CompactDropdownPill({
    required this.value,
    required this.labelFor,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final String Function(T) labelFor;
  final List<T> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => items
          .map((item) => PopupMenuItem<T>(value: item, child: Text(labelFor(item))))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: VeyraColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: VeyraColors.borderOf(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              labelFor(value),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: VeyraColors.inkOf(context),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}

class _CraftMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = VeyraColors.lightViolet.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      final y = size.height * (i / 6);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    for (var i = 1; i < 6; i++) {
      final x = size.width * (i / 6);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
