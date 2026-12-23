import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/story_pdf_geometry.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/core/export/story_pdf_text_fit.dart';

/// Every letter is half as wide as the type is tall.
double _measure(String text, double size) => text.runes.length * size * 0.5;

void main() {
  const fitter = ProseFitter(measure: _measure, lineHeight: 1.5, safety: 1);
  const sentence = 'The little hero walked along the quiet river. ';

  group('ProseFitter', () {
    test('short prose keeps the largest size', () {
      final fit = fitter.fit(
        'Hello there.',
        width: 300,
        height: 200,
        maxFontSize: 16,
        minFontSize: 11,
      );

      expect(fit.fontSize, 16);
      expect(fit.passages, <String>['Hello there.']);
    });

    test('longer prose shrinks, but not below the minimum', () {
      final text = sentence * 6;
      final fit = fitter.fit(
        text,
        width: 300,
        height: fitter.heightOf(text, 12, 300),
        maxFontSize: 16,
        minFontSize: 11,
      );

      expect(fit.passages, hasLength(1));
      expect(fit.fontSize, lessThan(16));
      expect(fit.fontSize, greaterThanOrEqualTo(11));
    });

    test('prose that cannot fit flows on, every word kept in order', () {
      final text = List.generate(
        40,
        (i) => 'Sentence number $i goes on for a while.',
      ).join(' ');
      final fit = fitter.fit(
        text,
        width: 300,
        height: 150,
        maxFontSize: 16,
        minFontSize: 11,
      );

      expect(fit.fontSize, 11);
      expect(fit.passages.length, greaterThan(1));
      expect(fit.passages.join(' ').split(RegExp(r'\s+')), text.split(' '));
      for (final passage in fit.passages) {
        expect(
          fitter.heightOf(passage, fit.fontSize, 300),
          lessThanOrEqualTo(150),
        );
        // Each part but the last ends at the end of a sentence.
        if (passage != fit.passages.last) expect(passage.endsWith('.'), isTrue);
      }
    });

    test('the first page may have less room than the pages after it', () {
      final text = sentence * 30;
      final fit = fitter.fit(
        text,
        width: 300,
        height: 300,
        firstHeight: 60,
        maxFontSize: 16,
        minFontSize: 11,
      );

      expect(
        fitter.heightOf(fit.passages.first, 11, 300),
        lessThanOrEqualTo(60),
      );
      expect(fit.passages.length, greaterThan(1));
    });

    test(
      'an unbroken run of letters still terminates and keeps every letter',
      () {
        final run = 'x' * 3000;
        final parts = fitter.split(run, 12, 200, 100);

        expect(parts.join(), run);
        expect(parts.length, greaterThan(1));
      },
    );

    test('keeps a paragraph break as a line', () {
      expect(fitter.linesOf('One.\nTwo.', 12, 300), 2);
    });
  });

  group('PdfPageGeometry', () {
    test('papers have their real sizes', () {
      final a4 = PdfPageGeometry.forPaper(PdfPaper.a4);
      final a5 = PdfPageGeometry.forPaper(PdfPaper.a5);
      final square = PdfPageGeometry.forPaper(PdfPaper.square);

      expect(a4.width, closeTo(595.3, 0.1));
      expect(a4.height, closeTo(841.9, 0.1));
      expect(a5.width, closeTo(419.5, 0.1));
      expect(a5.height, closeTo(595.3, 0.1));
      expect(square.width, square.height);
      expect(
        PdfPageGeometry.forPaper(PdfPaper.a4, landscape: true).isLandscape,
        isTrue,
      );
      expect(a4.turned.width, a4.height);
    });

    test('type scales down on a small sheet, never below four fifths', () {
      expect(
        PdfPageGeometry.forPaper(PdfPaper.a4).typeScale,
        closeTo(1, 0.001),
      );
      final a5 = PdfPageGeometry.forPaper(PdfPaper.a5).typeScale;
      expect(a5, lessThan(1));
      expect(a5, greaterThanOrEqualTo(0.8));
    });

    test('text sizes are ordered', () {
      expect(textSizeFactor(PdfTextSize.small), lessThan(1));
      expect(textSizeFactor(PdfTextSize.medium), 1);
      expect(textSizeFactor(PdfTextSize.large), greaterThan(1));
    });
  });

  group('StoryPdfOptions layout choices', () {
    test('default to today\'s book', () {
      const options = StoryPdfOptions();

      expect(options.isClassicDefault, isTrue);
      expect(options.printsBooklet, isFalse);
    });

    test('a booklet is not offered for sideways pages', () {
      const options = StoryPdfOptions(
        booklet: true,
        layout: PdfLayoutStyle.landscapeSpread,
      );

      expect(options.printsBooklet, isFalse);
      expect(
        options.copyWith(layout: PdfLayoutStyle.bedtime).printsBooklet,
        isTrue,
      );
    });

    test('are part of equality and copying', () {
      const a = StoryPdfOptions();

      expect(a.copyWith(paper: PdfPaper.a5), isNot(a));
      expect(
        a.copyWith(fileQuality: PdfFileQuality.smallerFile).isClassicDefault,
        isTrue,
        reason: 'file size does not change the pages',
      );
      expect(a.copyWith(textSize: PdfTextSize.large).isClassicDefault, isFalse);
      expect(
        a.copyWith(paper: PdfPaper.a5).hashCode,
        a.copyWith(paper: PdfPaper.a5).hashCode,
      );
    });
  });
}
