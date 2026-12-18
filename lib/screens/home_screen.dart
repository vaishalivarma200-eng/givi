import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../data/veyra_data.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';
import '../widgets/shopping_bag_sheet.dart';
import '../widgets/veyra_universe_widget.dart';
import 'creator_storefront_screen.dart';
import 'customization_studio_screen.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  int _featuredCreatorIndex = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (mounted) {
        setState(() {
          _scrollOffset = _scrollController.offset;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openProduct(VeyraProduct product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _openCreator(Creator creator) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreatorStorefrontScreen(creator: creator),
      ),
    );
  }

  void _openStudio([VeyraProduct? initialProduct]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomizationStudioScreen(initialProduct: initialProduct),
      ),
    );
  }

  void _openNotificationsSheet(VeyraAppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          decoration: const BoxDecoration(
            color: VeyraColors.pearlWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: VeyraColors.borderSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Studio Updates',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 14),
              ...state.notifications.map(
                (n) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: n.unread ? VeyraColors.softMist : VeyraColors.offWhite,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: VeyraColors.borderSoft),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.only(top: 5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: n.unread ? VeyraColors.irisAccent : VeyraColors.inkMuted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontSize: 14),
                            ),
                            const SizedBox(height: 3),
                            Text(n.body, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      Text(
                        n.timeAgo,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 11,
                              color: VeyraColors.inkMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openMakerStory(MakerStoryItem story, VeyraAppState state) {
    final creator = state.creatorById(story.creatorId);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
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
                  CircleAvatar(backgroundImage: AssetImage(creator.avatarAsset)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(creator.studioName,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text('${creator.cityShort} • ${story.timeAgo}',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  VerificationBadgePill(level: creator.verificationLevel, compact: true),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: VeyraAssetImage(assetPath: story.imageAsset),
                ),
              ),
              const SizedBox(height: 12),
              Text(story.caption, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _openCreator(creator);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: VeyraColors.inkPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  child: Text('Visit ${creator.studioName} →'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<VeyraProduct> _diverseImagesFirst(List<VeyraProduct> source) {
    final seen = <String>{};
    final distinct = <VeyraProduct>[];
    final remainder = <VeyraProduct>[];
    for (final p in source) {
      final asset = p.imageAssets.first;
      if (seen.add(asset)) {
        distinct.add(p);
      } else {
        remainder.add(p);
      }
    }
    return [...distinct, ...remainder];
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final trending = _diverseImagesFirst(
        state.products.where((p) => p.isTrending).toList());
    final newArrivals = _diverseImagesFirst(
        state.products.where((p) => p.isNewArrival).toList());
    final steals = _diverseImagesFirst(state.products
        .where((p) => p.isFastShip48h || p.priceInr <= 1499)
        .toList());
    final madeForYou = state.products.where((p) => p.isForYou).toList();
    final featuredCreators = state.creators.where((c) => c.isFeatured).toList();
    final spotlightCreator =
        featuredCreators[_featuredCreatorIndex % featuredCreators.length];

    final width = MediaQuery.of(context).size.width;
    final isWide = width > 780;
    final hPad = isWide ? 40.0 : 20.0;

    return Container(
      decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Top Editorial Header Bar
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 6),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Flexible(child: VeyraBrandMark(compact: !isWide)),
                            if (isWide) ...[
                              const SizedBox(width: 24),
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 420),
                                    child: _SearchPill(
                                      hintText: state.tr('search_hint'),
                                      onTap: () => state.setTab(1),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 20),
                            ] else
                              const Spacer(),
                            GestureDetector(
                              onTap: state.toggleLanguage,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 7),
                                decoration: BoxDecoration(
                                  color: VeyraColors.surfaceOf(context)
                                      .withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(99),
                                  border:
                                      Border.all(color: VeyraColors.borderOf(context)),
                                ),
                                child: Text(
                                  state.language.code,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: VeyraColors.inkOf(context),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            GlassPillButton(
                              icon: Icons.storefront_outlined,
                              onTap: state.toggleRole,
                            ),
                            const SizedBox(width: 5),
                            GlassPillButton(
                              icon: Icons.shopping_bag_outlined,
                              badgeCount: state.bagCount,
                              onTap: () => showShoppingBagSheet(context),
                            ),
                            const SizedBox(width: 5),
                            GlassPillButton(
                              icon: Icons.notifications_none_rounded,
                              badgeCount: state.unreadNotificationsCount,
                              onTap: () => _openNotificationsSheet(state),
                            ),
                            const SizedBox(width: 5),
                            GestureDetector(
                              onTap: () => state.setTab(4),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: VeyraColors.inkOf(context),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  state.userName.isNotEmpty
                                      ? state.userName[0].toUpperCase()
                                      : 'V',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: VeyraColors.pageBgOf(context),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (!isWide) ...[
                          const SizedBox(height: 14),
                          _SearchPill(
                            hintText: state.tr('search_hint'),
                            onTap: () => state.setTab(1),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: VeyraColors.flashDealGradient,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.local_offer_rounded,
                                  size: 14, color: Colors.white),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'FLAT 10% OFF: GIVI10 • FREE SHIP ₹1,499+ • DRAG ANY CARD TO BAG',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                    color: Colors.white,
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
              ),
            ),
          ),

          // Hero Section: Editorial Typography + 3D Saturn Orbital Universe
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, isWide ? 24 : 18, hPad, 18),
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _HeroCopyBlock(
                                onExplore: () => state.setTab(1),
                                onStartCustom: () => _openStudio(),
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              flex: 6,
                              child: VeyraUniverseWidget(
                                scrollOffset: _scrollOffset,
                                onSelectCategory: (cat) =>
                                    state.openExploreWithCategory(cat),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeroCopyBlock(
                              onExplore: () => state.setTab(1),
                              onStartCustom: () => _openStudio(),
                            ),
                            const SizedBox(height: 14),
                            VeyraUniverseWidget(
                              scrollOffset: _scrollOffset,
                              onSelectCategory: (cat) =>
                                  state.openExploreWithCategory(cat),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),

          // Behind the Loom — Maker Stories Feed
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              state.tr('stories_title').toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.6,
                                color: VeyraColors.irisAccent,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => state.setTab(1),
                            child: Text(state.tr('craft_map_title')),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 104,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        scrollDirection: Axis.horizontal,
                        itemCount: VeyraData.makerStories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final st = VeyraData.makerStories[index];
                          final creator = state.creatorById(st.creatorId);
                          return GestureDetector(
                            onTap: () => _openMakerStory(st, state),
                            child: SizedBox(
                              width: 78,
                              child: Column(
                                children: [
                                  Container(
                                    width: 66,
                                    height: 66,
                                    padding: const EdgeInsets.all(2.5),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: VeyraColors.createAccentGradient,
                                    ),
                                    child: ClipOval(
                                      child: VeyraAssetImage(assetPath: st.imageAsset),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    creator.studioName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // Colorful Quick Category Ribbon
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: SizedBox(
                  height: 46,
                  child: ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    scrollDirection: Axis.horizontal,
                    itemCount: VeyraCategory.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = VeyraCategory.values[index];
                      return GestureDetector(
                        onTap: () => state.openExploreWithCategory(cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 9),
                          decoration: BoxDecoration(
                            color: VeyraColors.isDark(context)
                                ? cat.vividColor.withValues(alpha: 0.2)
                                : cat.accentColor,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: cat.vividColor.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(cat.icon, size: 15, color: cat.vividColor),
                              const SizedBox(width: 6),
                              Text(
                                cat.shortLabel,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: VeyraColors.inkOf(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // Flash Craft Steals (Real Shopping Deal Strip)
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          VeyraColors.roseberryPink.withValues(
                              alpha: VeyraColors.isDark(context) ? 0.26 : 0.12),
                          VeyraColors.jaipurCobalt.withValues(
                              alpha: VeyraColors.isDark(context) ? 0.24 : 0.10),
                          VeyraColors.saffronMarigold.withValues(
                              alpha: VeyraColors.isDark(context) ? 0.20 : 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: VeyraColors.roseberryPink.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: VeyraColors.roseberryPink,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.bolt_rounded,
                                              size: 12, color: Colors.white),
                                          SizedBox(width: 4),
                                          Text(
                                            'SEASONAL OFFERS',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Up to 28% off ready-to-ship crafts',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontSize: 13.5),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => state.openExploreWithCategory(
                                null,
                                query: 'under 999',
                              ),
                              style: TextButton.styleFrom(
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 6),
                              ),
                              child: const Text('Under ₹999 →',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 292,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: steals.take(8).length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final p = steals[index];
                              return ArchProductShowcase(
                                product: p,
                                creator: state.creatorById(p.creatorId),
                                width: 184,
                                onTap: () => _openProduct(p),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 28)),

          // Trending Custom Creations (Bento Grid)
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EditorialSectionHeader(
                      eyebrow: state.tr('trending_eyebrow'),
                      title: state.tr('trending_title'),
                      italicAccent: state.tr('trending_accent'),
                      actionLabel: state.tr('see_all'),
                      horizontalPadding: hPad,
                      onAction: () => state.setTab(1),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: _TrendingBentoGrid(
                        products: trending,
                        isWide: isWide,
                        onOpenProduct: _openProduct,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 52)),

          // Featured Independent Creators (Editorial Spotlight)
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EditorialSectionHeader(
                      eyebrow: state.tr('makers_eyebrow'),
                      title: state.tr('makers_title'),
                      italicAccent: state.tr('makers_accent'),
                      horizontalPadding: hPad,
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: _FeaturedCreatorSpotlight(
                        creator: spotlightCreator,
                        allFeatured: featuredCreators,
                        selectedIndex: _featuredCreatorIndex % featuredCreators.length,
                        isWide: isWide,
                        onSelectIndex: (idx) =>
                            setState(() => _featuredCreatorIndex = idx),
                        onVisitStorefront: () => _openCreator(spotlightCreator),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 52)),

          // New & Unique Products
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EditorialSectionHeader(
                      eyebrow: 'JUST LANDED',
                      title: 'New and',
                      italicAccent: 'unique',
                      actionLabel: 'Browse drops',
                      horizontalPadding: hPad,
                      onAction: () => state.setTab(1),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: _NewDropsGrid(
                        products: newArrivals.take(8).toList(),
                        isWide: isWide,
                        onOpenProduct: _openProduct,
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Savana-style Trend Edits Strip
                    EditorialSectionHeader(
                      eyebrow: 'SAVANA-STYLE TREND EDITS',
                      title: 'Curated',
                      italicAccent: 'craft drops',
                      actionLabel: 'Explore',
                      horizontalPadding: hPad,
                      onAction: () => state.setTab(1),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 136,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        scrollDirection: Axis.horizontal,
                        itemCount: VeyraData.trendCollections.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final tc = VeyraData.trendCollections[index];
                          final tcColor = tc.category?.vividColor ??
                              VeyraColors.irisAccent;
                          return GestureDetector(
                            onTap: () => state.openExploreWithCategory(
                              tc.category,
                              query: tc.query,
                              city: tc.city,
                            ),
                            child: Container(
                              width: 224,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    VeyraColors.surfaceOf(context),
                                    tcColor.withValues(
                                        alpha: VeyraColors.isDark(context)
                                            ? 0.22
                                            : 0.14),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: tcColor.withValues(alpha: 0.38),
                                ),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: SizedBox(
                                      width: 72,
                                      height: double.infinity,
                                      child: VeyraAssetImage(assetPath: tc.imageAsset),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          tc.tag,
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.2,
                                            color: VeyraColors.accentOf(context),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          tc.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(fontSize: 13),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          tc.subtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: VeyraColors.mutedInkOf(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Jaipur & All-India Pottery Showcase
                    EditorialSectionHeader(
                      eyebrow: 'JAIPUR BLUE POTTERY • MANIPUR LONGPI • KHURJA',
                      title: 'Pottery &',
                      italicAccent: 'earthen craft',
                      actionLabel: 'All pottery',
                      horizontalPadding: hPad,
                      onAction: () => state.openExploreWithCategory(
                        VeyraCategory.decor,
                        query: 'pottery',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 292,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.products
                            .where((p) => p.category == VeyraCategory.decor)
                            .length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final potteryList = state.products
                              .where((p) => p.category == VeyraCategory.decor)
                              .toList();
                          final p = potteryList[index];
                          final c = state.creatorById(p.creatorId);
                          return ArchProductShowcase(
                            product: p,
                            creator: c,
                            width: 184,
                            onTap: () => _openProduct(p),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Custom Food Shops & Wedding Packing Showcase
                    EditorialSectionHeader(
                      eyebrow: 'ACHAAR • CUSTOM CAKES • KHAKHRA • WEDDING PACKING',
                      title: 'Custom foods &',
                      italicAccent: 'shagun packing',
                      actionLabel: 'Browse foods',
                      horizontalPadding: hPad,
                      onAction: () => state.openExploreWithCategory(
                        VeyraCategory.foods,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 292,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.products
                            .where((p) =>
                                p.category == VeyraCategory.foods ||
                                p.category == VeyraCategory.packing)
                            .length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final foodAndPack = state.products
                              .where((p) =>
                                  p.category == VeyraCategory.foods ||
                                  p.category == VeyraCategory.packing)
                              .toList();
                          final p = foodAndPack[index];
                          return ArchProductShowcase(
                            product: p,
                            creator: state.creatorById(p.creatorId),
                            width: 184,
                            onTap: () => _openProduct(p),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Bulk, Wedding & Corporate Orders Promo Card
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              VeyraColors.emeraldJade.withValues(
                                  alpha: VeyraColors.isDark(context) ? 0.28 : 0.14),
                              VeyraColors.jaipurCobalt.withValues(
                                  alpha: VeyraColors.isDark(context) ? 0.22 : 0.10),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: VeyraColors.emeraldJade.withValues(alpha: 0.42),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: VeyraColors.emeraldJade,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.inventory_2_outlined,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'BULK • WEDDING • CORPORATE ORDERS',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                      color: VeyraColors.emeraldJade,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Order 10 to 500+ pcs & save up to 28%',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontSize: 14.5),
                                  ),
                                  Text(
                                    'Shagun favors, custom achaar/khakhra tins, pottery & hampers with brand or couple monograms.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontSize: 12),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      FilledButton(
                                        onPressed: () =>
                                            state.openExploreWithCategory(
                                          null,
                                          query: 'bulk',
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              VeyraColors.emeraldJade,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 8),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                        ),
                                        child: const Text('Explore Bulk Makers',
                                            style: TextStyle(fontSize: 12)),
                                      ),
                                      OutlinedButton(
                                        onPressed: () => _openStudio(),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              VeyraColors.inkOf(context),
                                          side: BorderSide(
                                              color:
                                                  VeyraColors.borderOf(context)),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 8),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(99),
                                          ),
                                        ),
                                        child: const Text('Start Bulk Brief →',
                                            style: TextStyle(fontSize: 12)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Rainbow VIBGYOR Fashion, Ceramics & Accessories Showcase
                    EditorialSectionHeader(
                      eyebrow: '7 RAINBOW SHADES • SHAWLS • KURTIS • JUTTIS • HAIR PINS',
                      title: 'Rainbow Studio',
                      italicAccent: 'crafts & wear',
                      actionLabel: 'View all',
                      horizontalPadding: hPad,
                      onAction: () => state.openExploreWithCategory(
                        null,
                        query: 'rainbow',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 292,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.products
                            .where((p) => const {
                                  'p_shawl_1',
                                  'p_kurti_1',
                                  'p_shoe_1',
                                  'p_hairpin_1',
                                  'p_ceramic_rainbow',
                                  'p_bluepot_1',
                                }.contains(p.id))
                            .length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final rainbowPicks = state.products
                              .where((p) => const {
                                    'p_shawl_1',
                                    'p_kurti_1',
                                    'p_shoe_1',
                                    'p_hairpin_1',
                                    'p_ceramic_rainbow',
                                    'p_bluepot_1',
                                  }.contains(p.id))
                              .toList();
                          final p = rainbowPicks[index];
                          return ArchProductShowcase(
                            product: p,
                            creator: state.creatorById(p.creatorId),
                            width: 184,
                            onTap: () => _openProduct(p),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Shop the Look Bundles
                    EditorialSectionHeader(
                      eyebrow: 'BUNDLE & SAVE UP TO 15%',
                      title: 'Shop the',
                      italicAccent: 'artisan look',
                      horizontalPadding: hPad,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 158,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        scrollDirection: Axis.horizontal,
                        itemCount: VeyraData.lookbookBundles.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final lb = VeyraData.lookbookBundles[index];
                          return Container(
                            width: 296,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: VeyraColors.surfaceOf(context),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: VeyraColors.borderOf(context),
                              ),
                              boxShadow: VeyraShadows.softFloat,
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: SizedBox(
                                    width: 88,
                                    height: double.infinity,
                                    child: VeyraAssetImage(assetPath: lb.heroAsset),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${lb.discountPercent}% BUNDLE OFF',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: VeyraColors.accentOf(context),
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        lb.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(fontSize: 13.5),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        lb.vibe,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: VeyraColors.mutedInkOf(context),
                                        ),
                                      ),
                                      const Spacer(),
                                      FilledButton.tonal(
                                        onPressed: () {
                                          for (final pid in lb.productIds) {
                                            final match = state.products
                                                .where((p) => p.id == pid)
                                                .toList();
                                            if (match.isNotEmpty) {
                                              final prod = match.first;
                                              state.addToBag(
                                                product: prod,
                                                selectedSize: prod.availableSizes.first,
                                                selectedColor: prod.availableColors.first,
                                                customNote: 'From ${lb.title}',
                                              );
                                            }
                                          }
                                          showShoppingBagSheet(context);
                                        },
                                        style: FilledButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          backgroundColor:
                                              VeyraColors.softSurfaceOf(context),
                                        ),
                                        child: const Text('Add Look to Bag',
                                            style: TextStyle(fontSize: 11.5)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 36),
                    EditorialSectionHeader(
                      eyebrow: 'CRAFT HOUSES & BRANDS',
                      title: 'All verified',
                      italicAccent: 'brand pages',
                      actionLabel: 'Compare',
                      horizontalPadding: hPad,
                      onAction: () => state.setTab(1),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 174,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        scrollDirection: Axis.horizontal,
                        itemCount: state.creators.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final brand = state.creators[index];
                          final count = state.productsByCreator(brand.id).length;
                          return GestureDetector(
                            onTap: () => _openCreator(brand),
                            child: Container(
                              width: 248,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: VeyraColors.surfaceOf(context),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: VeyraColors.borderOf(context),
                                ),
                                boxShadow: VeyraShadows.softFloat,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundImage: AssetImage(brand.avatarAsset),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              brand.studioName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(fontSize: 14),
                                            ),
                                            Text(
                                              '${brand.cityShort} • ${brand.foundedYear}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: VeyraColors.mutedInkOf(context),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    brand.craftType,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontSize: 12),
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Text(
                                        'From ₹${brand.priceFromInr} • $count pcs',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: VeyraColors.inkOf(context),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '★ ${brand.rating}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: VeyraColors.accentOf(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 52)),

          // Made Just for You (Split Editorial Personalization Studio Card)
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad),
                  child: _MadeJustForYouShowcase(
                    products: madeForYou.where((p) => p.id == 'p7' || p.id == 'p8').isNotEmpty
                        ? madeForYou.where((p) => p.id == 'p7' || p.id == 'p8').toList()
                        : madeForYou.take(2).toList(),
                    isWide: isWide,
                    onOpenStudio: () => _openStudio(),
                    onOpenProduct: _openProduct,
                  ),
                ),
              ),
            ),
          ),

          // Editorial Footer
          const SliverToBoxAdapter(
            child: VeyraEditorialFooter(),
          ),
        ],
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap, required this.hintText});

  final VoidCallback onTap;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: VeyraColors.surfaceOf(context).withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: VeyraColors.borderOf(context)),
              boxShadow: VeyraShadows.softFloat,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 17,
                  color: VeyraColors.mutedInkOf(context),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hintText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: VeyraColors.mutedInkOf(context),
                          fontSize: 13,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopyBlock extends StatelessWidget {
  const _HeroCopyBlock({
    required this.onExplore,
    required this.onStartCustom,
  });

  final VoidCallback onExplore;
  final VoidCallback onStartCustom;

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final headlineStyle = GoogleFonts.cormorantGaramond(
      fontSize: 54,
      fontWeight: FontWeight.w600,
      height: 0.96,
      letterSpacing: -1.1,
      color: VeyraColors.inkOf(context),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          state.tr('hero_eyebrow'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.9,
            color: VeyraColors.mutedInkOf(context),
          ),
        ),
        const SizedBox(height: 16),
        RichText(
          text: TextSpan(
            style: headlineStyle,
            children: [
              TextSpan(text: state.tr('hero_title_1')),
              TextSpan(
                text: state.tr('hero_title_accent'),
                style: headlineStyle.copyWith(
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  color: VeyraColors.accentOf(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          state.tr('hero_subtitle'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: VeyraColors.secondaryInkOf(context),
                fontSize: 15.5,
              ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 14,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              onPressed: onExplore,
              style: FilledButton.styleFrom(
                backgroundColor: VeyraColors.inkOf(context),
                foregroundColor: VeyraColors.pageBgOf(context),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.tr('explore'),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 17),
                ],
              ),
            ),
            TextButton(
              onPressed: onStartCustom,
              style: TextButton.styleFrom(
                foregroundColor: VeyraColors.inkOf(context),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Text(
                state.tr('start_custom'),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            SizedBox(
              width: 66,
              height: 28,
              child: Stack(
                children: [
                  for (var i = 0; i < 3; i++)
                    Positioned(
                      left: i * 18.0,
                      child: Container(
                        width: 28,
                        height: 28,
                        padding: const EdgeInsets.all(1.5),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: ClipOval(
                          child: VeyraAssetImage(
                            assetPath: VeyraData.creators[i].avatarAsset,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    height: 1.35,
                    color: VeyraColors.inkMuted,
                  ),
                  children: const [
                    TextSpan(text: 'Made to order by '),
                    TextSpan(
                      text: 'independent creators',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: VeyraColors.inkPrimary,
                      ),
                    ),
                    TextSpan(text: ' in Jaipur, Kochi, Goa and Bengaluru.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrendingBentoGrid extends StatelessWidget {
  const _TrendingBentoGrid({
    required this.products,
    required this.isWide,
    required this.onOpenProduct,
  });

  final List<VeyraProduct> products;
  final bool isWide;
  final ValueChanged<VeyraProduct> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final heroProduct = products.first;
    final gridProducts = products.skip(1).take(4).toList();

    if (isWide && gridProducts.length >= 4) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: _FeaturedBentoCard(
                product: heroProduct,
                creator: VeyraData.creatorById(heroProduct.creatorId),
                onTap: () => onOpenProduct(heroProduct),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 6,
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CompactBentoProductCard(
                          product: gridProducts[0],
                          onTap: () => onOpenProduct(gridProducts[0]),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _CompactBentoProductCard(
                          product: gridProducts[1],
                          onTap: () => onOpenProduct(gridProducts[1]),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CompactBentoProductCard(
                          product: gridProducts[2],
                          onTap: () => onOpenProduct(gridProducts[2]),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: _CompactBentoProductCard(
                          product: gridProducts[3],
                          onTap: () => onOpenProduct(gridProducts[3]),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 320,
          child: _FeaturedBentoCard(
            product: heroProduct,
            creator: VeyraData.creatorById(heroProduct.creatorId),
            onTap: () => onOpenProduct(heroProduct),
          ),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: gridProducts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 14,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) {
            final p = gridProducts[index];
            return _CompactBentoProductCard(
              product: p,
              onTap: () => onOpenProduct(p),
            );
          },
        ),
      ],
    );
  }
}

class _FeaturedBentoCard extends StatelessWidget {
  const _FeaturedBentoCard({
    required this.product,
    required this.creator,
    required this.onTap,
  });

  final VeyraProduct product;
  final Creator creator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 420),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: VeyraShadows.softFloat,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              VeyraAssetImage(assetPath: product.imageAssets.first),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ClipRRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.78),
                            Colors.white.withValues(alpha: 0.94),
                          ],
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  product.badgeText ?? 'NO. 01 THIS WEEK',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.5,
                                    color: VeyraColors.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.title,
                                  style: GoogleFonts.cormorantGaramond(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w600,
                                    height: 1.08,
                                    color: VeyraColors.inkPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${creator.studioName} · ${product.subtitle}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontSize: 12,
                                        color: VeyraColors.inkSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '₹${product.priceInr}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: VeyraColors.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactBentoProductCard extends StatelessWidget {
  const _CompactBentoProductCard({
    required this.product,
    required this.onTap,
  });

  final VeyraProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final creator = VeyraData.creatorById(product.creatorId);
    final isWishlisted = state.isWishlisted(product.id);
    final catColor = product.primaryVisualColor;

    final card = GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.06,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: catColor.withValues(alpha: 0.45),
                      width: 1.6,
                    ),
                    boxShadow: VeyraShadows.softFloat,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: VeyraAssetImage(assetPath: product.imageAssets.first),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: catColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${product.discountPercent}% OFF',
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (product.badgeText != null)
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        product.badgeText!,
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: VeyraColors.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: GestureDetector(
                    onTap: () {
                      state.addToBag(
                        product: product,
                        selectedSize: product.availableSizes.first,
                        selectedColor: product.availableColors.first,
                      );
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: catColor,
                            content: Text(
                              'Added "${product.title}" to Bag',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '+ Bag',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: catColor,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 7,
                  right: 7,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Draggable<VeyraProduct>(
                        data: product,
                        onDragStarted: () => state.setDraggingProduct(product),
                        onDragEnd: (_) => state.setDraggingProduct(null),
                        onDraggableCanceled: (_, _) =>
                            state.setDraggingProduct(null),
                        feedback: Material(
                          color: Colors.transparent,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: catColor,
                              borderRadius: BorderRadius.circular(99),
                              boxShadow: VeyraShadows.pillGlow,
                            ),
                            child: Text(
                              'Drop ${product.title.split(' ').first} → Bag',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        child: Container(
                          width: 26,
                          height: 26,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: VeyraColors.inkPrimary.withValues(alpha: 0.84),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.drag_indicator_rounded,
                              size: 13, color: Colors.white),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => state.toggleWishlist(product.id),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 14,
                            color: isWishlisted
                                ? VeyraColors.roseberryPink
                                : VeyraColors.inkPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontSize: 13),
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '₹${product.priceInr}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: VeyraColors.inkOf(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${creator.studioName} · ★ ${product.rating}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 11,
                        color: VeyraColors.mutedInkOf(context),
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return LongPressDraggable<VeyraProduct>(
      data: product,
      onDragStarted: () => state.setDraggingProduct(product),
      onDragEnd: (_) => state.setDraggingProduct(null),
      onDraggableCanceled: (_, _) => state.setDraggingProduct(null),
      feedback: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: catColor,
            borderRadius: BorderRadius.circular(99),
            boxShadow: VeyraShadows.pillGlow,
          ),
          child: Text(
            'Drop into Bag • ₹${product.priceInr}',
            style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      child: card,
    );
  }
}

class _FeaturedCreatorSpotlight extends StatelessWidget {
  const _FeaturedCreatorSpotlight({
    required this.creator,
    required this.allFeatured,
    required this.selectedIndex,
    required this.isWide,
    required this.onSelectIndex,
    required this.onVisitStorefront,
  });

  final Creator creator;
  final List<Creator> allFeatured;
  final int selectedIndex;
  final bool isWide;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onVisitStorefront;

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final isFollowing = state.isFollowing(creator.id);
    final piecesCount = VeyraData.productsByCreator(creator.id).length;

    final imageCircle = Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: isWide ? 330 : 250,
            height: isWide ? 330 : 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: VeyraShadows.softFloat,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: ClipOval(
              child: VeyraAssetImage(assetPath: creator.coverAsset),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 10,
            child: Container(
              width: isWide ? 82 : 68,
              height: isWide ? 82 : 68,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: VeyraShadows.softFloat,
              ),
              child: ClipOval(
                child: VeyraAssetImage(assetPath: creator.avatarAsset),
              ),
            ),
          ),
        ],
      ),
    );

    final copyBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${creator.cityShort.toUpperCase()} · ${creator.tagline.toUpperCase()}',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: VeyraColors.mutedInkOf(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          creator.studioName,
          style: GoogleFonts.cormorantGaramond(
            fontSize: isWide ? 44 : 36,
            fontWeight: FontWeight.w600,
            height: 1.02,
            color: VeyraColors.inkOf(context),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          creator.bio,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: VeyraColors.secondaryInkOf(context),
              ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 24,
          runSpacing: 10,
          children: [
            _SpotlightStat(value: '${creator.rating}', label: 'RATING'),
            _SpotlightStat(
              value: formatCompactCount(creator.completedOrders),
              label: 'ORDERS MADE',
            ),
            _SpotlightStat(value: '$piecesCount', label: 'PIECES'),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton(
              onPressed: onVisitStorefront,
              style: FilledButton.styleFrom(
                backgroundColor: VeyraColors.inkOf(context),
                foregroundColor: VeyraColors.pageBgOf(context),
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Visit storefront', style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
            OutlinedButton(
              onPressed: () => state.toggleFollow(creator.id),
              style: OutlinedButton.styleFrom(
                foregroundColor: isFollowing
                    ? VeyraColors.pageBgOf(context)
                    : VeyraColors.inkOf(context),
                backgroundColor: isFollowing
                    ? VeyraColors.inkOf(context)
                    : VeyraColors.surfaceOf(context).withValues(alpha: 0.8),
                side: BorderSide(color: VeyraColors.borderOf(context)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Text(
                isFollowing ? 'Following ✓' : '+ Follow',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );

    return Column(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: KeyedSubtree(
            key: ValueKey(creator.id),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 5, child: imageCircle),
                      const SizedBox(width: 36),
                      Expanded(flex: 6, child: copyBlock),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      imageCircle,
                      const SizedBox(height: 22),
                      copyBlock,
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 24),
        // Creator Switcher Pills (Studio Aarohi, Loop & Lilac, Tiny Orbit, Kiln & Poem)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(allFeatured.length, (i) {
              final c = allFeatured[i];
              final selected = i == selectedIndex;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => onSelectIndex(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? VeyraColors.inkOf(context)
                          : VeyraColors.surfaceOf(context).withValues(alpha: 0.88),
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
                        ClipOval(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: VeyraAssetImage(assetPath: c.avatarAsset),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          c.studioName,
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
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _SpotlightStat extends StatelessWidget {
  const _SpotlightStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 30,
            fontWeight: FontWeight.w600,
            height: 1.0,
            color: VeyraColors.inkOf(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
            color: VeyraColors.mutedInkOf(context),
          ),
        ),
      ],
    );
  }
}

class _NewDropsGrid extends StatelessWidget {
  const _NewDropsGrid({
    required this.products,
    required this.isWide,
    required this.onOpenProduct,
  });

  final List<VeyraProduct> products;
  final bool isWide;
  final ValueChanged<VeyraProduct> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    if (isWide) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 20,
          crossAxisSpacing: 18,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (context, index) {
          return _CompactBentoProductCard(
            product: products[index],
            onTap: () => onOpenProduct(products[index]),
          );
        },
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 14,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        return _CompactBentoProductCard(
          product: products[index],
          onTap: () => onOpenProduct(products[index]),
        );
      },
    );
  }
}

class _MadeJustForYouShowcase extends StatelessWidget {
  const _MadeJustForYouShowcase({
    required this.products,
    required this.isWide,
    required this.onOpenStudio,
    required this.onOpenProduct,
  });

  final List<VeyraProduct> products;
  final bool isWide;
  final VoidCallback onOpenStudio;
  final ValueChanged<VeyraProduct> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final leftCopy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PICKED AROUND YOU',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.8,
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: 10),
        RichText(
          text: TextSpan(
            style: GoogleFonts.cormorantGaramond(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              height: 0.98,
              color: Colors.white,
            ),
            children: [
              const TextSpan(text: 'Made Just\n'),
              TextSpan(
                text: 'for You.',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 40,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  color: VeyraColors.lightViolet,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Pieces that are easiest to make personal — add a name, a photo or a colour story and a creator takes it from there.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 13.5,
              ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            FilledButton(
              onPressed: onOpenStudio,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: VeyraColors.inkPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Open the studio', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
            const SizedBox(width: 14),
            ClipOval(
              child: SizedBox(
                width: 48,
                height: 48,
                child: VeyraAssetImage(assetPath: 'assets/images/gift_hamper.jpg'),
              ),
            ),
          ],
        ),
      ],
    );

    final rightCards = Column(
      children: products
          .map(
            (p) => GestureDetector(
              onTap: () => onOpenProduct(p),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VeyraColors.surfaceOf(context).withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: VeyraAssetImage(assetPath: p.imageAssets.first),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 13.5),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontSize: 11.5,
                                  color: VeyraColors.mutedInkOf(context),
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '₹${p.priceInr}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: VeyraColors.inkOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );

    return Container(
      padding: EdgeInsets.all(isWide ? 36 : 22),
      decoration: BoxDecoration(
        gradient: VeyraColors.madeForYouDarkWash,
        borderRadius: BorderRadius.circular(32),
        boxShadow: VeyraShadows.softFloat,
      ),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: leftCopy),
                const SizedBox(width: 32),
                Expanded(flex: 5, child: rightCards),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftCopy,
                const SizedBox(height: 22),
                rightCards,
              ],
            ),
    );
  }
}
