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
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/child_story_preferences.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/storage/local_repository.dart';
import 'package:miko_hero/features/library/story_share_controller.dart';
import 'package:miko_hero/features/settings/backup_controller.dart';
import 'package:miko_hero/features/story_creation/story_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_encrypted_file_picker.dart';
import '../../support/in_memory_illustration_store.dart';

const _password = 'family-safe-password';

/// The dedicated cover: kept through every copy of a book, never a page.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('the model', () {
    test('a book without a cover stores and loads exactly as before', () {
      final book = _book('story-a', cover: null);
      final json = book.toJson();

      expect((json['content']! as Map).containsKey('coverId'), isFalse);
      expect(StoryBook.fromJson(json).content.coverId, isNull);
    });

    test('a stored cover key round-trips and a damaged one is dropped', () {
      final json = _book('story-a', cover: 'cover-a').toJson();
      expect(StoryBook.fromJson(json).content.coverId, 'cover-a');

      for (final bad in <Object?>[7, '', 'a/b', '../x', 'x' * 65]) {
        (json['content']! as Map<String, Object?>)['coverId'] = bad;
        expect(
          StoryBook.fromJson(json).content.coverId,
          isNull,
          reason: '$bad',
        );
      }
    });

    test('edits, versions, review and re-homing keep the cover', () {
      final draft = _book('story-a', cover: 'cover-a')
          .withReviewStatus(StoryReviewStatus.draft)
          .withEditedText(
            title: 'New title',
            pageTexts: <String>['One.', 'Two.'],
            now: DateTime.utc(2026, 9, 1),
          );

      expect(draft.content.coverId, 'cover-a');
      expect(draft.viewingRevision(0).content.coverId, 'cover-a');
      expect(
        draft
            .withRestoredRevision(0, now: DateTime.utc(2026, 9, 2))
            .content
            .coverId,
        'cover-a',
      );
      expect(draft.withPictureConfirmed(0).content.coverId, 'cover-a');
      expect(draft.withProfileId('miko').content.coverId, 'cover-a');
      expect(
        draft.withReviewStatus(StoryReviewStatus.approved).content.coverId,
        'cover-a',
      );
      expect(draft.withCover('cover-b').content.coverId, 'cover-b');
      expect(draft.withCover('cover-b').revisions, hasLength(1));
    });

    test('the pictures of a book are its pages, then the cover once', () {
      expect(
        BridgeStoryProvenance.illustrationIdsOf(_book('s', cover: 'cover-s')),
        <String>['s-p0', 's-p1', 'cover-s'],
      );
      expect(
        BridgeStoryProvenance.illustrationIdsOf(_book('s', cover: null)),
        <String>['s-p0', 's-p1'],
      );
      expect(
        BridgeStoryProvenance.illustrationIdsOf(_book('s', cover: 's-p1')),
        <String>['s-p0', 's-p1'],
      );
    });

    test('an imported book gets a fresh cover identity, never a page one', () {
      final first = remapStoryPictures(_book('s', cover: 'cover-s'));
      final second = remapStoryPictures(_book('s', cover: 'cover-s'));

      final cover = first.story.content.coverId!;
      expect(cover, startsWith('imp-'));
      expect(cover, isNot('cover-s'));
      expect(cover, isNot(second.story.content.coverId));
      expect(first.renamed['cover-s'], cover);
      expect(
        BridgeStoryProvenance.illustrationIdsOf(first.story).toSet(),
        first.renamed.values.toSet(),
      );
    });
  });

  group('storage', () {
    test('deleting a book deletes its cover with it', () async {
      final store = InMemoryIllustrationStore();
      final device = await _device(store, <StoryBook>[
        _book('story-a', cover: 'cover-a'),
        _book('story-b', cover: 'cover-b'),
      ]);

      await device.read(storyControllerProvider).deleteStory('story-a');

      expect(store.holds('cover-a'), isFalse);
      expect(store.holds('story-a-p0'), isFalse);
      expect(store.holds('cover-b'), isTrue);
      expect(store.holds('story-b-p0'), isTrue);
    });

    test('a backup carries covers and an old backup still restores', () async {
      final source = InMemoryIllustrationStore();
      final device = await _device(source, <StoryBook>[
        _book('story-a', cover: 'cover-a'),
        _book('story-b', cover: null),
      ]);
      final bytes = await device
          .read(backupControllerProvider)
          .createBackup(_password);

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final target = InMemoryIllustrationStore();
      await target.write('cover-stale', _picture('stale'));
      final other = await _device(target, <StoryBook>[], picked: bytes);
      final controller = other.read(backupControllerProvider);
      await controller.restore(
        (await controller.openBackup(askPassword: (_) async => _password))!,
      );

      expect(target.holds('cover-a'), isTrue);
      expect((await target.read('cover-a'))!.bytes, _picture('cover-a'));
      expect(target.holds('story-b-p0'), isTrue);
      final restored = (await (await LocalRepository.open()).readState())
          .stories
          .firstWhere((s) => s.id == 'story-a');
      expect(restored.content.coverId, 'cover-a');
    });

    test('a story file carries the cover under a fresh identity', () async {
      final picker = FakeEncryptedFilePicker();
      final sender = await _device(InMemoryIllustrationStore(), <StoryBook>[
        _book('story-a', cover: 'cover-a'),
      ], picker: picker);
      await sender
          .read(storyShareControllerProvider)
          .exportStory('story-a', _password, dialogTitle: 'Save');

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final store = InMemoryIllustrationStore();
      await store.write('cover-a', _picture('existing'));
      final receiver = await _device(
        store,
        <StoryBook>[],
        picked: picker.savedBytes,
      );
      final controller = receiver.read(storyShareControllerProvider);
      final shared = await controller.openStoryFile(
        askPassword: (_) async => _password,
      );
      expect(shared!.pictures.map((p) => p.id), contains('cover-a'));

      await controller.importStory(shared, 'miko');

      final imported =
          (await (await LocalRepository.open()).readState()).stories.single;
      final cover = imported.content.coverId!;
      expect(cover, isNot('cover-a'));
      expect((await store.read(cover))!.bytes, _picture('cover-a'));
      // The cover already on this device was not overwritten.
      expect((await store.read('cover-a'))!.bytes, _picture('existing'));
      expect(
        store.illustrationIds.toSet().difference(<String>{'cover-a'}),
        BridgeStoryProvenance.illustrationIdsOf(imported).toSet(),
      );
    });
  });
}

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
  ...List<int>.filled(200, id.length),
]);

