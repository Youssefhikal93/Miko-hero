import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/shared/screen_layout.dart';

/// Home's own background: a drawn castle under the sky of the child's world.
///
/// Fills the whole page behind [child], which scrolls over it. The camera
/// approaches once when Home opens; after that the castle only drifts and dims
/// as the page scrolls, so words further down never compete with it.
class CastleBackdrop extends StatefulWidget {
  /// Creates the castle behind one scrolling page.
  const CastleBackdrop({required this.child, this.centered = false, super.key});

  /// Scrolling page content, which paints no background of its own.
  final Widget child;

  /// Whether the castle stands in the middle even on a wide page, where it
  /// otherwise leaves one side to the greeting.
  final bool centered;

  /// Room a page leaves under its opening words so the castle is seen.
  static double clearing(double width) => isWideReaderWidth(width) ? 200 : 228;

  @override
  State<CastleBackdrop> createState() => _CastleBackdropState();
}

class _CastleBackdropState extends State<CastleBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _approach = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  /// How far the page above the castle has been scrolled.
  final ValueNotifier<double> _scrolled = ValueNotifier<double>(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _approach.value = 1;
    } else {
      _approach.forward();
    }
  }

  @override
  void dispose() {
    _approach.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  /// Follows the page's own scrolling, not the sideways shelf inside it.
  bool _followScroll(ScrollNotification notification) {
    if (notification.metrics.axis == Axis.vertical) {
      _scrolled.value = math.max(0, notification.metrics.pixels);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ExcludeSemantics(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _CastlePainter(
                approach: _approach,
                scrolled: _scrolled,
                still: MediaQuery.disableAnimationsOf(context),
                accent: Theme.of(context).colorScheme.primary,
                surfaces: AppSurfaces.of(context),
                centered: widget.centered,
                textDirection: Directionality.of(context),
              ),
            ),
          ),
        ),
        NotificationListener<ScrollNotification>(
          onNotification: _followScroll,
          // One shared snapshot of the castle for every pane of glass on it.
          child: BackdropGroup(child: widget.child),
        ),
      ],
    );
  }
}

class _CastlePainter extends CustomPainter {
  _CastlePainter({
    required this.approach,
    required this.scrolled,
    required this.still,
    required this.accent,
    required this.surfaces,
    required this.centered,
    required this.textDirection,
  }) : super(repaint: Listenable.merge(<Listenable>[approach, scrolled]));

  final Animation<double> approach;
  final ValueNotifier<double> scrolled;

