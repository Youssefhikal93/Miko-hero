import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/narration/narration_options.dart';
import 'package:miko_hero/core/narration/narration_service.dart';
import 'package:miko_hero/features/reader/reader_page_picker.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/l10n/app_localizations_ar.dart';
import 'package:miko_hero/shared/hero_face.dart';

import '../../support/seeded_device.dart';

/// Verifies the reader for right-to-left, large type, still motion, narration
/// and keyboard or screen-reader use while its buttons are hidden.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ar = AppLocalizationsAr();

  Future<void> seed({Locale? locale}) => seedDevice(
    profiles: <ChildProfile>[child()],
    stories: <StoryBook>[_story()],
    activeProfileId: 'miko',
    locale: locale,
  );

  testWidgets('bedtime prose keeps a readable contrast on its page', (
    tester,
  ) async {
    expect(
      _contrast(AppTheme.bedtimeProse, AppTheme.bedtimeSurface),
      greaterThanOrEqualTo(4.5),
    );
  });

  group('Arabic interface', () {
    setUp(() => seed(locale: const Locale('ar')));

    testWidgets('pages, arrows, picker and exit follow right to left', (
      tester,
    ) async {
      await pumpApp(tester, route: '/story/story-1');
      expect(
        Directionality.of(tester.element(find.byType(PageView))),
        TextDirection.rtl,
      );
      // Page one sits at the right; swiping toward the right turns forward.
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text(ar.pageProgress(2, 4)), findsOneWidget);

      // In right-to-left the left arrow is "forward".
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text(ar.pageProgress(3, 4)), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text(ar.pageProgress(2, 4)), findsOneWidget);

      // The exit is on screen, tappable, and on the end side away from the hero.
      final close = tester.getCenter(find.byTooltip(ar.close));
      expect(close.dx, inInclusiveRange(0, 800));
      final hero = tester.getCenter(find.byType(HeroFace).first);
      expect(hero.dx, greaterThan(close.dx));

      await tester.tap(find.byTooltip(ar.choosePage));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('page-thumbnail-3')));
      await tester.pumpAndSettle();
      expect(find.text(ar.pageProgress(4, 4)), findsOneWidget);
    });
  });

  group('phone at 375 px and text scale 2', () {
    setUp(() => seed());

    testWidgets('fits without overflow and every tool stays on screen', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(375, 800)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpApp(tester, route: '/story/story-1');

      expect(tester.takeException(), isNull);
      for (final tooltip in <String>[
        'Close',
        'Hide the buttons',
        'Bedtime mode',
        'Previous',
        'Next',
        'Reading speed',
        'Sleep timer',
        'Choose a page',
        'Text size',
        'Save PDF',
        'Make a coloring book',
      ]) {
        final rect = tester.getRect(find.byTooltip(tooltip));
        expect(rect.left, greaterThanOrEqualTo(0), reason: tooltip);
        expect(rect.right, lessThanOrEqualTo(375), reason: tooltip);
        expect(rect.bottom, lessThanOrEqualTo(800), reason: tooltip);
      }
      await tester.tap(find.byTooltip('Choose a page'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('reduced motion', () {
    setUp(() => seed());

    testWidgets('a page turn lands at once and the picker does not slide', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pumpApp(tester, route: '/story/story-1');

      await tester.tap(find.byTooltip('Next'));
      await tester.pump();
      expect(find.text('Page 2 of 4'), findsOneWidget);

      await tester.tap(find.byTooltip('Choose a page'));
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('page-thumbnail-3')),
        findsOneWidget,
      );
      expect(
        tester
            .getTopLeft(find.byKey(const ValueKey<String>('page-thumbnail-3')))
            .dy,
        lessThan(800),
      );
    });
  });

  group('exit and tap behaviour while the buttons are hidden', () {
    setUp(() => seed());

    testWidgets('the exit has a label and is reached with the keyboard', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester, route: '/story/story-1');
      await tester.tap(find.byTooltip('Hide the buttons'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Close'), findsWidgets);

      var reached = false;
      for (var i = 0; i < 6 && !reached; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focus = FocusManager.instance.primaryFocus?.context;
        reached =
            focus != null &&
                find
                    .descendant(
                      of: find.byTooltip('Close'),
                      matching: find.byWidget(focus.widget),
                    )
                    .evaluate()
                    .isNotEmpty ||
            (focus != null &&
                find
                    .ancestor(
                      of: find.byWidget(focus.widget),
                      matching: find.byTooltip('Close'),
                    )
                    .evaluate()
                    .isNotEmpty);
      }
      expect(reached, isTrue);
      semantics.dispose();
    });

    testWidgets('a swipe over the prose turns the page and keeps it hidden', (
      tester,
    ) async {
      await pumpApp(tester, route: '/story/story-1');
      await tester.tap(find.byTooltip('Hide the buttons'));
      await tester.pumpAndSettle();

      await tester.fling(
        find.byKey(const ValueKey<String>('story-prose')),
        const Offset(-400, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('Read to me'), findsNothing);
      await tester.tap(find.byTooltip('Show the buttons'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2 of 4'), findsOneWidget);
    });
  });

  group('narration', () {
    setUp(() => seed());

    testWidgets('highlights the right sentence after a jump and while hidden', (
      tester,
    ) async {
      final voice = _FakeVoice();
      await pumpApp(
        tester,
        route: '/story/story-1',
        overrides: [narrationServiceProvider.overrideWithValue(voice)],
      );
      await tester.tap(find.byTooltip('Choose a page'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('page-thumbnail-2')));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Play narration'));
      await tester.pumpAndSettle();
      expect(_highlighted(tester), 'Third one.');

      await tester.tap(find.byTooltip('Hide the buttons'));
      await tester.pumpAndSettle();
      voice.finishUtterance();
      await tester.pumpAndSettle();
      expect(_highlighted(tester), 'Third two.');
    });
  });

  group('zoomed picture', () {
    testWidgets('closes with Escape and with the back button', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showPictureZoom(context, _png),
              child: const Text('open'),
            ),
          ),
        ),
      );
      for (final close in <Future<void> Function()>[
        () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
        () async => tester.binding.handlePopRoute(),
      ]) {
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('picture-zoom')),
          findsOneWidget,
        );
        await close();
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('picture-zoom')),
          findsNothing,
        );
      }
    });
  });
}

