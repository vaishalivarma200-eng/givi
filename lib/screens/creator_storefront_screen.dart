import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';
import 'customization_studio_screen.dart';
import 'product_detail_screen.dart';

class CreatorStorefrontScreen extends StatefulWidget {
  const CreatorStorefrontScreen({super.key, required this.creator});

  final Creator creator;

  @override
  State<CreatorStorefrontScreen> createState() => _CreatorStorefrontScreenState();
}

class _CreatorStorefrontScreenState extends State<CreatorStorefrontScreen> {
  VeyraCategory? _selectedCategory;

  void _openDocumentaryModal(BuildContext context, Creator creator) {
    final doc = creator.documentary;
    if (doc == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        var isPlaying = true;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
              decoration: const BoxDecoration(
                color: VeyraColors.pearlWhite,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                            doc.title,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    Text(
                      '${creator.studioName} • ${doc.durationLabel} • ${creator.cityShort}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: VeyraColors.irisAccent),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => setModalState(() => isPlaying = !isPlaying),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          height: 210,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              VeyraAssetImage(assetPath: doc.thumbnailAsset),
                              Container(
                                color: Colors.black.withValues(alpha: 0.30),
                              ),
                              Center(
                                child: Container(
                                  width: 62,
                                  height: 62,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 32,
                                    color: VeyraColors.inkPrimary,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 14,
                                right: 14,
                                bottom: 12,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isPlaying
                                          ? 'Playing documentary preview • ${doc.durationLabel}'
                                          : 'Paused • Tap to resume',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: isPlaying ? 0.42 : 0.42,
                                        minHeight: 4,
                                        backgroundColor: Colors.white30,
                                        valueColor: const AlwaysStoppedAnimation(
                                          VeyraColors.lightViolet,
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
                    const SizedBox(height: 12),
                    Text(doc.videoSummary, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 16),
                    Text('Making Process Chapters',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 10),
                    ...doc.steps.map(
                      (s) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: VeyraColors.softMist,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                color: VeyraColors.irisAccent,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${s.stepNumber}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          s.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5),
                                        ),
                                      ),
                                      Text(
                                        s.durationNote,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: VeyraColors.irisAccent,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(s.detail,
                                      style: Theme.of(context).textTheme.bodyMedium),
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final creator = state.creatorById(widget.creator.id);
    final isFollowing = state.isFollowing(creator.id);
    final isCompared = state.isCompared(creator.id);
    final followerCount = state.followerCountFor(creator);

    final allCreatorProducts = state.productsByCreator(creator.id);
    final visibleProducts = _selectedCategory == null
        ? allCreatorProducts
        : allCreatorProducts.where((p) => p.category == _selectedCategory).toList();
    final allReviews = state.reviewsForCreator(creator.id);

    final width = MediaQuery.of(context).size.width;
    final isWide = width > 780;
    final hPad = isWide ? 40.0 : 20.0;

    return Scaffold(
      backgroundColor: VeyraColors.pageBgOf(context),
      body: Container(
        decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Clean Editorial Top Bar
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 10),
                      child: Row(
                        children: [
                          GlassPillButton(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 8),
                          const Expanded(child: VeyraBrandMark(compact: true)),
                          OutlinedButton.icon(
                            onPressed: () => state.toggleCompareCreator(creator.id),
                            icon: Icon(
                              isCompared ? Icons.check_rounded : Icons.compare_arrows_rounded,
                              size: 14,
                            ),
                            label: Text(
                              isCompared ? 'Added' : 'Compare',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isCompared
                                  ? Colors.white
                                  : VeyraColors.inkPrimary,
                              backgroundColor: isCompared
                                  ? VeyraColors.inkPrimary
                                  : Colors.white.withValues(alpha: 0.9),
                              side: const BorderSide(color: VeyraColors.borderSoft),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 7),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GlassPillButton(
                            icon: Icons.auto_awesome_rounded,
                            onTap: () {
                              if (allCreatorProducts.isEmpty) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CustomizationStudioScreen(
                                    initialProduct: allCreatorProducts.first,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Rounded Cover Banner + Overlapping Circular Avatar
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: isWide ? 260 : 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: VeyraShadows.softFloat,
                          ),
                          child: VeyraAssetImage(
                            assetPath: creator.coverAsset,
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        Positioned(
                          left: 24,
                          bottom: -44,
                          child: Container(
                            width: 96,
                            height: 96,
                            padding: const EdgeInsets.all(4),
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
                  ),
                ),
              ),
            ),

            // Studio Identity, Verification, Stats & Actions
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 58, hPad, 20),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 6,
                                child: _buildIdentityColumn(context, creator),
                              ),
                              const SizedBox(width: 40),
                              Expanded(
                                flex: 5,
                                child: _buildStatsAndActions(
                                  context,
                                  creator,
                                  followerCount,
                                  isFollowing,
                                  state,
                                  allCreatorProducts,
                                  alignEnd: true,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildIdentityColumn(context, creator),
                              const SizedBox(height: 20),
                              _buildStatsAndActions(
                                context,
                                creator,
                                followerCount,
                                isFollowing,
                                state,
                                allCreatorProducts,
                                alignEnd: false,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),

            // Trust & Making Documentary Section
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 6, hPad, 16),
                    child: _buildDocumentarySection(context, creator),
                  ),
                ),
              ),
            ),

            // Brand Heritage, Materials & Customization Spec Sheet
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 20),
                    child: _buildBrandHeritageCard(
                      context,
                      creator,
                      allCreatorProducts,
                      isWide,
                    ),
                  ),
                ),
              ),
            ),

            if (creator.foodCompliance != null)
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 20),
                      child: FoodSafetyComplianceCard(
                        info: creator.foodCompliance!,
                      ),
                    ),
                  ),
                ),
              ),

            // Gallery Section Header + Filter Pills
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      EditorialSectionHeader(
                        eyebrow: 'THE GALLERY',
                        title: '${visibleProducts.length} pieces,',
                        italicAccent: 'all made to order',
                        horizontalPadding: hPad,
                      ),
                      if (creator.specialties.length > 1) ...[
                        const SizedBox(height: 14),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: Wrap(
                            spacing: 8,
                            children: [
                              FilterChip(
                                label: const Text('All'),
                                selected: _selectedCategory == null,
                                onSelected: (_) => setState(() => _selectedCategory = null),
                                selectedColor: VeyraColors.softLavender,
                                backgroundColor: Colors.white,
                                side: const BorderSide(color: VeyraColors.borderSoft),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                              ...creator.specialties.map(
                                (cat) => FilterChip(
                                  label: Text(cat.shortLabel),
                                  selected: _selectedCategory == cat,
                                  onSelected: (_) => setState(() => _selectedCategory =
                                      _selectedCategory == cat ? null : cat),
                                  selectedColor: VeyraColors.softLavender,
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(color: VeyraColors.borderSoft),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
            ),

            // Gallery Product Grid
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: visibleProducts.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isWide ? 3 : 2,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) {
                        final product = visibleProducts[index];
                        return _StorefrontProductTile(
                          product: product,
                          creator: creator,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(product: product),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // Kind Words (Verified Customer Reviews)
            if (allReviews.isNotEmpty)
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 44, hPad, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kind words',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              color: VeyraColors.inkOf(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Verified reviews from delivered custom orders only.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: VeyraColors.mutedInkOf(context)),
                          ),
                          const SizedBox(height: 16),
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (var i = 0; i < allReviews.take(3).length; i++) ...[
                                  Expanded(
                                    child: _KindWordCard(review: allReviews[i]),
                                  ),
                                  if (i < allReviews.take(3).length - 1)
                                    const SizedBox(width: 16),
                                ],
                              ],
                            )
                          else
                            Column(
                              children: allReviews
                                  .map(
                                    (r) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: _KindWordCard(review: r),
                                    ),
                                  )
                                  .toList(),
                            ),
                        ],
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
      ),
    );
  }

  Widget _buildBrandHeritageCard(
    BuildContext context,
    Creator creator,
    List<VeyraProduct> products,
    bool isWide,
  ) {
    final allPrompts = products.expand((p) => p.customPrompts).toSet().take(4).toList();
    return Container(
      padding: const EdgeInsets.all(20),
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
            children: [
              Expanded(
                child: Text(
                  'BRAND HOUSE PROFILE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: VeyraColors.accentOf(context),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  creator.foundedYear,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: VeyraColors.mutedInkOf(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _HeritageColumn(
                    icon: Icons.texture_rounded,
                    title: 'Signature Materials',
                    body: creator.materialsSummary,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _HeritageColumn(
                    icon: Icons.verified_outlined,
                    title: 'Co-Creation Promise',
                    body: creator.signaturePromise,
                  ),
                ),
              ],
            )
          else ...[
            _HeritageColumn(
              icon: Icons.texture_rounded,
              title: 'Signature Materials',
              body: creator.materialsSummary,
            ),
            const SizedBox(height: 12),
            _HeritageColumn(
              icon: Icons.verified_outlined,
              title: 'Co-Creation Promise',
              body: creator.signaturePromise,
            ),
          ],
          if (allPrompts.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'What You Can Customize Here',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allPrompts
                  .map(
                    (prompt) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: VeyraColors.softSurfaceOf(context),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        prompt,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: VeyraColors.inkOf(context),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDocumentarySection(BuildContext context, Creator creator) {
    final doc = creator.documentary;
    if (doc == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: VeyraColors.softSurfaceOf(context),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: VeyraColors.borderOf(context)),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: VeyraColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.videocam_off_outlined,
                  color: VeyraColors.accentOf(context)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Documentary coming soon',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Our local craft team is scheduling a studio making shoot in ${creator.cityShort}. Verification proof is already active.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: VeyraColors.softWashOf(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: VeyraColors.borderOf(context), width: 1.5),
        boxShadow: VeyraShadows.softFloat,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => _openDocumentaryModal(context, creator),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: SizedBox(
                        width: 112,
                        height: 82,
                        child: VeyraAssetImage(assetPath: doc.thumbnailAsset),
                      ),
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: VeyraColors.inkPrimary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MAKING DOCUMENTARY • ${doc.durationLabel.toUpperCase()}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        color: VeyraColors.irisAccent,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      doc.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      doc.videoSummary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: () => _openDocumentaryModal(context, creator),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: VeyraColors.inkPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                child: const Text('Watch'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: doc.steps
                  .map(
                    (step) => Container(
                      width: 190,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Step ${step.stepNumber} • ${step.durationNote}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: VeyraColors.irisAccent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            step.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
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
  }

  Widget _buildIdentityColumn(BuildContext context, Creator creator) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            VerificationBadgePill(level: creator.verificationLevel),
            DocumentaryBadgePill(hasDocumentary: creator.hasDocumentary),
            if (creator.foodCompliance != null)
              FssaiVerifiedBadge(info: creator.foodCompliance!),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${creator.location} · by ${creator.name} · ${creator.instagramHandle}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: VeyraColors.mutedInkOf(context),
                fontSize: 12.5,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          creator.studioName,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 44,
            fontWeight: FontWeight.w600,
            height: 1.02,
            color: VeyraColors.inkOf(context),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          creator.tagline,
          style: GoogleFonts.cormorantGaramond(
            fontSize: 20,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
            color: VeyraColors.accentOf(context),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          creator.bio,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _InfoMetaChip(icon: Icons.groups_outlined, label: creator.teamSummary),
            _InfoMetaChip(
              icon: Icons.payments_outlined,
              label: 'From ₹${creator.priceFromInr}',
            ),
            _InfoMetaChip(
              icon: Icons.schedule_rounded,
              label: creator.deliveryWindowLabel,
            ),
            if (creator.supportsBulkOrders)
              const _InfoMetaChip(
                  icon: Icons.celebration_outlined, label: 'Bulk / Wedding Ready'),
            if (creator.supportsSwatchSample)
              const _InfoMetaChip(
                  icon: Icons.palette_outlined, label: 'Swatch Sample Available'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsAndActions(
    BuildContext context,
    Creator creator,
    int followerCount,
    bool isFollowing,
    VeyraAppState state,
    List<VeyraProduct> allCreatorProducts, {
    required bool alignEnd,
  }) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 22,
          runSpacing: 10,
          alignment: alignEnd ? WrapAlignment.end : WrapAlignment.start,
          children: [
            _StorefrontStat(
              value: formatCompactCount(followerCount),
              label: 'FOLLOWERS',
            ),
            _StorefrontStat(
              value: formatCompactCount(creator.completedOrders),
              label: 'ORDERS MADE',
            ),
            _StorefrontStat(
              value: '${creator.rating}',
              label: 'RATING (${creator.reviewCount})',
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: creator.acceptsCustomOrders
                    ? const Color(0xFF4BB57D)
                    : VeyraColors.inkMuted,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                creator.acceptsCustomOrders
                    ? 'Open for custom orders · ${creator.monthlyCapacity} slots/mo'
                    : 'Commission queue currently full',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5,
                      color: VeyraColors.inkSecondary,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton(
              onPressed: () => state.toggleFollow(creator.id),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    isFollowing ? Colors.white : VeyraColors.inkPrimary,
                backgroundColor: isFollowing
                    ? VeyraColors.inkPrimary
                    : Colors.white.withValues(alpha: 0.9),
                side: const BorderSide(color: VeyraColors.borderSoft),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              child: Text(
                isFollowing ? 'Following ✓' : '+ Follow',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (allCreatorProducts.isNotEmpty)
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CustomizationStudioScreen(
                      initialProduct: allCreatorProducts.first,
                    ),
                  ),
                ),
                icon: const Icon(Icons.auto_awesome_rounded, size: 15),
                label: const Text('Request a custom piece'),
                style: FilledButton.styleFrom(
                  backgroundColor: VeyraColors.inkPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _HeritageColumn extends StatelessWidget {
  const _HeritageColumn({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: VeyraColors.accentOf(context)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              const SizedBox(height: 2),
              Text(body, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoMetaChip extends StatelessWidget {
  const _InfoMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: VeyraColors.surfaceOf(context).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: VeyraColors.borderOf(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: VeyraColors.accentOf(context)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: VeyraColors.secondaryInkOf(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StorefrontStat extends StatelessWidget {
  const _StorefrontStat({required this.value, required this.label});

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
        const SizedBox(height: 3),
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

class _StorefrontProductTile extends StatelessWidget {
  const _StorefrontProductTile({
    required this.product,
    required this.creator,
    required this.onTap,
  });

  final VeyraProduct product;
  final Creator creator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final isWishlisted = state.isWishlisted(product.id);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: VeyraShadows.softFloat,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: VeyraAssetImage(assetPath: product.imageAssets.first),
                  ),
                ),
                if (product.badgeText != null)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        product.badgeText!,
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: VeyraColors.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () => state.toggleWishlist(product.id),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isWishlisted
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 16,
                        color:
                            isWishlisted ? VeyraColors.rosePetal : VeyraColors.inkPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  product.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13.5),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '₹${product.priceInr}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: VeyraColors.inkOf(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${creator.studioName} · ★ ${product.rating}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 11.5,
                  color: VeyraColors.mutedInkOf(context),
                ),
          ),
        ],
      ),
    );
  }
}

class _KindWordCard extends StatelessWidget {
  const _KindWordCard({required this.review});

  final ProductReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: VeyraColors.surfaceOf(context).withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: VeyraColors.borderOf(context)),
        boxShadow: VeyraShadows.softFloat,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ...List.generate(
                5,
                (_) => Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: VeyraColors.accentOf(context),
                  ),
                ),
              ),
              const Spacer(),
              if (review.isVerifiedPurchase)
                const Text(
                  'Verified Purchase',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF277B4F),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (review.photoAsset != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 88,
                width: double.infinity,
                child: VeyraAssetImage(assetPath: review.photoAsset!),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            review.comment,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 18,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
              height: 1.32,
              color: VeyraColors.inkOf(context),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            review.authorName,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: VeyraColors.mutedInkOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
