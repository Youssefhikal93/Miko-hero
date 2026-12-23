import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/prepared_pdf.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/pdf_preview_page.dart';

/// Proves the preview step: it shows the prepared bytes, names pages with no
/// picture, makes the text-only save explicit, and writes nothing on cancel.
void main() {
  testWidgets('a complete book offers a plain save of the same bytes', (
    tester,
  ) async {
    final saved = <PreparedPdf>[];
    final pdf = _pdf();
    PreparedPdf? viewed;
    await _open(tester, pdf, saved, onView: (shown) => viewed = shown);

    expect(viewed, same(pdf));
    expect(find.text('Save PDF'), findsOneWidget);
    expect(find.text('Save with words only'), findsNothing);
    expect(find.textContaining('not encrypted'), findsOneWidget);

    await tester.tap(find.text('Save PDF'));
    await tester.pumpAndSettle();

    expect(saved.single, same(pdf));
  });

  testWidgets('missing pictures are listed and the save is explicit', (
    tester,
  ) async {
    final saved = <PreparedPdf>[];
    await _open(
      tester,
      _pdf(
        gaps: const <PdfPictureGap>[
          PdfPictureGap(pageNumber: 2, reason: PdfPictureGapReason.missing),
          PdfPictureGap(pageNumber: 5, reason: PdfPictureGapReason.unreadable),
        ],
      ),
      saved,
      textScale: 2,
    );

    expect(find.text('2 pages have no picture'), findsOneWidget);
    expect(find.text('Pages: 2, 5'), findsOneWidget);
    expect(find.text('Save PDF'), findsNothing);

    await tester.tap(find.text('Save with words only'));
    await tester.pumpAndSettle();
    expect(saved, hasLength(1));
  });

  testWidgets('cancel writes nothing and the ticket-85 hook can add a button', (
    tester,
  ) async {
    final saved = <PreparedPdf>[];
    await _open(
      tester,
      _pdf(
        gaps: const <PdfPictureGap>[
          PdfPictureGap(pageNumber: 1, reason: PdfPictureGapReason.missing),
        ],
      ),
      saved,
      gapAction: (context, gaps) => const Text('Draw it'),
    );

    expect(find.text('Draw it'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(saved, isEmpty);
    expect(find.byType(PdfPreviewPage), findsNothing);
  });

  testWidgets('a cancelled save dialog keeps the preview open', (tester) async {
    final pdf = _pdf();
    await _open(tester, pdf, <PreparedPdf>[], saveResult: false);

    await tester.tap(find.text('Save PDF'));
    await tester.pumpAndSettle();

    expect(find.byType(PdfPreviewPage), findsOneWidget);
  });

  testWidgets('a viewer that fails still allows saving, in Arabic', (
    tester,
  ) async {
    await _open(
      tester,
      _pdf(),
      <PreparedPdf>[],
      locale: const Locale('ar'),
      viewerFails: true,
    );

    expect(find.textContaining('PDF'), findsWidgets);
    expect(tester.takeException(), isNull);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}

PreparedPdf _pdf({List<PdfPictureGap> gaps = const <PdfPictureGap>[]}) {
  return PreparedPdf(
    bytes: Uint8List.fromList(<int>[37, 80, 68, 70]),
    fileName: 'Moon Fox.pdf',
    title: 'Moon Fox',
    gaps: gaps,
  );
}

/// Opens the preview over a home page so popping is observable.
Future<void> _open(
  WidgetTester tester,
  PreparedPdf pdf,
  List<PreparedPdf> saved, {
  bool saveResult = true,
  double textScale = 1,
  Locale locale = const Locale('en'),
  bool viewerFails = false,
  void Function(PreparedPdf)? onView,
  Widget Function(BuildContext, List<PdfPictureGap>)? gapAction,
}) async {
  tester.view.physicalSize = const Size(375, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var reported = false;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<bool>(
              builder: (_) => PdfPreviewPage(
                pdf: pdf,
                gapActionBuilder: gapAction,
                viewerBuilder: (context, shown, onLoaded) {
                  onView?.call(shown);
                  if (!reported) {
                    reported = true;
                    Future.microtask(() => onLoaded(!viewerFails));
                  }
                  return const ColoredBox(color: Colors.grey);
                },
                onSave: (prepared) async {
                  saved.add(prepared);
                  return saveResult;
                },
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}