/// WCAG contrast ratio of [a] on [b].
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// A one-pixel transparent PNG.
final Uint8List _png = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xFF, 0xFF, 0x3F,
  0x00, 0x05, 0xFE, 0x02, 0xFE, 0xA7, 0x35, 0x81, 0x84, 0x00, 0x00, 0x00,
  0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// Four pages whose sentences are easy to tell apart.
StoryBook _story() {
  return book(
    profileId: 'miko',
    pages: <StoryPage>[
      for (final n in <String>['First', 'Second', 'Third', 'Fourth'].indexed)
        storyPage(n.$1 + 1, '${n.$2} one. ${n.$2} two.'),
    ],
  );
}

String? _highlighted(WidgetTester tester) {
  final prose = tester.widget<Text>(
    find.byKey(const ValueKey<String>('story-prose')),
  );
  String? highlighted;
  prose.textSpan?.visitChildren((span) {
    if (span is TextSpan && span.style?.backgroundColor != null) {
      highlighted = span.text;
      return false;
    }
    return true;
  });
  return highlighted;
}

/// Device voice whose utterances complete only when the test says so.
class _FakeVoice implements NarrationService {
  Completer<void>? _utterance;

  @override
  Future<bool> supports(AppLanguage language) async => true;

  @override
  Future<void> speak(NarrationRequest request) {
    final utterance = Completer<void>();
    _utterance = utterance;
    return utterance.future;
  }

  @override
  Future<void> stop() async {}

  /// Completes the pending utterance the way a real engine reports it.
  void finishUtterance() {
    _utterance?.complete();
    _utterance = null;
  }
}
