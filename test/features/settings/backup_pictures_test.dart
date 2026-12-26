import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/backup/backup_bundle_codec.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/backup/story_picture_remap.dart';
import 'package:miko_hero/core/backup/story_share_codec.dart';
import 'package:miko_hero/core/files/encrypted_file_flow.dart';
import 'package:miko_hero/core/illustrations/hero_illustration_key.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/illustrations/picture_slot.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/shared_story.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/library/story_share_controller.dart';
import 'package:miko_hero/features/settings/backup_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_encrypted_file_picker.dart';
import '../../support/in_memory_illustration_store.dart';

const _password = 'family-safe-password';

/// Pictures in backups and story files, with real persistence and codecs.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('pictures and the hero portrait restore on a second device', () async {
    final heroKey = await heroIllustrationKey('miko');
    final source = await _device(
      InMemoryIllustrationStore(),
      books: 3,
      withHero: true,
    );
    final controller = source.container.read(backupControllerProvider);
    final plan = await controller.planBackup();
    expect(plan.pictures, hasLength(3 * 2 + 1));
    expect(plan.sizeWithPictures, greaterThan(plan.sizeWithoutPictures));
    final bytes = await controller.createBackup(_password, plan: plan);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final elsewhereStore = InMemoryIllustrationStore();
    final elsewhere = await _device(elsewhereStore, books: 0, picked: bytes);
    final target = elsewhere.container.read(backupControllerProvider);
    final restored = await target.openBackup(
      askPassword: (_) async => _password,
    );
    await target.restore(restored!);

    expect(elsewhereStore.holds(heroKey), isTrue);
    expect((await elsewhereStore.read(heroKey))!.eTag, 'v1-test');
    for (final story
        in (await (await LocalRepository.open()).readState()).stories) {
      for (final id in BridgeStoryProvenance.illustrationIdsOf(story)) {
        expect((await elsewhereStore.read(id))!.bytes, _picture(id));
      }
    }
    expect(elsewhereStore.illustrationIds, hasLength(7));
  });

  test('a backup without pictures is smaller and still restores', () async {
    final source = await _device(InMemoryIllustrationStore(), books: 2);
    final controller = source.container.read(backupControllerProvider);
    final plan = await controller.planBackup();
    final bytes = await controller.createBackup(
      _password,
      plan: plan,
      includePictures: false,
    );

    final opened = await BackupBundleCodec(
      deriver: _fastKey,
    ).decode(bytes, _password);
    expect(opened.pictures, isEmpty);
    expect(opened.state.stories, hasLength(2));
    expect(bytes.length, lessThan(plan.sizeWithPictures));
  });

  test('a backup in the older text format still restores', () async {
    final source = await _device(InMemoryIllustrationStore(), books: 1);
    final legacy = await EncryptedBackupCodec(deriver: _fastKey).encode(
      source.container.read(appControllerProvider).requireValue,
      _password,
    );

    final opened = await BackupBundleCodec(
      deriver: _fastKey,
    ).decode(legacy, _password);

    expect(opened.state.stories.single.id, 'story-0');
    expect(opened.pictures, isEmpty);
  });

  test(
    'a failed picture write restores nothing and keeps old pictures',
    () async {
      final source = await _device(InMemoryIllustrationStore(), books: 2);
      final bytes = await source.container
          .read(backupControllerProvider)
          .createBackup(_password);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final store = InMemoryIllustrationStore();
      final target = await _device(store, books: 1, picked: bytes);
      final before = <String, Uint8List>{
        for (final id in store.illustrationIds)
          id: (await store.read(id))!.bytes,
      };
      store.unwritableIllustrationId = 'story-1-p1';
      final controller = target.container.read(backupControllerProvider);
      final restored = await controller.openBackup(
        askPassword: (_) async => _password,
      );

      await expectLater(
        controller.restore(restored!),
        throwsA(
          isA<EncryptedFileException>().having(
            (e) => e.reason,
            'reason',
            EncryptedFileFailure.storageFull,
          ),
        ),
      );

      final state = await (await LocalRepository.open()).readState();
      expect(state.stories.single.id, 'story-0');
      expect(store.illustrationIds.toSet(), before.keys.toSet());
      for (final entry in before.entries) {
        expect((await store.read(entry.key))!.bytes, entry.value);
      }
    },
  );

  test('a wrong password changes neither books nor pictures', () async {
    final source = await _device(InMemoryIllustrationStore(), books: 1);
    final bytes = await source.container
        .read(backupControllerProvider)
        .createBackup(_password);
    final store = InMemoryIllustrationStore();
    final target = await _device(store, books: 1, picked: bytes);
    final ids = store.illustrationIds.toSet();

    await expectLater(
      target.container
          .read(backupControllerProvider)
          .openBackup(askPassword: (_) async => 'not-the-password'),
      throwsA(isA<EncryptedFileException>()),
    );

    expect(store.illustrationIds.toSet(), ids);
  });

  test(
    'a 20 book library of ten pictures each survives the round trip',
    () async {
      final source = await _device(
        InMemoryIllustrationStore(),
        books: 20,
        pagesPerBook: 10,
        withHero: true,
      );
      final controller = source.container.read(backupControllerProvider);
      final plan = await controller.planBackup();
      expect(plan.pictures, hasLength(201));
      expect(plan.picturesFit, isTrue);
      final bytes = await controller.createBackup(_password, plan: plan);
      expect(bytes.length, plan.sizeWithPictures);

      final opened = await BackupBundleCodec(
        deriver: _fastKey,
      ).decode(bytes, _password);
      expect(opened.pictures, hasLength(201));
      expect(opened.state.stories, hasLength(20));
    },
  );

  test(
    'a story file carries its pictures and never the hero portrait',
    () async {
      final store = InMemoryIllustrationStore();
      final picker = FakeEncryptedFilePicker();
      final device = await _device(
        store,
        books: 1,
        withHero: true,
        picker: picker,
      );
      final heroKey = await heroIllustrationKey('miko');
      final heroBytes = (await store.read(heroKey))!.bytes;

      await device.container
          .read(storyShareControllerProvider)
          .exportStory('story-0', _password, dialogTitle: 'Save');
      final file = picker.savedBytes!;
      final opened = await StoryShareCodec(
        deriver: _fastKey,
      ).decode(file, _password);

      expect(opened.pictures.map((p) => p.id), <String>[
        'story-0-p0',
        'story-0-p1',
      ]);
      expect(opened.pictures.any((p) => isHeroIllustrationKey(p.id)), isFalse);
      expect(_contains(file, heroBytes), isFalse);
      expect(_contains(file, base64Decode('cGhvdG8=')), isFalse);
      expect(latin1.decode(file), isNot(contains('photoBase64')));
    },
  );

  test('an edited book keeps its versions and flags under new pictures', () {
    final edited = _story('story-0', <String>['a', 'b'])
        .withReviewStatus(StoryReviewStatus.draft)
        .withEditedText(
          title: 'A new title',
          pageTexts: <String>['New words.', 'Page 2.'],
          now: DateTime.utc(2026, 9, 1),
        );

    final remapped = remapStoryPictures(edited);

    expect(remapped.renamed.keys, <String>['a', 'b']);
    expect(remapped.story.content.pages.first.pictureMayNotFit, isTrue);
    expect(remapped.story.revisions, hasLength(1));
    expect(
      remapped.story.revisions.single.pages.map((p) => p.sceneDescription),
      remapped.story.content.pages.map((p) => p.sceneDescription),
    );
    expect(
      BridgeStoryProvenance.illustrationIdsOf(remapped.story).toSet(),
      remapped.renamed.values.toSet(),
    );
  });

  test('an imported story brings pictures and overwrites nobody', () async {
    final picker = FakeEncryptedFilePicker();
    final exportDevice = await _device(
      InMemoryIllustrationStore(),
      books: 1,
      picker: picker,
    );
    await exportDevice.container
        .read(storyShareControllerProvider)
        .exportStory('story-0', _password, dialogTitle: 'Save');

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final store = InMemoryIllustrationStore();
    final heroKey = await heroIllustrationKey('miko');
    final receiver = await _device(
      store,
      books: 0,
      withHero: true,
      picked: picker.savedBytes,
      extraIds: <String>['story-0-p0'],
    );
    final heroBefore = (await store.read(heroKey))!.bytes;
    final existingBefore = (await store.read('story-0-p0'))!.bytes;
    final controller = receiver.container.read(storyShareControllerProvider);
    final shared = await controller.openStoryFile(
      askPassword: (_) async => _password,
    );

    await controller.importStory(shared!, 'miko');

    final state = await (await LocalRepository.open()).readState();
    final imported = state.stories.single;
    final ids = BridgeStoryProvenance.illustrationIdsOf(imported);
    expect(ids, hasLength(2));
    for (final id in ids) {
      expect(id, isNot('story-0-p0'));
      expect(store.holds(id), isTrue);
    }
    expect((await store.read(heroKey))!.bytes, heroBefore);
    expect((await store.read('story-0-p0'))!.bytes, existingBefore);
  });

  test(
    'a file naming another book or the hero slot cannot overwrite it',
    () async {
      final heroKey = await heroIllustrationKey('miko');
      final hostile = SharedStory(
        story: _story('story-evil', <String>[heroKey, 'story-9-p0']),
        heroName: 'Maya',
        pictures: <PictureSlot>[_slot(heroKey, 99), _slot('story-9-p0', 98)],
      );
      final store = InMemoryIllustrationStore();
      final device = await _device(
        store,
        books: 0,
        withHero: true,
        extraIds: <String>['story-9-p0'],
      );
      final heroBefore = (await store.read(heroKey))!.bytes;
      final otherBefore = (await store.read('story-9-p0'))!.bytes;

      await device.container
          .read(storyShareControllerProvider)
          .importStory(hostile, 'miko');

      expect((await store.read(heroKey))!.bytes, heroBefore);
      expect((await store.read('story-9-p0'))!.bytes, otherBefore);
    },
  );

  test(
    'a full store fails the import and leaves the shelf unchanged',
    () async {
      final store = _LimitedStore();
      final device = await _device(store, books: 0);
      final shared = SharedStory(
        story: _story('story-new', <String>['a-1', 'a-2']),
        heroName: 'Maya',
        pictures: <PictureSlot>[_slot('a-1', 1), _slot('a-2', 2)],
      );
      store.writesLeft = 1;

      await expectLater(
        device.container
            .read(storyShareControllerProvider)
            .importStory(shared, 'miko'),
        throwsA(isA<EncryptedFileException>()),
      );

      expect(
        (await (await LocalRepository.open()).readState()).stories,
        isEmpty,
      );
      expect(store.illustrationIds, isEmpty);
    },
  );

  test(
    'a picture that is not an image is skipped, the book still imports',
    () async {
      final store = _LimitedStore();
      final device = await _device(store, books: 0);
      final shared = SharedStory(
        story: _story('story-new', <String>['a-1', 'a-2']),
        heroName: 'Maya',
        pictures: <PictureSlot>[
          PictureSlot.memory(
            id: 'a-1',
            bytes: Uint8List.fromList(utf8.encode('<script>alert(1)</script>')),
          ),
          _slot('a-2', 2),
        ],
      );

      await device.container
          .read(storyShareControllerProvider)
          .importStory(shared, 'miko');

      expect(store.illustrationIds, hasLength(1));
      expect(
        (await (await LocalRepository.open()).readState()).stories,
        hasLength(1),
      );
    },
  );
}

