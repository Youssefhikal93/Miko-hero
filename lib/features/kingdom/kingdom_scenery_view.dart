import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/kingdom_scenery.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// Localizes one piece of scenery while keeping its stable stored name.
String kingdomSceneryName(AppLocalizations text, KingdomScenery scenery) {
  return switch (scenery) {
    KingdomScenery.none => text.sceneryNone,
    KingdomScenery.hills => text.sceneryHills,
    KingdomScenery.clouds => text.sceneryClouds,
    KingdomScenery.lanterns => text.sceneryLanterns,
    KingdomScenery.aurora => text.sceneryAurora,
  };
}

/// One piece of scenery drawn in code, in the active theme's own colours.
///
/// Only the accent and the theme's light ink are used, each at low strength,
/// so the same scenery sits quietly on night, meadow, ocean and sunset alike.
class KingdomSceneryView extends StatelessWidget {
  /// Creates a painting of [scenery] that fills the space it is given.
  const KingdomSceneryView({required this.scenery, super.key});

  /// Scenery to paint; [KingdomScenery.none] paints nothing.
  final KingdomScenery scenery;

  @override
  /// Paints with the accent of the surrounding theme and no animation.
  Widget build(BuildContext context) {
    if (scenery == KingdomScenery.none) return const SizedBox.shrink();
    return CustomPaint(
      painter: _SceneryPainter(
        scenery: scenery,
        accent: Theme.of(context).colorScheme.primary,
        ink: AppTheme.light,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _SceneryPainter extends CustomPainter {
  const _SceneryPainter({
    required this.scenery,
    required this.accent,
    required this.ink,
  });

  final KingdomScenery scenery;
  final Color accent;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    switch (scenery) {
      case KingdomScenery.none:
        return;
      case KingdomScenery.hills:
        _hills(canvas, size);
      case KingdomScenery.clouds:
        _clouds(canvas, size);
      case KingdomScenery.lanterns:
        _lanterns(canvas, size);
      case KingdomScenery.aurora:
        _aurora(canvas, size);
    }
  }

  /// Two overlapping ridges that rise from the bottom edge.
  void _hills(Canvas canvas, Size size) {
    for (final (index, strength) in <double>[0.18, 0.3].indexed) {
      final base = size.height * (0.55 + index * 0.18);
      final path = Path()..moveTo(0, size.height);
      path.lineTo(0, base);
      path.cubicTo(
        size.width * 0.25,
        base - size.height * 0.5,
        size.width * 0.5,
        base + size.height * 0.1,
        size.width * (0.7 + index * 0.1),
        base - size.height * 0.15,
      );
      path.cubicTo(
        size.width * 0.85,
        base - size.height * 0.3,
        size.width * 0.95,
        base,
        size.width,
        base - size.height * 0.1,
      );
      path.lineTo(size.width, size.height);
      path.close();
      canvas.drawPath(
        path,
        Paint()..color = accent.withValues(alpha: strength),
      );
    }
  }

  /// Three puffs of cloud made from overlapping circles.
  void _clouds(Canvas canvas, Size size) {
    final paint = Paint()..color = ink.withValues(alpha: 0.16);
    for (final (index, centre) in <double>[0.18, 0.52, 0.84].indexed) {
      final radius = size.height * (index == 1 ? 0.3 : 0.22);
      final x = size.width * centre;
      final y = size.height * (index == 1 ? 0.55 : 0.4);
      canvas
        ..drawCircle(Offset(x, y), radius, paint)
        ..drawCircle(
          Offset(x - radius * 1.1, y + radius * 0.3),
          radius * 0.7,
          paint,
        )
        ..drawCircle(
          Offset(x + radius * 1.1, y + radius * 0.3),
          radius * 0.7,
          paint,
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              x - radius * 1.6,
              y + radius * 0.3,
              x + radius * 1.6,
              y + radius,
            ),
            Radius.circular(radius * 0.5),
          ),
          paint,
        );
    }
  }

  /// A drooping string with a glowing lantern hung at even gaps.
  void _lanterns(Canvas canvas, Size size) {
    final line = Paint()
      ..color = ink.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final string = Path()
      ..moveTo(0, size.height * 0.1)
      ..quadraticBezierTo(
        size.width / 2,
        size.height * 0.5,
        size.width,
        size.height * 0.1,
      );
    canvas.drawPath(string, line);
    const count = 5;
    for (var i = 0; i < count; i++) {
      final t = (i + 0.5) / count;
      final x = size.width * t;
      final y = size.height * (0.1 + 0.8 * 0.5 * (1 - math.pow(2 * t - 1, 2)));
      final glow = size.height * 0.2;
      canvas
        ..drawCircle(
          Offset(x, y + glow),
          glow * 1.6,
          Paint()..color = accent.withValues(alpha: 0.18),
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, y + glow),
              width: glow * 1.1,
              height: glow * 1.5,
            ),
            Radius.circular(glow * 0.45),
          ),
          Paint()..color = accent.withValues(alpha: 0.75),
        );
    }
  }

  /// Three soft ribbons of light that wave across the width.
  void _aurora(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.35 + i * 0.2);
      final path = Path()..moveTo(0, y);
      path.cubicTo(
        size.width * 0.3,
        y - size.height * 0.35,
        size.width * 0.6,
        y + size.height * 0.35,
        size.width,
        y - size.height * 0.1,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = (i.isOdd ? ink : accent).withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.height * 0.14,
      );
    }
  }

  @override
  bool shouldRepaint(_SceneryPainter old) {
    return old.scenery != scenery || old.accent != accent || old.ink != ink;
  }
}
