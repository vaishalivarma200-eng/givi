import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../theme/veyra_theme.dart';

class VeyraBottomNavBar extends StatelessWidget {
  const VeyraBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.wishlistCount,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int wishlistCount;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: VeyraColors.surfaceOf(context).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(34),
                        border: Border.all(
                          color: VeyraColors.borderOf(context),
                          width: 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: VeyraColors.inkPrimary.withValues(alpha: 0.12),
                            blurRadius: 28,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _NavItem(
                              icon: Icons.home_outlined,
                              activeIcon: Icons.home_rounded,
                              label: 'Home',
                              selected: currentIndex == 0,
                              onTap: () => onTap(0),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.explore_outlined,
                              activeIcon: Icons.explore_rounded,
                              label: 'Explore',
                              selected: currentIndex == 1,
                              onTap: () => onTap(1),
                            ),
                          ),
                          // Spacer slot for the centered elevated Create orb
                          const SizedBox(width: 68),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.favorite_border_rounded,
                              activeIcon: Icons.favorite_rounded,
                              label: 'Wishlist',
                              badgeCount: wishlistCount,
                              selected: currentIndex == 3,
                              onTap: () => onTap(3),
                            ),
                          ),
                          Expanded(
                            child: _NavItem(
                              icon: Icons.person_outline_rounded,
                              activeIcon: Icons.person_rounded,
                              label: 'Profile',
                              selected: currentIndex == 4,
                              onTap: () => onTap(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Elevated Circular Create Orb (matches video dock)
                Positioned(
                  top: -14,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(2),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: VeyraColors.createAccentGradient,
                            border: Border.all(
                              color: Colors.white,
                              width: currentIndex == 2 ? 2.5 : 2.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: VeyraColors.irisAccent.withValues(
                                  alpha: currentIndex == 2 ? 0.44 : 0.30,
                                ),
                                blurRadius: currentIndex == 2 ? 20 : 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.auto_fix_high_rounded,
                            size: 21,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Create',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: currentIndex == 2 ? FontWeight.w700 : FontWeight.w600,
                            color: currentIndex == 2
                                ? VeyraColors.accentOf(context)
                                : VeyraColors.mutedInkOf(context),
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
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 20,
                color: selected
                    ? VeyraColors.accentOf(context)
                    : VeyraColors.mutedInkOf(context),
              ),
              if (badgeCount > 0)
                Positioned(
                  right: -7,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: VeyraColors.irisAccent,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? VeyraColors.inkOf(context)
                  : VeyraColors.mutedInkOf(context),
            ),
          ),
        ],
      ),
    );
  }
}
