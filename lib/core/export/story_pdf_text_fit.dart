import 'dart:math' as math;

/// Width in points of [text] set at [fontSize].
typedef PdfTextMeasure = double Function(String text, double fontSize);

/// Prose arranged to fit a box: one size and the passages to print.
class ProseFit {
  /// Creates a fit result.
  const ProseFit({required this.fontSize, required this.passages});

  /// Type size, in points, every passage is printed at.
  final double fontSize;

  /// The prose cut into parts that each fit the box; one part when it all fits.
  final List<String> passages;
}

/// Decides how story words fit a page without ever cutting them off.
///
/// The words are first set as large as the page allows; when they do not fit
/// they shrink, but not below [minFontSize]; when even that is too much the
/// prose flows on to further pages, cut after a sentence where there is one and
/// between two words otherwise. Measurement is a plain function so the logic is
/// tested without fonts or a PDF.
class ProseFitter {
  /// Creates a fitter that measures with [measure].
  ///
  /// [lineHeight] is the line step as a multiple of the type size.
  /// [safety] widens every measured word, so an estimate that is a little
  /// short (shaped Arabic, for one) still leaves the words room.
  const ProseFitter({
    required this.measure,
    this.lineHeight = 1.55,
    this.safety = 1.06,
  });

  /// How wide a string prints.
  final PdfTextMeasure measure;

  /// Line step as a multiple of the type size.
  final double lineHeight;

  /// Factor applied to every measured width.
  final double safety;

  /// Number of lines [text] takes at [fontSize] in a column [width] wide.
  int linesOf(String text, double fontSize, double width) {
    if (width <= 0) return 1 << 20;
    final space = measure(' ', fontSize) * safety;
    var lines = 0;
    for (final paragraph in text.split('\n')) {
      final words = paragraph.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
      if (words.isEmpty) {
        lines += 1;
        continue;
      }
      var used = 0.0;
      var paragraphLines = 1;
      for (final word in words) {
        final size = measure(word, fontSize) * safety;
        if (size > width) {
          // A word wider than the column is broken across lines.
          if (used > 0) paragraphLines += 1;
          paragraphLines += (size / width).ceil() - 1;
          used = size % width;
          continue;
        }
        if (used == 0) {
          used = size;
        } else if (used + space + size <= width) {
          used += space + size;
        } else {
          paragraphLines += 1;
          used = size;
        }
      }
      lines += paragraphLines;
    }
    return lines;
  }

  /// Height [text] needs at [fontSize] in a column [width] wide.
  double heightOf(String text, double fontSize, double width) {
    return linesOf(text, fontSize, width) * fontSize * lineHeight;
  }

  /// Fits [text] to a column [width] wide: [firstHeight] tall on the first
  /// page and [height] tall on every page that follows it.
  ProseFit fit(
    String text, {
    required double width,
    required double height,
    required double maxFontSize,
    required double minFontSize,
    double? firstHeight,
  }) {
    final prose = text.trim();
    final first = firstHeight ?? height;
    var size = maxFontSize;
    while (size >= minFontSize - 0.001) {
      if (heightOf(prose, size, width) <= first) {
        return ProseFit(fontSize: size, passages: <String>[prose]);
      }
      size -= 0.5;
    }
    return ProseFit(
      fontSize: minFontSize,
      passages: split(prose, minFontSize, width, height, firstHeight: first),
    );
  }

  /// Cuts [text] into parts that each fit a column [width] wide and [height]
  /// tall at [fontSize] ([firstHeight] for the first part). Always returns at
  /// least one part, and the parts hold every word of [text] in order.
  List<String> split(
    String text,
    double fontSize,
    double width,
    double height, {
    double? firstHeight,
  }) {
    final parts = <String>[];
    var rest = text.trim();
    while (rest.isNotEmpty &&
        heightOf(rest, fontSize, width) >
            (parts.isEmpty ? firstHeight ?? height : height)) {
      final cut = _largestPrefix(
        rest,
        fontSize,
        width,
        parts.isEmpty ? firstHeight ?? height : height,
      );
      parts.add(rest.substring(0, cut).trim());
      rest = rest.substring(cut).trim();
    }
    if (rest.isNotEmpty || parts.isEmpty) parts.add(rest);
    return parts;
  }

  static final _sentenceEnd = RegExp(r'[.!?؟…"”»](?=\s)');

  /// Length of the longest start of [text] that fits, ending after a sentence
  /// when one ends inside it and otherwise between two words. Always at least
  /// one word, so splitting cannot stall.
  int _largestPrefix(
    String text,
    double fontSize,
    double width,
    double height,
  ) {
    var low = 1;
    var high = text.length;
    // Largest length whose prefix fits; heights only grow with length.
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (heightOf(text.substring(0, mid), fontSize, width) <= height) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    final head = text.substring(0, low);
    final sentence = head.lastIndexOf(_sentenceEnd);
    if (sentence > head.length ~/ 3) return sentence + 1;
    final word = head.lastIndexOf(RegExp(r'\s'));
    if (word > 0) return word;
    // One unbroken run: take what fits, but at least one character.
    return math.max(1, low);
  }
}