/// A cache that runs out of room after a set number of writes.
class _LimitedStore extends InMemoryIllustrationStore {
  int? writesLeft;

  @override
  Future<void> write(String id, Uint8List bytes, {String? eTag}) async {
    final left = writesLeft;
    if (left != null) {
      if (left <= 0) throw const IllustrationStoreException();
      writesLeft = left - 1;
    }
    return super.write(id, bytes, eTag: eTag);
  }
}

Future<Uint8List> _fastKey(BackupKeyDerivation d) async {
  final password = utf8.encode(d.password);
  return Uint8List.fromList(
    List<int>.generate(
      32,
      (i) => d.salt[i % 16] ^ password[i % password.length] ^ i,
    ),
  );
}

/// A 20 KB PNG-looking body that differs per identity.
Uint8List _picture(String id) => Uint8List.fromList(<int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  ...utf8.encode(id),
  ...List<int>.filled(20000, id.length),
]);

PictureSlot _slot(String id, int seed) => PictureSlot.memory(
  id: id,
  bytes: Uint8List.fromList(<int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    seed,
    seed,
    seed,
    seed,
  ]),
);

bool _contains(Uint8List haystack, Uint8List needle) {
  for (var i = 0; i + needle.length <= haystack.length; i++) {
    var match = true;
    for (var j = 0; j < needle.length && match; j++) {
      match = haystack[i + j] == needle[j];
    }
    if (match) return true;
  }
  return false;
}

