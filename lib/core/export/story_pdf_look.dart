import 'package:miko_hero/core/export/story_pdf_layout.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:pdf/pdf.dart';

/// The colours and line weights one page layout prints with.
///
/// Classic, full art and landscape spread keep the colours of the story's
/// illustration style; bedtime and low ink have palettes of their own.
class PdfLook {
  /// Creates a look from explicit values.
  const PdfLook({
    required this.palette,
    required this.corner,
    required this.line,
    required this.filled,
    required this.typeBoost,
    required this.pictureShare,
  });

  /// The look [layout] prints with, over the story's own [base] palette.
  factory PdfLook.of(PdfLayoutStyle layout, StoryPdfPalette base) {
    return switch (layout) {
      PdfLayoutStyle.bedtime => const PdfLook(
        palette: StoryPdfPalette(
          wash: PdfColor.fromInt(0xFF161B33),
          panel: PdfColor.fromInt(0xFF222850),
          accent: PdfColor.fromInt(0xFFF2C46D),
          ink: PdfColor.fromInt(0xFFF3EBDD),
          soft: PdfColor.fromInt(0xFF3B4470),
          onAccent: PdfColor.fromInt(0xFF161B33),
        ),
        corner: 24,
        line: 1,
        filled: true,
        typeBoost: 1.15,
        pictureShare: 0.5,
      ),
      PdfLayoutStyle.lowInk => const PdfLook(
        palette: StoryPdfPalette(
          wash: PdfColor.fromInt(0xFFFFFFFF),
          panel: PdfColor.fromInt(0xFFFFFFFF),
          accent: PdfColor.fromInt(0xFF444444),
          ink: PdfColor.fromInt(0xFF1A1A1A),
          soft: PdfColor.fromInt(0xFF9A9A9A),
          onAccent: PdfColor.fromInt(0xFFFFFFFF),
        ),
        corner: 12,
        line: 0.5,
        filled: false,
        typeBoost: 1.0,
        pictureShare: 0.5,
      ),
      _ => PdfLook(
        palette: base,
        corner: 20,
        line: 1.2,
        filled: true,
        typeBoost: 1.0,
        pictureShare: 0.62,
      ),
    };
  }

  /// The colours.
  final StoryPdfPalette palette;

  /// Corner radius of framed pictures and panels.
  final double corner;

  /// Width of the thin lines around pictures and panels.
  final double line;

  /// Whether panels and badges are filled with colour (false saves ink).
  final bool filled;

  /// Extra size of the story words, as a multiple.
  final double typeBoost;

  /// Largest share of a page body a picture may take above its words.
  final double pictureShare;
}
