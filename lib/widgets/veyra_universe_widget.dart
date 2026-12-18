import 'dart:math' as math;
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import '../models/veyra_models.dart';
import '../state/veyra_state.dart';
import '../theme/veyra_theme.dart';
import 'editorial_components.dart';
import 'shopping_bag_sheet.dart';

class VeyraUniverseWidget extends StatefulWidget {
  const VeyraUniverseWidget({
    super.key,
    required this.scrollOffset,
    required this.onSelectCategory,
  });

  final double scrollOffset;
  final ValueChanged<VeyraCategory> onSelectCategory;

  @override
  State<VeyraUniverseWidget> createState() => _VeyraUniverseWidgetState();
}

class _VeyraUniverseWidgetState extends State<VeyraUniverseWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  double _manualRotation = 0.0;
  double _tiltY = 0.30;
  VeyraCategory? _activeCategory;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 38),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  void _setActive(VeyraCategory category) {
    if (_activeCategory != category) {
      setState(() => _activeCategory = category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = VeyraColors.isDark(context);
    final state = VeyraScope.of(context);
    final parallaxY = (widget.scrollOffset * 0.05).clamp(-14.0, 18.0);
    final categories = VeyraCategory.values.take(7).toList();
    final active = _activeCategory;

    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _manualRotation += details.delta.dx * 0.011;
        });
      },
      onVerticalDragUpdate: (details) {
        setState(() {
          _tiltY = (_tiltY + details.delta.dy * 0.0022).clamp(0.18, 0.44);
        });
      },
      child: Column(
        children: [
          SizedBox(
            height: 340,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _orbitController,
              builder: (context, _) {
                final t = _orbitController.value * 2 * math.pi + _manualRotation;
                final floatY = math.sin(_orbitController.value * 2 * math.pi * 2) * 4.5;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final cx = constraints.maxWidth / 2;
                    final cy = constraints.maxHeight / 2 - 4 + parallaxY * 0.35;
                    final rx = math.min(constraints.maxWidth * 0.40, 210.0);
                    final ry = rx * _tiltY + 26.0;

                    final nodes = <_OrbitNode>[];
                    for (var i = 0; i < categories.length; i++) {
                      final angle = t + (i * (2 * math.pi / categories.length));
                      final x = math.cos(angle) * rx;
                      final z = math.sin(angle);
                      final y = z * ry + math.sin(angle * 2 + t) * 4;
                      final scale = 0.76 + (z + 1) * 0.18;
                      final opacity = 0.66 + (z + 1) * 0.17;
                      nodes.add(
                        _OrbitNode(
                          category: categories[i],
                          index: i,
                          x: cx + x,
                          y: cy + y + floatY * (0.35 + z * 0.2),
                          z: z,
                          scale: scale,
                          opacity: opacity.clamp(0.60, 1.0),
                        ),
                      );
                    }

                    final backNodes = nodes.where((n) => n.z < 0).toList()
                      ..sort((a, b) => a.z.compareTo(b.z));
                    final frontNodes = nodes.where((n) => n.z >= 0).toList()
                      ..sort((a, b) => a.z.compareTo(b.z));

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Soft ambient lavender glow (open airy center, no planet)
                        Positioned(
                          left: cx - 180,
                          top: cy - 150,
                          child: IgnorePointer(
                            child: Container(
                              width: 360,
                              height: 300,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    (isDark
                                            ? const Color(0xFF3E2D6B)
                                            : const Color(0xFFE7DDFB))
                                        .withValues(alpha: isDark ? 0.55 : 0.72),
                                    (isDark
                                            ? const Color(0xFF281C46)
                                            : const Color(0xFFF6E7F5))
                                        .withValues(alpha: 0.30),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.55, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Delicate elliptical orbit track + sparkle glints
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _UniverseOrbitPainter(
                                center: Offset(cx, cy),
                                rx: rx,
                                ry: ry,
                                phase: _orbitController.value * 2 * math.pi,
                                isDark: isDark,
                              ),
                            ),
                          ),
                        ),

                        // Decorative 4-point sparkles
                        Positioned(
                          left: cx - rx * 0.85,
                          top: cy - ry * 0.82,
                          child: SparkleFourPoint(
                            size: 13,
                            color: VeyraColors.inkOf(context),
                          ),
                        ),
                        Positioned(
                          left: cx + rx * 0.82,
                          top: cy - ry * 0.65,
                          child: SparkleFourPoint(
                            size: 11,
                            color: VeyraColors.accentOf(context),
                          ),
                        ),
                        Positioned(
                          left: cx - rx * 0.52,
                          top: cy + ry * 0.92,
                          child: const SparkleFourPoint(
                            size: 9,
                            color: VeyraColors.pastelPurple,
                          ),
                        ),

                        // Back orbiting worlds
                        ...backNodes.map((n) => _buildOrbitSatellite(context, n)),

                        // Interactive Sculpted Shopping Bag Visual in the Middle of Orbit
                        Positioned(
                          left: cx - 58,
                          top: cy - 64 + floatY * 0.4,
                          child: DragTarget<VeyraProduct>(
                            onAcceptWithDetails: (details) {
                              final p = details.data;
                              state.addToBag(
                                product: p,
                                selectedSize: p.availableSizes.first,
                                selectedColor: p.availableColors.first,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: VeyraColors.emeraldJade,
                                  content: Text(
                                    'Added ${p.title} to your GIVI Shopping Bag',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              );
                            },
                            builder: (context, candidates, _) {
                              final isHovering = candidates.isNotEmpty;
                              final bagCount = state.bagCount;
                              return Semantics(
                                label: 'Shopping Bag',
                                button: true,
                                child: Tooltip(
                                  message: bagCount == 0
                                      ? 'Open Shopping Bag'
                                      : 'Open Bag ($bagCount items • ₹${state.bagTotalInr})',
                                  child: GestureDetector(
                                    key: const Key('orbit_shopping_bag'),
                                    onTap: () => showShoppingBagSheet(context),
                                    child: AnimatedScale(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      scale: isHovering ? 1.12 : 1.0,
                                      child: SizedBox(
                                        width: 116,
                                        height: 128,
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          alignment: Alignment.center,
                                          children: [
                                            CustomPaint(
                                              size: const Size(116, 128),
                                              painter: _LuxuryBagPainter(
                                                isDark: isDark,
                                                isHovering: isHovering,
                                              ),
                                            ),
                                            if (bagCount > 0)
                                              Positioned(
                                                right: 12,
                                                top: 22,
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 7,
                                                      vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: VeyraColors
                                                        .roseberryPink,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            99),
                                                    border: Border.all(
                                                      color: Colors.white,
                                                      width: 1.8,
                                                    ),
                                                    boxShadow:
                                                        VeyraShadows.softFloat,
                                                  ),
                                                  child: Text(
                                                    '$bagCount',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            if (isHovering)
                                              Positioned(
                                                bottom: -4,
                                                child: Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        VeyraColors.emeraldJade,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            99),
                                                    boxShadow:
                                                        VeyraShadows.softFloat,
                                                  ),
                                                  child: const Text(
                                                    'Drop to Add',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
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
                              );
                            },
                          ),
                        ),

                        // Front orbiting worlds
                        ...frontNodes.map((n) => _buildOrbitSatellite(context, n)),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Row(
                key: ValueKey(active?.name ?? 'default'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      active != null
                          ? active.orbitTagline
                          : 'Seven little worlds in orbit. Pick one to step inside.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 16.5,
                        fontStyle:
                            active != null ? FontStyle.italic : FontStyle.normal,
                        fontWeight: FontWeight.w500,
                        color: VeyraColors.secondaryInkOf(context),
                      ),
                    ),
                  ),
                  if (active != null) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => widget.onSelectCategory(active),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: VeyraColors.softSurfaceOf(context),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Open',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: VeyraColors.accentOf(context),
                              ),
                            ),
                            const SizedBox(width: 3),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 12,
                              color: VeyraColors.accentOf(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrbitSatellite(BuildContext context, _OrbitNode node) {
    final isSelected = node.category == _activeCategory;
    const baseWidth = 96.0;

    return Positioned(
      left: node.x - baseWidth / 2,
      top: node.y - 38,
      child: Opacity(
        opacity: node.opacity,
        child: Transform.scale(
          scale: isSelected ? node.scale * 1.14 : node.scale,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => _setActive(node.category),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (isSelected) {
                  widget.onSelectCategory(node.category);
                } else {
                  _setActive(node.category);
                }
              },
              onDoubleTap: () => widget.onSelectCategory(node.category),
              child: SizedBox(
                width: baseWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 60,
                      height: 60,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: VeyraColors.surfaceOf(context).withValues(alpha: 0.94),
                        border: Border.all(
                          color: isSelected
                              ? VeyraColors.accentOf(context)
                              : VeyraColors.borderOf(context),
                          width: isSelected ? 2.0 : 1.4,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: VeyraColors.irisAccent.withValues(
                              alpha: isSelected ? 0.28 : 0.14,
                            ),
                            blurRadius: isSelected ? 20 : 12,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipOval(
                            child: VeyraAssetImage(
                              assetPath: node.category.previewAsset,
                            ),
                          ),
                          IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  center: const Alignment(-0.45, -0.45),
                                  radius: 0.75,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.35),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(
                        horizontal: isSelected ? 9 : 6,
                        vertical: isSelected ? 3.5 : 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? VeyraColors.accentOf(context)
                            : VeyraColors.surfaceOf(context).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : VeyraColors.borderOf(context),
                        ),
                      ),
                      child: Text(
                        node.category.shortLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : VeyraColors.inkOf(context),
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
    );
  }
}

class _OrbitNode {
  const _OrbitNode({
    required this.category,
    required this.index,
    required this.x,
    required this.y,
    required this.z,
    required this.scale,
    required this.opacity,
  });

  final VeyraCategory category;
  final int index;
  final double x;
  final double y;
  final double z;
  final double scale;
  final double opacity;
}

class _UniverseOrbitPainter extends CustomPainter {
  const _UniverseOrbitPainter({
    required this.center,
    required this.rx,
    required this.ry,
    required this.phase,
    required this.isDark,
  });

  final Offset center;
  final double rx;
  final double ry;
  final double phase;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = (isDark ? const Color(0xFF4C3D75) : const Color(0xFFCBBEE8))
          .withValues(alpha: 0.72);

    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
      orbitPaint,
    );

    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = (isDark ? const Color(0xFF3E2F63) : const Color(0xFFE7D3EB))
          .withValues(alpha: 0.65);

    canvas.drawOval(
      Rect.fromCenter(center: center, width: rx * 1.48, height: ry * 1.48),
      innerPaint,
    );

    final motePaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 8; i++) {
      final a = phase + i * (math.pi / 4);
      final px = center.dx + math.cos(a) * rx;
      final py = center.dy + math.sin(a) * ry;
      motePaint.color = i.isEven
          ? Colors.white.withValues(alpha: isDark ? 0.55 : 0.9)
          : VeyraColors.lightViolet.withValues(alpha: 0.75);
      canvas.drawCircle(Offset(px, py), i.isEven ? 2.4 : 1.7, motePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _UniverseOrbitPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.center != center ||
      oldDelegate.rx != rx ||
      oldDelegate.ry != ry ||
      oldDelegate.isDark != isDark;
}

class _LuxuryBagPainter extends CustomPainter {
  const _LuxuryBagPainter({
    required this.isDark,
    required this.isHovering,
  });

  final bool isDark;
  final bool isHovering;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft floor shadow beneath the floating shopping bag
    final shadowRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.90),
      width: w * 0.72,
      height: 16,
    );
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          (isDark ? Colors.black : const Color(0xFF4B377C))
              .withValues(alpha: isDark ? 0.45 : 0.24),
          Colors.transparent,
        ],
      ).createShader(shadowRect);
    canvas.drawOval(shadowRect, shadowPaint);

    // 2. Back handle strap
    final backHandlePath = Path()
      ..moveTo(w * 0.38, h * 0.31)
      ..cubicTo(w * 0.38, h * 0.06, w * 0.68, h * 0.06, w * 0.68, h * 0.31);
    canvas.drawPath(
      backHandlePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round
        ..color = isHovering
            ? const Color(0xFF0E7C5F)
            : (isDark ? const Color(0xFF6B539D) : const Color(0xFFB7996B)),
    );

    // 3. 3D Right Side Gusset Panel (depth + pleat)
    final sidePath = Path()
      ..moveTo(w * 0.74, h * 0.30)
      ..lineTo(w * 0.85, h * 0.34)
      ..lineTo(w * 0.88, h * 0.78)
      ..quadraticBezierTo(w * 0.87, h * 0.83, w * 0.79, h * 0.85)
      ..close();
    canvas.drawPath(
      sidePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isHovering
              ? const [Color(0xFF0D7A5B), Color(0xFF064E3B)]
              : const [Color(0xFF5D3BA8), Color(0xFF3E2278)],
        ).createShader(Rect.fromLTWH(w * 0.72, h * 0.30, w * 0.18, h * 0.56)),
    );

    // Subtle gusset crease line
    canvas.drawLine(
      Offset(w * 0.81, h * 0.34),
      Offset(w * 0.83, h * 0.80),
      Paint()
        ..strokeWidth = 1.1
        ..color = Colors.white.withValues(alpha: 0.22),
    );

    // 4. Main Front Bag Silhouette
    final bodyPath = Path()
      ..moveTo(w * 0.19, h * 0.30)
      ..lineTo(w * 0.74, h * 0.30)
      ..lineTo(w * 0.79, h * 0.81)
      ..quadraticBezierTo(w * 0.79, h * 0.86, w * 0.72, h * 0.86)
      ..lineTo(w * 0.20, h * 0.86)
      ..quadraticBezierTo(w * 0.13, h * 0.86, w * 0.13, h * 0.80)
      ..close();

    final bodyRect = Rect.fromLTWH(w * 0.13, h * 0.30, w * 0.66, h * 0.56);
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isHovering
              ? const [Color(0xFF34D399), Color(0xFF0D9488)]
              : const [
                  Color(0xFFB38EF9),
                  Color(0xFF7B4FE0),
                  Color(0xFFCE4D8C),
                ],
        ).createShader(bodyRect),
    );

    // Soft glossy sheen across top-left face
    final sheenPath = Path()
      ..moveTo(w * 0.19, h * 0.30)
      ..lineTo(w * 0.52, h * 0.30)
      ..lineTo(w * 0.32, h * 0.85)
      ..lineTo(w * 0.14, h * 0.84)
      ..close();
    canvas.drawPath(
      sheenPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.02),
          ],
        ).createShader(bodyRect),
    );

    // 5. Crisp Top Folded Cuff Rim
    final cuffPath = Path()
      ..moveTo(w * 0.185, h * 0.30)
      ..lineTo(w * 0.745, h * 0.30)
      ..lineTo(w * 0.752, h * 0.355)
      ..lineTo(w * 0.178, h * 0.355)
      ..close();
    canvas.drawPath(
      cuffPath,
      Paint()..color = Colors.white.withValues(alpha: 0.24),
    );
    canvas.drawLine(
      Offset(w * 0.185, h * 0.302),
      Offset(w * 0.745, h * 0.302),
      Paint()
        ..strokeWidth = 1.4
        ..color = Colors.white.withValues(alpha: 0.65),
    );

    // 6. Gold Eyelets + Front Arch Handle
    final leftEyelet = Offset(w * 0.32, h * 0.345);
    final rightEyelet = Offset(w * 0.61, h * 0.345);
    final ringPaint = Paint()..color = const Color(0xFFF6D9A9);
    final innerDotPaint = Paint()..color = const Color(0xFF4B2B8C);
    for (final pt in [leftEyelet, rightEyelet]) {
      canvas.drawCircle(pt, 4.2, ringPaint);
      canvas.drawCircle(pt, 2.0, innerDotPaint);
    }

    final frontHandlePath = Path()
      ..moveTo(leftEyelet.dx, leftEyelet.dy)
      ..cubicTo(
        w * 0.31,
        h * 0.07,
        w * 0.62,
        h * 0.07,
        rightEyelet.dx,
        rightEyelet.dy,
      );
    canvas.drawPath(
      frontHandlePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0xFFFBE6BE), Color(0xFFE7B673)],
        ).createShader(Rect.fromLTWH(w * 0.28, h * 0.07, w * 0.36, h * 0.28)),
    );

    // 7. Center Embossed GIVI Seal & "G" Crest
    final crestCenter = Offset(w * 0.46, h * 0.60);
    canvas.drawCircle(
      crestCenter,
      16,
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      crestCenter,
      15.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFF7DEB3).withValues(alpha: 0.85),
    );
    final gArcRect = Rect.fromCircle(center: crestCenter, radius: 7.2);
    final gPath = Path()
      ..addArc(gArcRect, -math.pi * 0.22, -math.pi * 1.56)
      ..lineTo(crestCenter.dx + 6.5, crestCenter.dy + 1.0)
      ..lineTo(crestCenter.dx + 0.5, crestCenter.dy + 1.0);
    canvas.drawPath(
      gPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFFFF4DC),
    );
  }

  @override
  bool shouldRepaint(covariant _LuxuryBagPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.isHovering != isHovering;
}
