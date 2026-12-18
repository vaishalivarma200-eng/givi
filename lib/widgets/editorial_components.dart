import 'dart:ui';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';

String formatCompactCount(int value) {
  if (value >= 1000) {
    final k = value / 1000;
    return k == k.roundToDouble() ? '${k.toInt()}k' : '${k.toStringAsFixed(1)}k';
  }
  return '$value';
}

class VeyraBrandMark extends StatelessWidget {
  const VeyraBrandMark({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ink = VeyraColors.inkOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(24, 24),
          painter: _VeyraOrbitMarkPainter(color: ink),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'GIVI',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              letterSpacing: compact ? 2.6 : 3.4,
              fontWeight: FontWeight.w700,
              fontSize: compact ? 14.5 : 16.5,
              color: ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _VeyraOrbitMarkPainter extends CustomPainter {
  const _VeyraOrbitMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(c, size.width * 0.27, circlePaint);

    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(-0.42);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: size.width * 0.94, height: size.height * 0.34),
      ringPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VeyraOrbitMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class VeyraAssetImage extends StatelessWidget {
  const VeyraAssetImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.tintColor,
    this.tintStrength = 0.56,
  });

  final String assetPath;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Color? tintColor;
  final double tintStrength;

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(
      assetPath,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          decoration: const BoxDecoration(gradient: VeyraColors.softLavenderWash),
          child: const Center(
            child: Icon(
              Icons.auto_awesome_outlined,
              size: 32,
              color: VeyraColors.irisAccent,
            ),
          ),
        );
      },
    );

    if (tintColor != null) {
      img = Stack(
        fit: StackFit.expand,
        children: [
          img,
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 46,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    tintColor!.withValues(alpha: 0.22),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}

class EditorialSectionHeader extends StatelessWidget {
  const EditorialSectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.italicAccent,
    this.actionLabel,
    this.onAction,
    this.horizontalPadding = 20,
  });

  final String eyebrow;
  final String title;
  final String? italicAccent;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final baseStyle = GoogleFonts.cormorantGaramond(
      fontSize: 34,
      fontWeight: FontWeight.w600,
      height: 1.05,
      letterSpacing: -0.4,
      color: VeyraColors.inkOf(context),
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                    color: VeyraColors.mutedInkOf(context),
                  ),
                ),
                const SizedBox(height: 5),
                if (italicAccent == null)
                  Text(title, style: baseStyle)
                else
                  RichText(
                    text: TextSpan(
                      style: baseStyle,
                      children: [
                        TextSpan(text: '$title '),
                        TextSpan(
                          text: italicAccent,
                          style: baseStyle.copyWith(
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                            color: VeyraColors.accentOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: VeyraColors.inkOf(context),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, size: 15),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class GlassPillButton extends StatelessWidget {
  const GlassPillButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: VeyraColors.surfaceOf(context).withValues(alpha: 0.88),
                  shape: BoxShape.circle,
                  border: Border.all(color: VeyraColors.borderOf(context)),
                  boxShadow: VeyraShadows.softFloat,
                ),
                child: Icon(icon, size: 19, color: VeyraColors.inkOf(context)),
              ),
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(
                  color: VeyraColors.irisAccent,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ArchProductShowcase extends StatelessWidget {
  const ArchProductShowcase({
    super.key,
    required this.product,
    required this.creator,
    required this.onTap,
    this.width = 210,
  });

  final VeyraProduct product;
  final Creator creator;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final isWishlisted = state.isWishlisted(product.id);
    final catColor = product.primaryVisualColor;

    final cardBody = GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 0.86,
                  child: Container(
                    width: width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: VeyraShadows.softFloat,
                      border: Border.all(
                        color: catColor.withValues(alpha: 0.45),
                        width: 2.0,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: VeyraAssetImage(assetPath: product.imageAssets.first),
                    ),
                  ),
                ),
                // Vibrant Savana-style Discount + Craft Tag
                Positioned(
                  top: 10,
                  left: 10,
                  right: 52,
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: catColor,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(product.craftBadgeIcon,
                                size: 11, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              '${product.discountPercent}% OFF',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (product.badgeText != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            product.badgeText!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: VeyraColors.inkPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Top-right Wishlist + Drag-to-Bag Grip
                Positioned(
                  top: 8,
                  right: 8,
                  child: Column(
                    children: [
                      GestureDetector(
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
                            color: isWishlisted
                                ? VeyraColors.roseberryPink
                                : VeyraColors.inkPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Draggable<VeyraProduct>(
                        data: product,
                        onDragStarted: () => state.setDraggingProduct(product),
                        onDragEnd: (_) => state.setDraggingProduct(null),
                        onDraggableCanceled: (_, _) =>
                            state.setDraggingProduct(null),
                        feedback: _ProductDragFeedback(product: product),
                        childWhenDragging: Opacity(
                          opacity: 0.45,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: VeyraColors.irisAccent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.drag_indicator_rounded,
                                size: 15, color: Colors.white),
                          ),
                        ),
                        child: Tooltip(
                          message: 'Drag to Bag or Wishlist',
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: VeyraColors.inkPrimary.withValues(alpha: 0.86),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.drag_indicator_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Bottom Swatch Dots + Quick +Bag Button
                Positioned(
                  left: 9,
                  right: 9,
                  bottom: 9,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.56),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ...product.availableColors.take(4).map(
                                      (c) => Container(
                                        width: 8.5,
                                        height: 8.5,
                                        margin:
                                            const EdgeInsets.only(right: 2.5),
                                        decoration: BoxDecoration(
                                          color: c,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 1),
                                        ),
                                      ),
                                    ),
                                if (product.availableColors.length > 4)
                                  Text(
                                    '+${product.availableColors.length - 4}',
                                    style: const TextStyle(
                                      fontSize: 8.5,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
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
                              horizontal: 9, vertical: 4.5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(99),
                            boxShadow: VeyraShadows.softFloat,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_shopping_cart_rounded,
                                  size: 11, color: catColor),
                              const SizedBox(width: 3),
                              const Text(
                                '+ Bag',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: VeyraColors.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontSize: 13.5),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '₹${product.priceInr}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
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
                    '${creator.studioName} • ₹${product.mrpInr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11,
                          color: VeyraColors.mutedInkOf(context),
                        ),
                  ),
                ),
                Icon(Icons.star_rounded, size: 13, color: catColor),
                const SizedBox(width: 2),
                Text(
                  product.rating.toStringAsFixed(1),
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return LongPressDraggable<VeyraProduct>(
      data: product,
      onDragStarted: () => state.setDraggingProduct(product),
      onDragEnd: (_) => state.setDraggingProduct(null),
      onDraggableCanceled: (_, _) => state.setDraggingProduct(null),
      feedback: _ProductDragFeedback(product: product),
      child: cardBody,
    );
  }
}

class _ProductDragFeedback extends StatelessWidget {
  const _ProductDragFeedback({required this.product});

  final VeyraProduct product;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 190,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: VeyraColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: product.category.vividColor, width: 2),
          boxShadow: VeyraShadows.pillGlow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 44,
                height: 44,
                child: VeyraAssetImage(assetPath: product.imageAssets.first),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: VeyraColors.inkOf(context),
                    ),
                  ),
                  Text(
                    '₹${product.priceInr} • Drop to add',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: product.category.vividColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CreatorPortraitChip extends StatelessWidget {
  const CreatorPortraitChip({
    super.key,
    required this.creator,
    required this.onTap,
  });

  final Creator creator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final state = VeyraScope.of(context);
    final following = state.isFollowing(creator.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 174,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: VeyraColors.pearlWhite,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: VeyraColors.borderSoft),
          boxShadow: VeyraShadows.softFloat,
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 78,
                  height: 78,
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: VeyraColors.createAccentGradient,
                  ),
                  child: ClipOval(
                    child: VeyraAssetImage(assetPath: creator.avatarAsset),
                  ),
                ),
                if (creator.acceptsCustomOrders)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: VeyraColors.pearlWhite,
                      shape: BoxShape.circle,
                      border: Border.all(color: VeyraColors.softLavender),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 13,
                      color: VeyraColors.irisAccent,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              creator.studioName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              creator.location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 11.5,
                    color: VeyraColors.inkMuted,
                  ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => state.toggleFollow(creator.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: following ? VeyraColors.inkPrimary : VeyraColors.softLavender,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  following ? 'Following' : 'Follow',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: following ? Colors.white : VeyraColors.inkPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SparkleFourPoint extends StatelessWidget {
  const SparkleFourPoint({
    super.key,
    this.size = 14,
    this.color = VeyraColors.irisAccent,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SparklePainter(color: color),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final inner = r * 0.24;

    final path = Path()
      ..moveTo(cx, 0)
      ..quadraticBezierTo(cx + inner * 0.6, cy - inner * 0.6, size.width, cy)
      ..quadraticBezierTo(cx + inner * 0.6, cy + inner * 0.6, cx, size.height)
      ..quadraticBezierTo(cx - inner * 0.6, cy + inner * 0.6, 0, cy)
      ..quadraticBezierTo(cx - inner * 0.6, cy - inner * 0.6, cx, 0)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) => oldDelegate.color != color;
}

class VeyraEditorialFooter extends StatelessWidget {
  const VeyraEditorialFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 110),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: VeyraColors.borderOf(context)),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 620;
              final left = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const VeyraBrandMark(compact: true),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Text(
                      'A marketplace for things that exist once — made by independent creators, shaped by you.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: VeyraColors.mutedInkOf(context),
                            fontSize: 13,
                          ),
                    ),
                  ),
                ],
              );

              final right = Text(
                'Make it yours.',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 24,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                  color: VeyraColors.mutedInkOf(context),
                ),
              );

              if (wide) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [left, right],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [left, const SizedBox(height: 14), right],
              );
            },
          ),
        ),
      ),
    );
  }
}

