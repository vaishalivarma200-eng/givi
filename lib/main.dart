import 'package:material_ui/material_ui.dart';
import 'models/veyra_models.dart';
import 'screens/auth_login_screen.dart';
import 'screens/customization_studio_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/seller_dashboard_screen.dart';
import 'screens/wishlist_screen.dart';
import 'state/veyra_state.dart';
import 'theme/veyra_theme.dart';
import 'widgets/shopping_bag_sheet.dart';
import 'widgets/veyra_nav_bar.dart';

void main() {
  runApp(const VeyraApp());
}

class VeyraApp extends StatefulWidget {
  const VeyraApp({super.key, this.initialAuthenticated = false});

  final bool initialAuthenticated;

  @override
  State<VeyraApp> createState() => _VeyraAppState();
}

class _VeyraAppState extends State<VeyraApp> {
  late final VeyraAppState _state;

  @override
  void initState() {
    super.initState();
    _state = VeyraAppState(initialAuthenticated: widget.initialAuthenticated);
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VeyraScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return MaterialApp(
            title: 'GIVI — Customizable Craft Marketplace',
            debugShowCheckedModeBanner: false,
            theme: VeyraTheme.build(),
            darkTheme: VeyraTheme.buildDark(),
            themeMode: _state.themeMode,
            home: const VeyraRootShell(),
          );
        },
      ),
    );
  }
}

class VeyraRootShell extends StatelessWidget {
  const VeyraRootShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);

    if (!state.isAuthenticated) {
      return const AuthLoginScreen();
    }

    if (state.role == AppRole.seller) {
      return const SellerDashboardScreen();
    }

    const screens = [
      HomeScreen(),
      ExploreScreen(),
      CustomizationStudioScreen(isTabRoot: true),
      WishlistScreen(),
      ProfileScreen(),
    ];

    final dragging = state.draggingProduct;

    return Scaffold(
      extendBody: true,
      backgroundColor: VeyraColors.pageBgOf(context),
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey('${state.currentTabIndex}_${state.language.code}'),
              child: screens[state.currentTabIndex],
            ),
          ),
          if (dragging != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 92,
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: _GlobalDragDropDock(product: dragging),
                  ),
                ),
              ),
            )
          else if (state.bagCount > 0 && state.currentTabIndex != 2)
            Positioned(
              left: 20,
              right: 20,
              bottom: 92,
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: _FloatingBagStatusPill(
                      bagCount: state.bagCount,
                      totalInr: state.bagTotalInr,
                      onOpenBag: () => showShoppingBagSheet(context),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: VeyraBottomNavBar(
        currentIndex: state.currentTabIndex,
        onTap: state.setTab,
        wishlistCount: state.wishlistIds.length,
      ),
    );
  }
}

class _GlobalDragDropDock extends StatelessWidget {
  const _GlobalDragDropDock({required this.product});

  final VeyraProduct product;

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: VeyraColors.surfaceOf(context).withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: VeyraColors.irisAccent, width: 1.8),
        boxShadow: VeyraShadows.pillGlow,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: DragTarget<VeyraProduct>(
              onAcceptWithDetails: (details) {
                final p = details.data;
                state.addToBag(
                  product: p,
                  selectedSize: p.availableSizes.first,
                  selectedColor: p.availableColors.first,
                );
                state.setDraggingProduct(null);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: VeyraColors.emeraldJade,
                      content: Text(
                        'Dropped "${p.title}" into your Bag ✓',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                  );
              },
              builder: (context, candidateData, rejectedData) {
                final active = candidateData.isNotEmpty;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    gradient: VeyraColors.bagDropGradient,
                    borderRadius: BorderRadius.circular(20),
                    border: active
                        ? Border.all(color: Colors.white, width: 2.5)
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          active
                              ? 'Release to Add to Bag!'
                              : 'Drop to Add to Bag',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: DragTarget<VeyraProduct>(
              onAcceptWithDetails: (details) {
                final p = details.data;
                if (!state.isWishlisted(p.id)) {
                  state.toggleWishlist(p.id);
                }
                state.setDraggingProduct(null);
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: VeyraColors.roseberryPink,
                      content: Text(
                        'Saved "${p.title}" to Wishlist ♥',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                  );
              },
              builder: (context, candidateData, rejectedData) {
                final active = candidateData.isNotEmpty;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 14),
                  decoration: BoxDecoration(
                    color: active
                        ? VeyraColors.roseberryPink
                        : VeyraColors.berrySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: VeyraColors.roseberryPink,
                      width: active ? 2.2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_rounded,
                        size: 17,
                        color:
                            active ? Colors.white : VeyraColors.roseberryPink,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Save',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: active
                                ? Colors.white
                                : VeyraColors.roseberryPink,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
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
    );
  }
}

class _FloatingBagStatusPill extends StatelessWidget {
  const _FloatingBagStatusPill({
    required this.bagCount,
    required this.totalInr,
    required this.onOpenBag,
  });

  final int bagCount;
  final int totalInr;
  final VoidCallback onOpenBag;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpenBag,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: VeyraColors.flashDealGradient,
          borderRadius: BorderRadius.circular(99),
          boxShadow: VeyraShadows.pillGlow,
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_bag_rounded,
                size: 17, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$bagCount ${bagCount == 1 ? 'item' : 'items'} in Bag • ₹$totalInr',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(99),
              ),
              child: const Text(
                'View Bag →',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
