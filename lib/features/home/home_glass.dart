import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:miko_hero/app/app_theme.dart';

/// Frosted glass Home's boxes are cut from, so the castle shows through them.
///
/// The world's own tile colour darkens what is behind just enough for light
/// words to read, [tint] lays an accent over that, and a light edge says where
/// the glass ends. Words on it are printed in [AppTheme.light].
class HomeGlass extends StatelessWidget {
  /// Creates one pane around [child], acting as one button with [onTap].
  const HomeGlass({
    required this.child,
    this.onTap,
    this.tint,
    this.radius = 26,
    super.key,
  });

  /// Content on the pane; an opaque child simply covers it.
  final Widget child;

  /// Command owning the whole pane, absent on one that only holds others.
  final VoidCallback? onTap;

  /// Accent the pane is coloured with, clear when absent.
  final Color? tint;

  /// Corner radius.
  final double radius;

  @override
  /// Blurs lightly and inside its own shape only, which keeps it cheap.
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    final tint = this.tint;
    final pane = AppSurfaces.of(context).tile.withValues(alpha: 0.5);
    // A light accent is laid on thinner, or light words would sink into it.
    final strength = tint == null ? 0 : 1 - tint.computeLuminance() * 0.3;
    Color over(double alpha) => tint == null
        ? pane
        : Color.alphaBlend(tint.withValues(alpha: alpha * strength), pane);
    return ClipRRect(
      borderRadius: corners,
      child: BackdropFilter.grouped(
        filter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[over(0.52), over(0.38)],
            ),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: corners,
              border: Border.all(
                width: 1.5,
                color: (tint ?? AppTheme.light).withValues(
                  alpha: tint == null ? 0.26 : 0.9,
                ),
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
