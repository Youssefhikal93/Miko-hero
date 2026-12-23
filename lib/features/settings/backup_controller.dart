import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_controller.dart';
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/backup/backup_bundle_codec.dart';
import 'package:miko_hero/core/backup/chunked_envelope_codec.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/backup/picture_transfer.dart';
import 'package:miko_hero/core/files/encrypted_file_flow.dart';
import 'package:miko_hero/core/illustrations/hero_illustration_key.dart';
import 'package:miko_hero/core/illustrations/illustration_providers.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/illustrations/picture_slot.dart';
import 'package:miko_hero/core/models/app_state.dart';
import 'package:miko_hero/core/storage/library_transaction.dart';
import 'package:miko_hero/features/story_creation/generation_queue_controller.dart';

/// Supplies the codec that writes and reads backups with or without pictures.
final backupBundleCodecProvider = Provider<BackupBundleCodec>((ref) {
  return BackupBundleCodec();
});

/// Supplies the whole-family configuration of the shared encrypted-file flow.
///
/// The file is named for the day it was made, because a family snapshot has no
/// title of its own and a date is what a parent looks for months later.
final backupFileFlowProvider = Provider<EncryptedFileFlow<BackupBundle>>((ref) {
  final codec = ref.watch(backupBundleCodecProvider);
  return EncryptedFileFlow<BackupBundle>(
    picker: ref.watch(encryptedFilePickerProvider),
    extension: backupFileExtension,
    maximumBytes: maximumPictureBackupBytes,
    encode: codec.encode,
    decode: codec.decode,
    fileStem: (_) {
      final date = DateTime.now().toUtc().toIso8601String().split('T').first;
      return 'iam-hero-backup-$date';
    },
  );
});

/// Supplies portable backup commands to the parent settings feature.
final backupControllerProvider = Provider<BackupController>(
  BackupController.new,
);

/// What a backup would hold, worked out before anything is encrypted.
class BackupPlan {
  /// Creates a plan from the pictures found and the sizes they imply.
  const BackupPlan({
    required this.pictures,
    required this.sizeWithoutPictures,
    required this.sizeWithPictures,
  });

  /// Pictures the backup would carry.
  final List<PictureSlot> pictures;

  /// Expected file size in bytes without pictures.
  final int sizeWithoutPictures;

  /// Expected file size in bytes with pictures.
  final int sizeWithPictures;

  /// Whether there is anything to offer a choice about.
  bool get hasPictures => pictures.isNotEmpty;

  /// Whether the pictures fit in one file.
  bool get picturesFit => sizeWithPictures <= maximumPictureBackupBytes;
}

/// Decides what a backup contains and what restoring one does to this device.
///
/// The file half — naming, size cap, picking, and every typed failure — belongs
/// to [backupFileFlowProvider]; what is left here is the decisions only this
/// app can make: pictures ride along with the snapshot, and a restore changes
/// nothing unless both the pictures and the snapshot can be stored.
class BackupController {
  /// Retains the provider scope used by the backup transaction.
  BackupController(this._ref);

  final Ref _ref;

  /// Finds the pictures this family has and the file sizes they would give.
  Future<BackupPlan> planBackup() async {
    final state = _currentState;
    final ids = <String>[
      for (final story in state.stories)
        ...BridgeStoryProvenance.illustrationIdsOf(story),
      for (final profile in state.profiles)
        await heroIllustrationKey(profile.id),
    ];
    final pictures = await PictureTransfer(
      _ref.read(illustrationStoreProvider),
    ).collect(ids);
    final documentBytes = utf8.encode(jsonEncode(state.toJson())).length;
    return BackupPlan(
      pictures: pictures,
      // The text format holds the encrypted JSON as base64 inside an envelope.
      sizeWithoutPictures: (documentBytes * 4 / 3).ceil() + 400,
      sizeWithPictures: estimateChunkedFileBytes(documentBytes, pictures),
    );
  }

  /// Encrypts the current family snapshot without saving plaintext anywhere.
  ///
  /// Carries the pictures of [plan] (planned now when absent) unless
  /// [includePictures] is false.
  Future<Uint8List> createBackup(
    String password, {
    BackupPlan? plan,
    bool includePictures = true,
  }) async {
    var pictures = const <PictureSlot>[];
    if (includePictures) {
      pictures = (plan ?? await planBackup()).pictures;
    }
    return _flow.encrypt(
      BackupBundle(state: _currentState, pictures: pictures),
      password,
    );
  }

  /// Offers the encrypted bytes to the platform under a dated file name.
  ///
  /// Separate from [createBackup] because the web build confirms the download
  /// only once the encryption a parent is waiting on has finished.
  Future<bool> saveBackup(Uint8List bytes, String dialogTitle) {
    return _flow.save(
      bytes,
      BackupBundle(state: _currentState),
      dialogTitle: dialogTitle,
    );
  }

  /// Picks one backup, asks for its password, and fully validates it.
  ///
  /// Null means the parent dismissed the picker or the password prompt, which
  /// changes nothing on this device.
  Future<BackupBundle?> openBackup({
    required Future<String?> Function(String fileName) askPassword,
  }) {
    return _flow.import(askPassword: askPassword);
  }

  /// Replaces local family state only after decode and parent confirmation.
  ///
  /// Pictures are stored first, under the identities the restored books and
  /// heroes use; anything else in the file is ignored. If a picture cannot be
  /// stored, or the snapshot cannot, every picture goes back as it was and the
  /// current books stay exactly as they were. The durable generation queue is
  /// dropped with a successful restore: a queued request from this device names
  /// a profile the restored family may not contain.
  Future<void> restore(BackupBundle bundle) async {
    final state = bundle.state;
    final store = _ref.read(illustrationStoreProvider);
    final wanted = await _wantedIds(state);
    final queued = await _ref.read(generationQueueControllerProvider.future);
    final previousIds = <String>{
      ...await _wantedIds(_currentState),
      // The queue goes with the restore, so its finished pictures go too.
      for (final job in queued) ...?job.draft?.pictureKeys,
    };
    final transfer = PictureTransfer(store);
    PictureWriteReceipt? receipt;
    try {
      receipt = await transfer.write(
        bundle.pictures
            .where((slot) => wanted.contains(slot.id))
            .toList(growable: false),
      );
      await _ref.read(libraryTransactionProvider).replaceState(state);
    } on IllustrationStoreException {
      throw const EncryptedFileException(EncryptedFileFailure.storageFull);
    } on Object {
      await receipt?.rollback();
      rethrow;
    }
    _ref.invalidate(generationQueueControllerProvider);
    final orphans = previousIds.difference(wanted);
    if (orphans.isNotEmpty) {
      try {
        await store.removeForStory(orphans);
      } on Exception {
        // Leftover pictures cost space, never correctness.
      }
    }
    invalidateCachedIllustrations(_ref, wanted);
  }

  /// Identities of every page picture and hero portrait [state] can show.
  Future<Set<String>> _wantedIds(AppState state) async {
    return <String>{
      for (final story in state.stories)
        ...BridgeStoryProvenance.illustrationIdsOf(story),
      for (final profile in state.profiles)
        await heroIllustrationKey(profile.id),
    };
  }

  /// The whole-family configuration of the shared encrypted-file flow.
  EncryptedFileFlow<BackupBundle> get _flow {
    return _ref.read(backupFileFlowProvider);
  }

  /// Reads the loaded snapshot or preserves the provider's loading error.
  AppState get _currentState {
    return _ref.read(appControllerProvider).requireValue;
  }
}