StoryBook _story(String id, List<String> pictureIds) {
  return StoryBook(
    id: id,
    createdAt: DateTime.utc(2026, 8, 18),
    content: StoryContent(
      title: 'Moon Garden',
      request: const StoryRequest(
        hero: StoryHero(
          profileId: 'far-away',
          name: 'Miko',
          gender: ChildGender.girl,
        ),
        prompt: StoryPrompt(
          theme: 'moon garden',
          moral: 'kindness',
          preferences: ChildStoryPreferences(),
        ),
        presentation: StoryPresentation(
          language: AppLanguage.english,
          length: StoryLength.short,
          style: IllustrationStyle.watercolor,
        ),
      ),
      pages: <StoryPage>[
        for (final (index, pictureId) in pictureIds.indexed)
          StoryPage(
            number: index + 1,
            text: 'Page ${index + 1}.',
            sceneDescription: BridgeStoryProvenance(
              scene: 'A garden.',
              storyId: 'cloud-$id',
              illustrationId: pictureId,
            ).toSceneDescription(),
          ),
      ],
    ),
    reviewStatus: StoryReviewStatus.approved,
  );
}

class _Device {
  _Device(this.container);
  final ProviderContainer container;
}

/// Opens a device holding [books] books of [pagesPerBook] pictures each.
///
/// Book `i` is `story-i` with pictures `story-i-p0`...; [extraIds] puts more
/// pictures in the cache, and [withHero] gives the child an illustrated hero.
Future<_Device> _device(
  InMemoryIllustrationStore store, {
  required int books,
  int pagesPerBook = 2,
  bool withHero = false,
  Uint8List? picked,
  FakeEncryptedFilePicker? picker,
  List<String> extraIds = const <String>[],
}) async {
  final repository = await LocalRepository.open();
  await repository.saveProfiles(<ChildProfile>[
    ChildProfile(
      id: 'miko',
      name: 'Miko',
      legacyAge: 8,
      photoBase64: 'cGhvdG8=',
      gender: ChildGender.girl,
      themeColorValue: roseProfileThemeColorValue,
      hasCustomThemeColor: false,
    ),
  ]);
  final stories = <StoryBook>[];
  for (var i = 0; i < books; i++) {
    final ids = <String>[for (var p = 0; p < pagesPerBook; p++) 'story-$i-p$p'];
    final book = _story('story-$i', ids);
    // Stored books belong to the one child on this device.
    stories.add(book.withProfileId('miko'));
    for (final id in ids) {
      await store.write(id, _picture(id));
    }
  }
  await repository.saveStories(stories);
  await repository.saveActiveProfileId('miko');
  for (final id in extraIds) {
    await store.write(id, _picture('existing-$id'));
  }
  if (withHero) {
    await store.write(
      await heroIllustrationKey('miko'),
      _picture('hero'),
      eTag: 'v1-test',
    );
  }
  final container = ProviderContainer(
    overrides: [
      encryptedFilePickerProvider.overrideWithValue(
        picker ??
            FakeEncryptedFilePicker(
              picked: picked,
              pickedName: 'family.iamhero',
            ),
      ),
      illustrationStoreProvider.overrideWithValue(store),
      backupBundleCodecProvider.overrideWithValue(
        BackupBundleCodec(deriver: _fastKey),
      ),
      storyShareCodecProvider.overrideWithValue(
        StoryShareCodec(deriver: _fastKey),
      ),
    ],
  );
  addTearDown(container.dispose);
  await container.read(appControllerProvider.future);
  return _Device(container);
}
