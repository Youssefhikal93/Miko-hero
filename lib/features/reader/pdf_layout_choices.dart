import 'package:flutter/material.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// Shows the five page layouts as small pictures of a page, one to choose.
///
/// A parent picks by looking, not by reading: each tile draws a miniature of
/// the page it makes, with its name underneath. Tiles are large touch targets
/// and wrap onto more rows on a narrow screen or at a large text size.
class PdfLayoutChoices extends StatelessWidget {
  /// Creates the picker showing [selected] and reporting taps to [onChanged].
  const PdfLayoutChoices({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// The layout currently chosen.
  final PdfLayoutStyle selected;

  /// Called with the layout the parent tapped.
  final ValueChanged<PdfLayoutStyle> onChanged;

  String _label(AppLocalizations text, PdfLayoutStyle layout) {
    return switch (layout) {
      PdfLayoutStyle.classic => text.pdfLayoutClassic,
      PdfLayoutStyle.fullArt => text.pdfLayoutFullArt,
      PdfLayoutStyle.landscapeSpread => text.pdfLayoutSpread,
      PdfLayoutStyle.bedtime => text.pdfLayoutBedtime,
      PdfLayoutStyle.lowInk => text.pdfLayoutLowInk,
    };
  }

  @override
  /// Lays the tiles out in a wrapping row.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: <Widget>[
        for (final layout in PdfLayoutStyle.values)
          _LayoutTile(
            key: ValueKey<String>('pdf-layout-${layout.name}'),
            layout: layout,
            label: _label(text, layout),
            selected: layout == selected,
            onTap: () => onChanged(layout),
          ),
      ],
    );
  }
}

/// One tile: a miniature page and its name.
class _LayoutTile extends StatelessWidget {
  const _LayoutTile({
    required this.layout,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final PdfLayoutStyle layout;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  /// Draws the miniature with a thicker frame when it is the chosen one.
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 3 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 96, maxWidth: 112),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: 64,
                    height: 72,
                    child: CustomPaint(painter: _PagePainter(layout, scheme)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the miniature of one layout from the theme's own colours.
class _PagePainter extends CustomPainter {
  const _PagePainter(this.layout, this.scheme);

  final PdfLayoutStyle layout;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final sideways = layout == PdfLayoutStyle.landscapeSpread;
    final dark = layout == PdfLayoutStyle.bedtime;
    final outline = layout == PdfLayoutStyle.lowInk;
    final page = sideways
        ? Rect.fromLTWH(0, size.height * 0.18, size.width, size.height * 0.64)
        : Offset.zero & size;
    final paper = dark ? scheme.inverseSurface : scheme.surface;
    final ink = dark ? scheme.onInverseSurface : scheme.onSurfaceVariant;
    final art = dark ? scheme.inversePrimary : scheme.primary;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = outline ? 1 : 1.5
      ..color = scheme.outline;
    final fill = Paint()..color = paper;
    final pageShape = RRect.fromRectAndRadius(page, const Radius.circular(6));
    canvas
      ..drawRRect(pageShape, fill)
      ..drawRRect(pageShape, edge);

    Rect inner(double l, double t, double r, double b) => Rect.fromLTRB(
      page.left + page.width * l,
      page.top + page.height * t,
      page.left + page.width * r,
      page.top + page.height * b,
    );
    void picture(Rect rect) {
      final shape = RRect.fromRectAndRadius(rect, const Radius.circular(3));
      if (outline) {
        canvas
          ..drawRRect(shape, edge)
          ..drawLine(rect.topLeft, rect.bottomRight, edge)
          ..drawLine(rect.topRight, rect.bottomLeft, edge);
      } else {
        canvas.drawRRect(shape, Paint()..color = art);
      }
    }

    void lines(Rect rect, int count) {
      final line = Paint()
        ..strokeWidth = outline ? 1 : 2
        ..strokeCap = StrokeCap.round
        ..color = ink;
      for (var i = 0; i < count; i++) {
        final y = rect.top + (i + 0.5) * rect.height / count;
        final end = i == count - 1
            ? rect.right - rect.width * 0.35
            : rect.right;
        canvas.drawLine(Offset(rect.left, y), Offset(end, y), line);
      }
    }

    switch (layout) {
      case PdfLayoutStyle.classic:
      case PdfLayoutStyle.bedtime:
      case PdfLayoutStyle.lowInk:
        picture(inner(0.12, 0.1, 0.88, 0.58));
        lines(inner(0.16, 0.66, 0.84, 0.88), 3);
      case PdfLayoutStyle.fullArt:
        picture(inner(0.0, 0.0, 1.0, 1.0));
        final panel = inner(0.1, 0.64, 0.9, 0.92);
        canvas.drawRRect(
          RRect.fromRectAndRadius(panel, const Radius.circular(4)),
          Paint()..color = scheme.surface,
        );
        lines(panel.deflate(4), 2);
      case PdfLayoutStyle.landscapeSpread:
        picture(inner(0.06, 0.12, 0.54, 0.88));
        lines(inner(0.6, 0.25, 0.94, 0.75), 4);
    }
  }

  @override
  bool shouldRepaint(_PagePainter old) =>
      old.layout != layout || old.scheme != scheme;
}
