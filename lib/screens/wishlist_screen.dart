import 'package:material_ui/material_ui.dart';
import '../data/veyra_data.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import '../widgets/editorial_components.dart';
import 'customization_studio_screen.dart';
import 'product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final items = state.wishlistedProducts;

    return Container(
      decoration: BoxDecoration(gradient: VeyraColors.pageGradientOf(context)),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SAVED MOODBOARD',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 1.6,
                            color: VeyraColors.irisAccent,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your Curated Wishlist',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: VeyraColors.softLavender,
                          ),
                          child: const Icon(Icons.favorite_border_rounded,
                              size: 32, color: VeyraColors.irisAccent),
                        ),
                        const SizedBox(height: 14),
                        Text('Nothing saved yet',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(
                          'Tap the heart on any handmade piece to build your custom moodboard.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => state.setTab(1),
                          style: FilledButton.styleFrom(
                            backgroundColor: VeyraColors.inkPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          child: const Text('Explore Marketplace'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final product = items[index];
                    final creator = VeyraData.creatorById(product.creatorId);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: VeyraColors.surfaceOf(context),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: VeyraColors.borderOf(context)),
                        boxShadow: VeyraShadows.softFloat,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProductDetailScreen(product: product),
                              ),
                            ),
                            child: SizedBox(
                              width: 94,
                              height: 108,
                              child: VeyraAssetImage(
                                assetPath: product.imageAssets.first,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  creator.studioName,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: VeyraColors.irisAccent,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  product.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '₹${product.priceInr} • ${product.deliveryDays}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Flexible(
                                      child: FilledButton.tonal(
                                        onPressed: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => CustomizationStudioScreen(
                                              initialProduct: product,
                                            ),
                                          ),
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: VeyraColors.softLavender,
                                          foregroundColor: VeyraColors.inkPrimary,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(99),
                                          ),
                                        ),
                                        child: const Text(
                                          'Make It Yours',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              fontSize: 12, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      onPressed: () => state.toggleWishlist(product.id),
                                      icon: const Icon(
                                        Icons.favorite_rounded,
                                        color: VeyraColors.rosePetal,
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
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

