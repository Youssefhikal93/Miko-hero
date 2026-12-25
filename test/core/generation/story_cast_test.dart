import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/generation/story_cast.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';

StoryPerson _p(StoryPersonRole role, [String name = '']) =>
    StoryPerson(role: role, name: name);

void main() {
  group('who a scene shows', () {
    final family = <StoryPerson>[
      _p(StoryPersonRole.grandmother, 'Nana'),
      _p(StoryPersonRole.mother, 'Hana'),
      _p(StoryPersonRole.sister, 'Lina'),
    ];

    test(
      'finds a person by name, and a role word never finds a part of it',
      () {
        expect(peopleNamedIn('HERO and Nana bake bread.', family), {0});
        // "grandmother" is not "mother": two different people.
        expect(peopleNamedIn("HERO hugs the hero's grandmother.", family), {0});
        expect(peopleNamedIn("HERO hugs the hero's mother.", family), {1});
        expect(peopleNamedIn('Lina, Hana and HERO sing.', family), {1, 2});
        expect(peopleNamedIn('HERO is alone on a hill.', family), isEmpty);
      },
    );

    test('knows the words a story uses for a role', () {
      expect(peopleNamedIn('Mum waves from the door.', family), {1});
      expect(peopleNamedIn('Grandma tells a tale.', family), {0});
      expect(peopleNamedIn("HERO's big sister laughs.", family), {2});
      expect(
        peopleNamedIn('Dad carries the bag.', [_p(StoryPersonRole.father)]),
        {0},
      );
    });

    test('a short name and a name without capitals still match', () {
      final people = [
        _p(StoryPersonRole.friend, 'Jo'),
        _p(StoryPersonRole.brother, 'علي'),
      ];
      expect(peopleNamedIn('HERO plays with Jo.', people), {0});
      expect(peopleNamedIn('HERO plays with علي في الحديقة', people), {1});
    });

    test('a name written with a capital is not found in an ordinary word', () {
      final people = [_p(StoryPersonRole.friend, 'Rose')];
      expect(peopleNamedIn('HERO smells a red rose.', people), isEmpty);
      expect(peopleNamedIn('HERO waves to Rose.', people), {0});
    });

    test('several of one role: a name picks one, a plural picks all', () {
      final sisters = [
        _p(StoryPersonRole.sister, 'Lina'),
        _p(StoryPersonRole.sister, 'Maya'),
      ];
      expect(peopleNamedIn('HERO and Maya jump.', sisters), {1});
      expect(peopleNamedIn('HERO and the sisters jump.', sisters), {0, 1});
      expect(peopleNamedIn('HERO and her two sisters jump.', sisters), {0, 1});
      // One unnamed "sister" could be either: nobody, never a wrong face.
      expect(peopleNamedIn('HERO and her sister jump.', sisters), isEmpty);
      // The same sentence with one saved sister is certain.
      expect(peopleNamedIn('HERO and her sister jump.', [sisters.first]), {0});
    });

    test('group words mean every person of the roles they name', () {
      final people = [
        _p(StoryPersonRole.mother),
        _p(StoryPersonRole.father),
        _p(StoryPersonRole.grandmother),
      ];
      expect(peopleNamedIn('HERO waves to the parents.', people), {0, 1});
      expect(peopleNamedIn('HERO visits her grandparents.', people), {2});
    });

    test('a person nobody chose is never matched', () {
      expect(
        peopleNamedIn('Nana and Dad cook.', [_p(StoryPersonRole.sister)]),
        isEmpty,
      );
    });
  });

  group('one page', () {
    const book = StoryLookBook(
      places: ['a kitchen'],
      subject: 'baking bread',
      cover: 'HERO lifts a loaf',
      light: 'warm',
      people: [
        LookPerson(
          who: "the hero's grandmother",
          looks: 'white hair, blue apron',
        ),
        LookPerson(who: 'the baker', looks: 'tall, red hat'),
      ],
    );

    test(
      'carries a look-book person over to the saved person and drops it',
      () {
        final chosen = [_p(StoryPersonRole.grandmother, 'Nana')];
        final page = castForPage(
          scene: 'HERO and Nana knead dough',
          chosen: chosen,
          lookBook: book,
        );
        expect(page.present, [0]);
        expect(page.lookBookLooks[0], 'white hair, blue apron');
        expect(page.look!.people.map((p) => p.who), ['the baker']);
        expect(page.look!.places, ['a kitchen']);
        expect(page.look!.subject, 'baking bread');
        expect(page.look!.cover, 'HERO lifts a loaf');
      },
    );

    test('with nobody chosen the look book is passed through untouched', () {
      final page = castForPage(scene: 'HERO bakes', chosen: [], lookBook: book);
      expect(page.present, isEmpty);
      expect(page.look, same(book));
    });

    test('a page that does not show a saved person leaves them out', () {
      final page = castForPage(
        scene: 'HERO sits on a hill',
        chosen: [_p(StoryPersonRole.sister, 'Lina')],
        lookBook: book,
      );
      expect(page.present, isEmpty);
      expect(page.look!.people, hasLength(2));
    });
  });
}
