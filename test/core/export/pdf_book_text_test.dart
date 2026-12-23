import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/pdf_book_text.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Prints [text] and returns the drawn pieces, left to right.
Future<List<String>> _drawn(String text, {required bool rtl}) async {
  pw.Font font(String name) => pw.Font.ttf(
    File('assets/fonts/$name.ttf').readAsBytesSync().buffer.asByteData(),
  );
  final arabic = font('NotoNaskhArabic-Regular');
  final latin = font('NotoSans-Regular');
  final document = pw.Document(compress: false)
    ..addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(600, 200),
        build: (_) => pw.Directionality(
          textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
          child: PdfBookText(
            text,
            style: pw.TextStyle(
              font: rtl ? arabic : latin,
              fontFallback: <pw.Font>[if (rtl) latin else arabic],
              fontSize: 20,
            ),
          ),
        ),
      ),
    );
  final raw = latin1.decode(await document.save(), allowInvalid: true);
  // Each piece: its x position and its glyph codes, one per letter.
  final pieces = <(double, String)>[
    for (final match in RegExp(
      r'([\d.]+) [\d.]+ Td\s*\[?<([0-9a-f]+)>',
    ).allMatches(raw))
      (double.parse(match.group(1)!), match.group(2)!),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return <String>[for (final piece in pieces) piece.$2];
}

void main() {
  int letters(String codes) => codes.length ~/ 4;

  test('a Latin name on an Arabic page is drawn as one piece', () async {
    final drawn = await _drawn('إلى Nora', rtl: true);

    expect(drawn, hasLength(2));
    expect(letters(drawn.first), 4, reason: 'Nora, left of the Arabic word');
    expect(letters(drawn.last), 3);
  });

  test('a two-word Latin name keeps its order on an Arabic page', () async {
    final drawn = await _drawn('شعر Nora Smithe بالفرح', rtl: true);

    expect(drawn.map(letters), <int>[6, 4, 6, 3]);
  });

  test(
    'an Arabic name on an English page is joined, not spelled out',
    () async {
      final drawn = await _drawn('for ميكو', rtl: false);

      expect(drawn.map(letters), <int>[3, 4]);
    },
  );

  test('a sign no font has is left out instead of printing a box', () async {
    final drawn = await _drawn('مرحبا 🎂', rtl: true);

    expect(drawn, hasLength(1));
  });

  test('tanween moves off the closing alef and nothing else changes', () {
    expect(placeTanween('تنيناً لطيفاً'), 'تنينًا لطيفًا');
    expect(placeTanween('كتابٌ جميلٍ'), 'كتابٌ جميلٍ');
    expect(placeTanween('Nora'), 'Nora');
  });

  test('quotation marks become Arabic ones, unless one has no partner', () {
    expect(arabicQuotes('قالت: "لا تخف" ثم “نعم”'), 'قالت: «لا تخف» ثم «نعم»');
    expect(arabicQuotes('طوله 5" فقط'), 'طوله 5" فقط');
  });
}