Future<Uint8List> _fastKey(BackupKeyDerivation d) async {
  final password = utf8.encode(d.password);
  return Uint8List.fromList(
    List<int>.generate(
      32,
      (i) => d.salt[i % 16] ^ password[i % password.length] ^ i,
    ),
  );
}

/// A two-page cloud book whose pages are `<id>-p0` and `<id>-p1`.
StoryBook _book(String id, {required String? cover}) {
  return StoryBook(
    id: id,
    createdAt: DateTime.utc(2026, 8, 18),
    content: StoryContent(
      title: 'Moon Garden',
      coverId: cover,
      request: const StoryRequest(
        hero: StoryHero(
          profileId: 'miko',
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
        for (var i = 0; i < 2; i++)
          StoryPage(
            number: i + 1,
            text: 'Page ${i + 1}.',
            sceneDescription: BridgeStoryProvenance(
              scene: 'A garden.',
              storyId: 'cloud-$id',
              illustrationId: '$id-p$i',
            ).toSceneDescription(),
          ),
      ],
    ),
    reviewStatus: StoryReviewStatus.approved,
  );
}

/// A device holding [books] with a picture for every identity they name.
Future<ProviderContainer> _device(
  InMemoryIllustrationStore store,
  List<StoryBook> books, {
  Uint8List? picked,
  FakeEncryptedFilePicker? picker,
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
  await repository.saveStories(books);
  await repository.saveActiveProfileId('miko');
  for (final book in books) {
    for (final id in BridgeStoryProvenance.illustrationIdsOf(book)) {
      if (id != 'cover-stale') await store.write(id, _picture(id));
    }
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
  return container;
}
