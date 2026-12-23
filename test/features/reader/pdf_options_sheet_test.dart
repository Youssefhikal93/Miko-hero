import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/export/story_pdf_options.dart';
import 'package:miko_hero/features/reader/pdf_options_sheet.dart';
import 'package:miko_hero/l10n/app_localizations.dart';

/// The options sheet as a value round-trip, with nothing else on screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('going straight on returns the defaults', (tester) async {
    final answer = await _ask(
      tester,
      canIncludePhoto: true,
      drive: (tester) async => tester.tap(find.text('Preview')),
    );

    expect(answer, const StoryPdfOptions());
  });

  testWidgets('the choices come back as the parent set them', (tester) async {
    final answer = await _ask(
      tester,
      canIncludePhoto: true,
      drive: (tester) async {
        await tester.enterText(
          find.byKey(const ValueKey<String>('pdf-dedication')),
          'With love, Grandma',
        );
        for (final label in <String>[
          'Show the date',
          "Include Miko's photo on the cover",
          'Questions to talk about',
          'Activity page',
          'Reading certificate',
        ]) {
          await tester.ensureVisible(find.text(label));
          await tester.tap(find.text(label));
          await tester.pump();
        }
        await tester.ensureVisible(find.text('Preview'));
        await tester.tap(find.text('Preview'));
      },
    );

    expect(
      answer,
      const StoryPdfOptions(
        dedication: 'With love, Grandma',
        showDate: false,
        includeCoverPhoto: true,
        reflectionQuestions: true,
        activityPage: true,
        certificate: true,
      ),
    );
  });

  testWidgets('no photo question without a saved photo', (tester) async {
    await _ask(
      tester,
      canIncludePhoto: false,
      drive: (tester) async {
        expect(find.text("Include Miko's photo on the cover"), findsNothing);
        await tester.tap(find.text('Cancel'));
      },
    );
  });

  testWidgets('cancelling returns nothing', (tester) async {
    final answer = await _ask(
      tester,
      canIncludePhoto: true,
      drive: (tester) async => tester.tap(find.text('Cancel')),
    );

    expect(answer, isNull);
  });

  testWidgets('the message field stops at the printable limit', (tester) async {
    final answer = await _ask(
      tester,
      canIncludePhoto: false,
      drive: (tester) async {
        await tester.enterText(
          find.byKey(const ValueKey<String>('pdf-dedication')),
          'x' * (maxDedicationLength + 30),
        );
        await tester.pump();
        await tester.ensureVisible(find.text('Preview'));
        await tester.tap(find.text('Preview'));
      },
    );

    expect(answer!.dedication.length, maxDedicationLength);
  });

  testWidgets('a layout is chosen from the pictured tiles', (tester) async {
    final answer = await _ask(
      tester,
      canIncludePhoto: false,
      drive: (tester) async {
        for (final layout in PdfLayoutStyle.values) {
          expect(
            find.byKey(ValueKey<String>('pdf-layout-${layout.name}')),
            findsOneWidget,
          );
        }
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf-layout-bedtime')),
        );
        await tester.pump();
        await tester.ensureVisible(find.text('Preview'));
        await tester.tap(find.text('Preview'));
      },
    );

    expect(answer!.layout, PdfLayoutStyle.bedtime);
  });

  testWidgets('print options are folded away until asked for', (tester) async {
    final answer = await _ask(
      tester,
      canIncludePhoto: false,
      drive: (tester) async {
        expect(find.text('More print options'), findsOneWidget);
        expect(find.text('Paper'), findsNothing);
        expect(find.text('Folded booklet'), findsNothing);

        await tester.ensureVisible(find.text('More print options'));
        await tester.tap(find.text('More print options'));
        await tester.pumpAndSettle();
        for (final label in <String>[
          'A5',
          'Large',
          'Smaller file',
          'Folded booklet',
        ]) {
          await tester.ensureVisible(find.text(label));
          await tester.tap(find.text(label));
          await tester.pump();
        }
        // The how-to is one line in plain words.
        expect(find.textContaining('flip on the short edge'), findsOneWidget);
        await tester.ensureVisible(find.text('Preview'));
        await tester.tap(find.text('Preview'));
      },
    );

    expect(answer!.paper, PdfPaper.a5);
    expect(answer.textSize, PdfTextSize.large);
    expect(answer.fileQuality, PdfFileQuality.smallerFile);
    expect(answer.booklet, isTrue);
  });

  testWidgets('a booklet is not offered for sideways pages', (tester) async {
    final answer = await _ask(
      tester,
      canIncludePhoto: false,
      drive: (tester) async {
        await tester.ensureVisible(find.text('More print options'));
        await tester.tap(find.text('More print options'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Folded booklet'));
        await tester.tap(find.text('Folded booklet'));
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('pdf-layout-landscapeSpread')),
        );
        await tester.pump();

        final tile = tester.widget<SwitchListTile>(
          find.byKey(const ValueKey<String>('pdf-booklet')),
        );
        expect(tile.onChanged, isNull);
        expect(tile.value, isFalse);
        expect(find.textContaining('Not available'), findsOneWidget);
        await tester.ensureVisible(find.text('Preview'));
        await tester.tap(find.text('Preview'));
      },
    );

    expect(answer!.printsBooklet, isFalse);
  });

  testWidgets('fits 375 px wide at text scale 2, right to left', (
    tester,
  ) async {
    await _ask(
      tester,
      canIncludePhoto: true,
      locale: const Locale('ar'),
      textScale: 2,
      size: const Size(375, 700),
      drive: (tester) async {
        expect(tester.takeException(), isNull);
        final more = find.byKey(const ValueKey<String>('pdf-more-options'));
        await tester.ensureVisible(more);
        await tester.tap(more);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(5, 5));
      },
    );
    expect(tester.takeException(), isNull);
  });
}

/// Opens the sheet, drives it, and returns what it handed back.
Future<StoryPdfOptions?> _ask(
  WidgetTester tester, {
  required bool canIncludePhoto,
  required Future<void> Function(WidgetTester tester) drive,
  Locale locale = const Locale('en'),
  double textScale = 1,
  Size size = const Size(800, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  Future<StoryPdfOptions?>? answer;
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
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => answer = showPdfOptionsSheet(
              context,
              current: const StoryPdfOptions(),
              heroName: 'Miko',
              canIncludePhoto: canIncludePhoto,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await drive(tester);
  await tester.pumpAndSettle();
  return answer;
}
