import 'dart:typed_data';

import 'package:miko_hero/core/backup/chunked_envelope_codec.dart';
import 'package:miko_hero/core/backup/encrypted_backup_codec.dart';
import 'package:miko_hero/core/illustrations/picture_slot.dart';
import 'package:miko_hero/core/models/app_state.dart';

/// A family snapshot together with the pictures that go with it.
class BackupBundle {
  /// Creates a bundle; [pictures] is empty for a backup without pictures.
  const BackupBundle({
    required this.state,
    this.pictures = const <PictureSlot>[],
  });

  /// The profiles, stories and settings.
  final AppState state;

  /// Page pictures and illustrated heroes, by cache identity.
  final List<PictureSlot> pictures;
}

/// Writes and reads family backups, with or without pictures.
///
/// A backup without pictures is written in the original text format, so it
/// still opens in older builds and keeps its 64 MiB cap. A backup with pictures
/// uses the chunked binary container. Either kind is read here, which is what
/// lets every older `.iamhero` file restore.
class BackupBundleCodec {
  /// Creates the codec; [deriver] and [maximumBytes] exist for tests.
  BackupBundleCodec({BackupKeyDeriver? deriver, int? maximumBytes})
    : _legacy = EncryptedBackupCodec(deriver: deriver),
      _chunked = ChunkedEnvelopeCodec(
        kind: ChunkedFileKind.backup,
        deriver: deriver,
        maximumBytes: maximumBytes ?? maximumPictureBackupBytes,
      );

  final EncryptedBackupCodec _legacy;
  final ChunkedEnvelopeCodec _chunked;

  /// Encrypts [bundle] under [password].
  Future<Uint8List> encode(BackupBundle bundle, String password) {
    if (bundle.pictures.isEmpty) return _legacy.encode(bundle.state, password);
    return _chunked.encode(bundle.state.toJson(), bundle.pictures, password);
  }

  /// Authenticates and validates either kind of backup file.
  Future<BackupBundle> decode(Uint8List bytes, String password) async {
    if (!isChunkedContainer(bytes)) {
      return BackupBundle(state: await _legacy.decode(bytes, password));
    }
    final contents = await _chunked.decode(bytes, password);
    try {
      return BackupBundle(
        state: AppState.fromJson(contents.document),
        pictures: contents.pictures,
      );
    } on FormatException {
      throw const BackupFormatException();
    }
  }
}
