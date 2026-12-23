import 'dart:math' as math;

import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:pdf/pdf.dart';

/// Points in one millimetre, as the PDF format counts them.
const double _pointsPerMm = 72 / 25.4;

/// How tall the short side of an A4 sheet is, the size type was designed for.
const double _referenceShortSide = 595.28;

/// The size of one printed page and every measurement that follows from it.
///
/// Every layout builder asks this for room instead of using A4 numbers, which
/// is what lets one set of builders serve A4, A5 and square pages, upright or
/// sideways. Pure arithmetic, so it is tested without rendering anything.
class PdfPageGeometry {
  /// A page of [width] by [height] points.
  const PdfPageGeometry({required this.width, required this.height});

  /// The page for [paper], sideways when [landscape].
  factory PdfPageGeometry.forPaper(PdfPaper paper, {bool landscape = false}) {
    final (short, long) = switch (paper) {
      PdfPaper.a4 => (210 * _pointsPerMm, 297 * _pointsPerMm),
      PdfPaper.a5 => (148 * _pointsPerMm, 210 * _pointsPerMm),
      PdfPaper.square => (210 * _pointsPerMm, 210 * _pointsPerMm),
    };
    return landscape
        ? PdfPageGeometry(width: long, height: short)
        : PdfPageGeometry(width: short, height: long);
  }

  /// Page width in points.
  final double width;

  /// Page height in points.
  final double height;

  /// The page as a PDF page format with no margin of its own.
  PdfPageFormat get format => PdfPageFormat(width, height);

  /// Whether the page is wider than it is tall.
  bool get isLandscape => width > height;

  /// Empty edge around the content of an ordinary page.
  double get margin => math.min(width, height) * 0.068;

  /// Extra room kept on the side a booklet is folded and bound, in points.
  double get bindingInset => math.min(width, height) * 0.045;

  /// Scale of type against an A4 page: a smaller sheet sets slightly smaller
  /// letters, never less than four fifths of the A4 size.
  double get typeScale =>
      math.sqrt(math.min(width, height) / _referenceShortSide).clamp(0.8, 1.0);

  /// The same page with its sides swapped.
  PdfPageGeometry get turned => PdfPageGeometry(width: height, height: width);
}

/// How much larger or smaller the story words print for a text-size choice.
double textSizeFactor(PdfTextSize size) {
  return switch (size) {
    PdfTextSize.small => 0.88,
    PdfTextSize.medium => 1.0,
    PdfTextSize.large => 1.2,
  };
}