class VerificationBadgePill extends StatelessWidget {
  const VerificationBadgePill({super.key, required this.level, this.compact = false});

  final VerificationLevel level;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon) = switch (level) {
      VerificationLevel.trusted => (
          const Color(0xFFEAE3FC),
          VeyraColors.irisAccent,
          Icons.verified_rounded,
        ),
      VerificationLevel.verified => (
          const Color(0xFFE7F6EE),
          const Color(0xFF277B4F),
          Icons.verified_user_outlined,
        ),
      VerificationLevel.basic => (
          VeyraColors.softMist,
          VeyraColors.inkSecondary,
          Icons.check_circle_outline_rounded,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4.5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 12 : 13.5, color: fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              level.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 10 : 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DocumentaryBadgePill extends StatelessWidget {
  const DocumentaryBadgePill({super.key, required this.hasDocumentary});

  final bool hasDocumentary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: hasDocumentary ? VeyraColors.inkPrimary : VeyraColors.softMist,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasDocumentary ? Icons.play_circle_fill_rounded : Icons.schedule_rounded,
            size: 12.5,
            color: hasDocumentary ? Colors.white : VeyraColors.inkMuted,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              hasDocumentary ? 'Documentary' : 'Documentary coming soon',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: hasDocumentary ? Colors.white : VeyraColors.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FssaiVerifiedBadge extends StatelessWidget {
  const FssaiVerifiedBadge({
    super.key,
    required this.info,
    this.compact = false,
  });

  final FoodComplianceInfo info;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4.5,
      ),
      decoration: BoxDecoration(
        color: VeyraColors.jadeSoft,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: VeyraColors.emeraldJade.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 9 : 11,
            height: compact ? 9 : 11,
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2.5),
              border: Border.all(
                color: info.isVeg
                    ? VeyraColors.emeraldJade
                    : VeyraColors.rainbowRed,
                width: 1.2,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: info.isVeg
                    ? VeyraColors.emeraldJade
                    : VeyraColors.rainbowRed,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              compact
                  ? 'FSSAI ✓'
                  : 'FSSAI Verified • Lic ${info.fssaiLicenseNumber}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 10 : 11,
                fontWeight: FontWeight.w700,
                color: VeyraColors.emeraldJade,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FoodSafetyComplianceCard extends StatelessWidget {
  const FoodSafetyComplianceCard({super.key, required this.info});

  final FoodComplianceInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: VeyraColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: VeyraColors.emeraldJade.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: VeyraShadows.softFloat,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: VeyraColors.jadeSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  size: 18,
                  color: VeyraColors.emeraldJade,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FSSAI Verification & Food Safety',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${info.fssaiLicenseType} • Lic. No. ${info.fssaiLicenseNumber}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: VeyraColors.emeraldJade,
                      ),
                    ),
                  ],
                ),
              ),
              FssaiVerifiedBadge(info: info, compact: true),
            ],
          ),
          const SizedBox(height: 14),
          _ComplianceDetailRow(
            icon: Icons.eco_outlined,
            accent: VeyraColors.emeraldJade,
            label: 'Ingredients',
            value: info.ingredients,
          ),
          const SizedBox(height: 10),
          _ComplianceDetailRow(
            icon: Icons.warning_amber_rounded,
            accent: VeyraColors.saffronMarigold,
            label: 'Allergen Information',
            value: info.allergenInfo,
          ),
          const SizedBox(height: 10),
          _ComplianceDetailRow(
            icon: Icons.schedule_rounded,
            accent: VeyraColors.jaipurCobalt,
            label: 'Shelf Life',
            value: info.shelfLife,
          ),
          const SizedBox(height: 10),
          _ComplianceDetailRow(
            icon: Icons.kitchen_outlined,
            accent: VeyraColors.peacockTeal,
            label: 'Storage Details',
            value: info.storageDetails,
          ),
        ],
      ),
    );
  }
}

class _ComplianceDetailRow extends StatelessWidget {
  const _ComplianceDetailRow({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: accent),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: VeyraColors.inkOf(context),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