  /// Whether the castle moves exactly with the page instead of more slowly.
  final bool still;
  final Color accent;
  final AppSurfaces surfaces;
  final bool centered;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final opening = Curves.easeOutCubic.transform(approach.value);
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds);
    _sky(canvas, size);

    final wide = isWideReaderWidth(size.width);
    final scale = wide
        ? 1.12
        : math.min(size.width / 520, centered ? 1.0 : .66);
    // Where the tower tops stand: under the greeting and the trophies, or near
    // the top of a page that opens without them.
    final towers = switch ((wide, centered)) {
      (true, true) => 24.0,
      (true, false) => 104.0,
      (false, true) => 120.0,
      (false, false) => 232.0,
    };
    final aside = wide && !centered;
    // Mirrored whole, so the moon keeps clear of the greeting as well.
    final mirrored = aside && textDirection == TextDirection.rtl;
    final across = !aside ? 0.5 : (mirrored ? 0.34 : 0.66);
    canvas.save();
    canvas.translate(
      size.width * across,
      towers + 234 * scale - scrolled.value * (still ? 1 : 0.6),
    );
    canvas.scale(mirrored ? -scale : scale, scale);
    canvas.save();
    canvas.scale(0.92 + opening * 0.08);
    _rainbow(canvas);
    _mountains(canvas);
    // Low enough to stay clear of the words that open the page.
    if (!centered) canvas.translate(0, 48);
    _moon(canvas);
    canvas.restore();
    canvas.scale(0.82 + opening * 0.18);
    _bridge(canvas);
    _gatehouse(canvas);
    _lanterns(canvas, approach.value);
    _mist(canvas, approach.value);
    canvas.restore();

    _shade(canvas, size);
    canvas.restore();
  }

  /// Darkens the edges words sit on: the sky behind the greeting, the ground
  /// behind the tiles, and everything once the page has scrolled past.
  void _shade(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final night = surfaces.night;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            night.withValues(alpha: 0.42),
            night.withValues(alpha: 0),
            night.withValues(alpha: 0.16),
            night.withValues(alpha: 0.74),
          ],
          stops: const <double>[0, 0.24, 0.55, 0.95],
        ).createShader(bounds),
    );
    final passed = (scrolled.value / 320).clamp(0.0, 1.0);
    if (passed == 0) return;
    canvas.drawRect(
      bounds,
      Paint()..color = night.withValues(alpha: passed * 0.7),
    );
  }

  /// Stone as this world's light falls on it, so the castle belongs to the
  /// theme instead of standing grey in front of it.
  Color _lit(Color stone) => Color.lerp(stone, surfaces.sky, 0.24)!;

  void _sky(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(surfaces.night, surfaces.sky, 0.42)!,
            Color.lerp(surfaces.night, surfaces.sky, 0.78)!,
            surfaces.sunken,
          ],
        ).createShader(bounds),
    );
    for (var star = 0; star < 58; star++) {
      final x = ((star * 137.508) % 997) / 997 * size.width;
      final y = ((star * 79.3) % 431) / 431 * size.height * 0.66;
      canvas.drawCircle(
        Offset(x, y),
        star % 7 == 0 ? 1.3 : 0.65,
        Paint()
          ..color = AppTheme.castleStar.withValues(
            alpha: star % 3 == 0 ? 0.6 : 0.25,
          ),
      );
    }
  }

  /// Bends the world's rainbow, if it has one, over the castle and behind the
  /// hills.
  void _rainbow(Canvas canvas) {
    const band = 13.0;
    for (final (index, color) in surfaces.arc.indexed) {
      canvas.drawCircle(
        const Offset(0, 30),
        318 - index * band,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = band + 1
          ..color = color.withValues(alpha: 0.72),
      );
    }
  }

  void _mountains(Canvas canvas) {
    final ridge = Path()
      // Past both edges and below the scene at every width, so the ridge never
      // ends in a visible corner.
      ..moveTo(-1200, 2400)
      ..lineTo(-1200, -60)
      ..lineTo(-1040, -165)
      ..lineTo(-860, -60)
      ..lineTo(-780, -100)
      ..lineTo(-700, -30)
      ..lineTo(-490, -140)
      ..lineTo(-355, -80)
      ..lineTo(-240, -155)
      ..lineTo(-80, -60)
      ..lineTo(100, -175)
      ..lineTo(270, -88)
      ..lineTo(390, -190)
      ..lineTo(590, -55)
      ..lineTo(700, -130)
      ..lineTo(860, -50)
      ..lineTo(1040, -150)
      ..lineTo(1200, -60)
      ..lineTo(1200, 2400)
      ..close();
    canvas.drawPath(
      ridge,
      Paint()..color = Color.lerp(AppTheme.castleMountain, surfaces.sky, 0.3)!,
    );
  }

  void _moon(Canvas canvas) {
    final center = Offset(147, -218);
    canvas.drawCircle(
      center,
      105,
      Paint()
        ..shader = const RadialGradient(
          colors: [AppTheme.castleMoonHalo, AppTheme.castleMoonHaloClear],
        ).createShader(Rect.fromCircle(center: center, radius: 105)),
    );
    canvas.drawCircle(center, 49, Paint()..color = AppTheme.castleMoon);
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: 49)),
    );
    for (var crater = 0; crater < 11; crater++) {
      canvas.drawCircle(
        center +
            Offset(math.sin(crater * 2.4) * 35, math.cos(crater * 1.7) * 34),
        5 + (crater % 3) * 4,
        Paint()..color = AppTheme.castleMoonCrater,
      );
    }
    canvas.restore();
  }

  /// Runs on below any page, so the shade ends it rather than an edge.
  void _bridge(Canvas canvas) {
    final path = Path()
      ..moveTo(-47, 35)
      ..lineTo(47, 35)
      ..lineTo(510, 900)
      ..lineTo(-510, 900)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _lit(AppTheme.castleBridgeFar),
            _lit(AppTheme.castleBridgeNear),
          ],
        ).createShader(const Rect.fromLTWH(-510, 35, 1020, 865)),
    );
    final rail = Paint()
      ..color = AppTheme.castleBridgeRail
      ..strokeWidth = 5;
    canvas.drawLine(const Offset(-50, 35), const Offset(-522, 900), rail);
    canvas.drawLine(const Offset(50, 35), const Offset(522, 900), rail);
    for (var step = 1; step < 22; step++) {
      final depth = step / 21;
      final y = 35 + math.pow(depth, 1.7).toDouble() * 865;
      final width = 47 + (y - 35) / 865 * 463;
      canvas.drawLine(
        Offset(-width, y),
        Offset(width, y),
        Paint()
          ..color = AppTheme.castleBridgeJoint
          ..strokeWidth = 1,
      );
    }
  }

  void _gatehouse(Canvas canvas) {
    _stoneWall(canvas, const Rect.fromLTWH(-238, -82, 476, 128));
    _battlements(canvas, const Rect.fromLTWH(-238, -98, 476, 16));
    _stoneWall(canvas, const Rect.fromLTWH(-113, -171, 226, 218));
    _battlements(canvas, const Rect.fromLTWH(-113, -190, 226, 19));
    _tower(canvas, -166);
    _tower(canvas, 98);
    _gateway(canvas);
    for (final x in [-77.0, 65.0]) {
      _window(canvas, Offset(x, -139));
      _window(canvas, Offset(x, -54));
    }
  }

  void _stoneWall(Canvas canvas, Rect wall) {
    canvas.drawRect(
      wall,
      Paint()
        ..shader = LinearGradient(
          colors: [
            _lit(AppTheme.castleStoneLeft),
            _lit(AppTheme.castleStoneFace),
            _lit(AppTheme.castleStoneRight),
          ],
        ).createShader(wall),
    );
    canvas.save();
    canvas.clipRect(wall);
    final mortar = Paint()
      ..color = AppTheme.castleMortar
      ..strokeWidth = 1.5;
    for (var row = 0; row < (wall.height / 14).ceil(); row++) {
      final y = wall.top + row * 14;
      canvas.drawLine(Offset(wall.left, y), Offset(wall.right, y), mortar);
      for (var col = -1; col < (wall.width / 29).ceil(); col++) {
        final x = wall.left + col * 29 + (row.isEven ? 0 : 14);
        canvas.drawLine(Offset(x, y), Offset(x, y + 14), mortar);
        if ((row + col) % 4 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(x + 2, y + 2, 25, 10),
            Paint()..color = AppTheme.castleStoneHighlight,
          );
        }
      }
    }
    canvas.restore();
  }

  void _tower(Canvas canvas, double left) {
    final wall = Rect.fromLTWH(left, -216, 68, 270);
    _stoneWall(canvas, wall);
    canvas.drawRect(
      wall,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            AppTheme.castleTowerShadow,
            AppTheme.castleTowerClear,
            AppTheme.castleTowerShade,
          ],
          stops: [0, 0.45, 1],
        ).createShader(wall),
    );
    _battlements(canvas, Rect.fromLTWH(left - 4, -234, 76, 23));
    _window(canvas, Offset(left + 27, -165));
    _window(canvas, Offset(left + 27, -75));
    canvas.drawRect(
      Rect.fromLTWH(left - 3, -19, 74, 6),
      Paint()..color = _lit(AppTheme.castleTowerLedge),
    );
  }

  void _battlements(Canvas canvas, Rect top) {
    canvas.drawRect(
      Rect.fromLTWH(top.left, top.bottom - 5, top.width, 5),
      Paint()..color = _lit(AppTheme.castleParapet),
    );
    for (double x = top.left; x < top.right - 9; x += 24) {
      canvas.drawRect(
        Rect.fromLTWH(x, top.top, 14, top.height),
        Paint()..color = _lit(AppTheme.castleBattlement),
      );
      canvas.drawLine(
        Offset(x, top.top),
        Offset(x + 14, top.top),
        Paint()
          ..color = AppTheme.castleParapetHighlight
          ..strokeWidth = 1,
      );
    }
  }

  Path _arch(Rect bounds) => Path()
    ..moveTo(bounds.left, bounds.bottom)
    ..lineTo(bounds.left, bounds.top + bounds.height * 0.42)
    ..quadraticBezierTo(
      bounds.left,
      bounds.top + 10,
      bounds.center.dx,
      bounds.top,
    )
    ..quadraticBezierTo(
      bounds.right,
      bounds.top + 10,
      bounds.right,
      bounds.top + bounds.height * 0.42,
    )
    ..lineTo(bounds.right, bounds.bottom)
    ..close();

  void _gateway(Canvas canvas) {
    final arch = _arch(const Rect.fromLTWH(-50, -118, 100, 166));
    canvas.drawPath(arch, Paint()..color = AppTheme.castleArchShadow);
    canvas.drawPath(
      arch,
      Paint()
        ..color = AppTheme.castleArchRim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9,
    );
    canvas.save();
    canvas.clipPath(arch);
    canvas.drawRect(
      const Rect.fromLTWH(-50, -118, 100, 166),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, 0.9),
          radius: 1.3,
          colors: [
            accent.withValues(alpha: 0.9),
            Color.lerp(AppTheme.castleGateDark, accent, 0.2)!,
            AppTheme.castleGateDark,
          ],
        ).createShader(const Rect.fromLTWH(-50, -118, 100, 166)),
    );
    for (var bar = -4; bar <= 4; bar++) {
      canvas.drawLine(
        Offset(bar * 11.0, -118),
        Offset(bar * 11.0, -64),
        Paint()
          ..color = AppTheme.castlePortcullis
          ..strokeWidth = 3,
      );
    }
    canvas.drawLine(
      const Offset(-50, -82),
      const Offset(50, -82),
      Paint()
        ..color = AppTheme.castlePortcullis
        ..strokeWidth = 4,
    );
    canvas.restore();
  }

  void _window(Canvas canvas, Offset origin) {
    canvas.drawRect(
      origin & const Size(12, 36),
      Paint()..color = AppTheme.castleWindowShadow,
    );
    canvas.drawRect(
      (origin + const Offset(3, 3)) & const Size(6, 30),
      Paint()..color = AppTheme.castleWindowLight,
    );
  }

  void _lanterns(Canvas canvas, double opening) {
    for (final position in [
      const Offset(-71, 4),
      const Offset(71, 4),
      const Offset(-127, 174),
      const Offset(127, 174),
    ]) {
      canvas.drawLine(
        position,
        position + const Offset(0, 33),
        Paint()
          ..color = AppTheme.castleTorchStand
          ..strokeWidth = 5,
      );
      final flicker =
          math.sin(opening * math.pi * 15 + position.dx) * (1 - opening);
      final glow = Rect.fromCircle(center: position, radius: 43 + flicker * 3);
      canvas.drawOval(
        glow,
        Paint()
          ..shader = RadialGradient(
            colors: [
              accent.withValues(alpha: 0.42),
              accent.withValues(alpha: 0),
            ],
          ).createShader(glow),
      );
      final flame = Path()
        ..moveTo(position.dx - 5, position.dy)
        ..quadraticBezierTo(
          position.dx - 4,
          position.dy - 8,
          position.dx + flicker * 2,
          position.dy - 16,
        )
        ..quadraticBezierTo(
          position.dx + 8,
          position.dy - 3,
          position.dx + 5,
          position.dy,
        )
        ..close();
      canvas.drawPath(
        flame,
        Paint()..color = Color.lerp(accent, AppTheme.light, 0.35)!,
      );
    }
  }

  void _mist(Canvas canvas, double opening) {
    for (var layer = 0; layer < 3; layer++) {
      final center = Offset(
        -180 + layer * 200 + opening * 35,
        72 + layer * 48.0,
      );
      final cloud = Rect.fromCenter(center: center, width: 700, height: 80);
      canvas.drawOval(
        cloud,
        Paint()
          ..shader = const RadialGradient(
            colors: [AppTheme.castleMist, AppTheme.castleMistClear],
          ).createShader(cloud),
      );
    }
  }

  @override
  bool shouldRepaint(_CastlePainter oldDelegate) =>
      oldDelegate.textDirection != textDirection ||
      oldDelegate.accent != accent ||
      oldDelegate.centered != centered ||
      oldDelegate.still != still ||
      oldDelegate.surfaces != surfaces;
}
