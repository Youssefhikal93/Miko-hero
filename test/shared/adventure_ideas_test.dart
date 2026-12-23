import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/adventure_ideas.dart';

void main() {
  group('bundled surprises', () {
    test('every language ships all of them, distinct and non-empty', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final ideas = AdventureIdeas.surprises(lookupAppLocalizations(locale));
        expect(ideas.length, greaterThanOrEqualTo(24), reason: '$locale');
        final texts = ideas.map((i) => i.text).toList();
        expect(texts.every((t) => t.trim().isNotEmpty), isTrue);
        expect(texts.toSet().length, texts.length, reason: '$locale');
      }
    });

    test('worldOf answers for presets and surprises in every language', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final t = lookupAppLocalizations(locale);
        for (final (i, preset) in AdventureIdeas.presets(t).indexed) {
          expect(AdventureIdeas.worldOf(preset), i);
        }
        for (final idea in AdventureIdeas.surprises(t)) {
          expect(AdventureIdeas.worldOf(idea.text), idea.world);
          expect(idea.world, anyOf(isNull, inInclusiveRange(0, 5)));
        }
      }
      expect(AdventureIdeas.worldOf('  '), isNull);
      expect(AdventureIdeas.worldOf('My own idea'), isNull);
    });

    test('some surprises have a world and some deliberately have none', () {
      final ideas = AdventureIdeas.surprises(
        lookupAppLocalizations(AppLocalizations.supportedLocales.first),
      );
      expect(ideas.any((i) => i.world != null), isTrue);
      expect(ideas.any((i) => i.world == null), isTrue);
    });
  });

  group('pick', () {
    final pool = [for (var i = 0; i < 30; i++) 'idea $i'];

    test('a seeded generator always draws the same idea', () {
      String draw() => AdventureIdeas.pick(
        pool,
        recent: const [],
        current: '',
        random: math.Random(7),
      );
      expect(draw(), draw());
    });

    test('never repeats the current or the recent ideas', () {
      final recent = pool.sublist(0, AdventureIdeas.recentMemory);
      for (var seed = 0; seed < 50; seed++) {
        final idea = AdventureIdeas.pick(
          pool,
          recent: recent,
          current: 'idea 20',
          random: math.Random(seed),
        );
        expect(recent, isNot(contains(idea)));
        expect(idea, isNot('idea 20'));
      }
    });

    test('a tiny pool still moves on from the current idea', () {
      expect(
        AdventureIdeas.pick(
          ['a', 'b'],
          recent: ['a', 'b'],
          current: 'a',
          random: math.Random(1),
        ),
        'b',
      );
    });

    test('remember keeps the newest few, newest last, without duplicates', () {
      var recent = <String>[];
      for (var i = 0; i < 20; i++) {
        recent = AdventureIdeas.remember(recent, 'idea ${i % 12}');
      }
      expect(recent.length, AdventureIdeas.recentMemory);
      expect(recent.toSet().length, recent.length);
      expect(recent.last, 'idea 7');
    });
  });
}
