import 'package:bidi/bidi.dart' as bidi;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

final RegExp _latinRun = RegExp(
  r"[A-Za-z\u00C0-\u024F]+(?:[ '\u2019\-.&0-9]*[A-Za-z0-9\u00C0-\u024F]+)*",
);
final RegExp _arabicRun = RegExp(
  r'[\u0600-\u06FF]+(?:[ ،؛]*[\u0600-\u06FF]+)*',
);
final RegExp _space = RegExp(r'\s');
final RegExp _latinLetter = RegExp(r'[A-Za-z\u00C0-\u024F]');
final RegExp _arabicLetter = RegExp(r'[\u0600-\u06FF]');

const Map<String, String> _mirrored = <String, String>{
  '(': ')',
  ')': '(',
  '[': ']',
  ']': '[',
  '{': '}',
  '}': '{',
  '<': '>',
  '>': '<',
  '«': '»',
  '»': '«',
  '‹': '›',
  '›': '‹',
};

/// Moves "two fathas" from a closing alef to the letter before it.
///
/// Both spellings are correct Arabic and mean the same. The PDF renderer cannot
/// lift a mark above a tall letter, so on the alef it prints as a stray "1".
String placeTanween(String value) => value
    .replaceAll('\u0627\u064B', '\u064B\u0627')
    .replaceAll('\u0649\u064B', '\u064B\u0649');

/// Prints quotation marks the Arabic way, «like this».
///
/// The Arabic body face has no other kind, and a mark borrowed from another
/// font can be left alone at the start of the next line.
String arabicQuotes(String value) {
  var text = value.replaceAll('“', '«').replaceAll('”', '»');
  if ('"'.allMatches(text).length.isEven) {
    var opens = false;
    text = text.replaceAllMapped('"', (_) => (opens = !opens) ? '«' : '»');
  }
  return text;
}

/// Book text that mixes scripts safely, used instead of [pw.Text].
///
/// The `pdf` package sets every letter missing from a font on its own, from the
/// right on an Arabic page, so "Nora" inside an Arabic sentence came out as
/// "aroN". This keeps a run of the other script together in a font that has all
/// of it, mirrors brackets borrowed from another font, and leaves out signs no
/// bundled font can draw (an emoji, for one) instead of printing an empty box.
class PdfBookText extends pw.StatelessWidget {
  /// Creates the text; the parameters are those of [pw.Text].
  PdfBookText(this.value, {this.style, this.textAlign});

  /// The words to print.
  final String value;

  /// Style merged over the page's own.
  final pw.TextStyle? style;

  /// Horizontal alignment.
  final pw.TextAlign? textAlign;

  @override
  /// Splits the words into runs of one font each.
  pw.Widget build(pw.Context context) {
    final merged = pw.Theme.of(context).defaultTextStyle.merge(style);
    final rtl = pw.Directionality.of(context) == pw.TextDirection.rtl;
    var text = placeTanween(value);
    final fonts = <pw.Font>[?merged.font, ...merged.fontFallback];
    final loaded = <PdfFont>[for (final font in fonts) font.getFont(context)];

    bool has(int index, String run) => run.runes.every(
      (rune) =>
          _space.hasMatch(String.fromCharCode(rune)) ||
          loaded[index].isRuneSupported(rune),
    );
    final latin = _latinLetter.hasMatch(text);
    final arabic = _arabicLetter.hasMatch(text);
    if (rtl && arabic) text = arabicQuotes(text);
    if (loaded.isEmpty || (has(0, text) && !(rtl && latin))) {
      return pw.Text(text, style: style, textAlign: textAlign);
    }
    if (rtl && latin && !arabic) {
      // Words in Latin letters only read left to right, also on this page.
      return pw.Directionality(
        textDirection: pw.TextDirection.ltr,
        child: PdfBookText(
          text,
          style: style,
          textAlign: textAlign == null || textAlign == pw.TextAlign.start
              ? pw.TextAlign.right
              : textAlign,
        ),
      );
    }

    final spans = <pw.TextSpan>[];
    final plain = StringBuffer();
    void flush() {
      if (plain.isEmpty) return;
      final run = plain.toString();
      plain.clear();
      // The renderer turns the word order of a run without letters around; on
      // an Arabic page that would put the space on the wrong side of a comma.
      final letterless = rtl && !_arabicLetter.hasMatch(run);
      spans.add(
        pw.TextSpan(text: letterless ? run.split(' ').reversed.join(' ') : run),
      );
    }

    void add(int font, String run) {
      flush();
      final face = fonts[font];
      spans.add(
        pw.TextSpan(
          text: run,
          style: merged.copyWith(
            font: face,
            fontNormal: face,
            fontBold: face,
            fontItalic: face,
            fontBoldItalic: face,
          ),
        ),
      );
    }

    int fontFor(String run) {
      for (var i = 0; i < loaded.length; i++) {
        if (has(i, run)) return i;
      }
      return -1;
    }

    final other = rtl ? _latinRun : _arabicRun;
    var dropped = false;
    var index = 0;
    while (index < text.length) {
      final match = other.matchAsPrefix(text, index);
      if (match != null) {
        final run = match.group(0)!;
        // On a left-to-right page nothing else joins and turns Arabic letters.
        final shaped = rtl ? run : _shape(run);
        final font = fontFor(shaped);
        if (font >= 0) {
          add(font, shaped);
          index = match.end;
          continue;
        }
      }
      final letter = String.fromCharCode(text.substring(index).runes.first);
      index += letter.length;
      if (has(0, letter)) {
        // A left-out sign must not leave its two spaces behind.
        if (!dropped || letter != ' ') plain.write(letter);
        dropped = false;
        continue;
      }
      final font = fontFor(letter);
      dropped = font < 0;
      if (font >= 0) add(font, rtl ? _mirrored[letter] ?? letter : letter);
    }
    flush();
    return pw.RichText(
      textAlign: textAlign,
      text: pw.TextSpan(style: style, children: spans),
    );
  }

  static String _shape(String run) {
    return bidi.BidiString.fromLogical(run).paragraphs
        .map((paragraph) => String.fromCharCodes(paragraph.bidiText))
        .join();
  }
}
