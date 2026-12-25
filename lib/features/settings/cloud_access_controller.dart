import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:miko_hero/app/app_edition.dart';
import 'package:miko_hero/core/generation/cloud_access.dart';
import 'package:miko_hero/core/storage/cloud_password_storage.dart';
import 'package:miko_hero/features/settings/ai_connection_controller.dart';

/// Supplies the protected store of the family password.
final cloudPasswordStorageProvider = Provider<CloudPasswordStorage>((ref) {
  return const SecureCloudPasswordStorage();
});

/// Whether an Android or iPhone app can make stories now.
enum CloudAccess {
  /// A password is saved and nothing has refused it.
  ready,

  /// No parent has entered the password on this device.
  missing,

  /// The Worker refused the saved password.
  refused,

  /// The build has no Worker address, so no password would help.
  noAddress,
}

/// Exposes the login of an app outside the browser.
///
/// Never read on the web edition, where the browser signs in by itself.
final cloudAccessControllerProvider =
    AsyncNotifierProvider<CloudAccessController, CloudAccess>(
      CloudAccessController.new,
    );

/// Owns the family password on this device; it never appears in the state.
class CloudAccessController extends AsyncNotifier<CloudAccess> {
  @override
  /// Reads what this device already has, without calling the Worker.
  Future<CloudAccess> build() async {
    if (ref.watch(cloudAddressProvider) == null) return CloudAccess.noAddress;
    return await _read() == null ? CloudAccess.missing : CloudAccess.ready;
  }

  /// The saved password for one request, noting when there is none any more.
  Future<String?> password() async {
    final saved = await _read();
    if (saved == null && ref.mounted) {
      state = const AsyncData(CloudAccess.missing);
    }
    return saved;
  }

  /// Notes that the Worker refused the password. It stays saved, so a server
  /// that takes it back works again after a restart.
  void markRefused() {
    if (ref.mounted) state = const AsyncData(CloudAccess.refused);
  }

  /// Asks the Worker about [typed] and saves it only when accepted.
  ///
  /// Spaces around it are dropped, because phone keyboards add one after a
  /// pasted word. Throws when the device cannot keep the password.
  Future<CloudPasswordCheck> enter(String typed) async {
    final password = typed.trim();
    final address = ref.read(cloudAddressProvider);
    if (address == null) return CloudPasswordCheck.unreachable;
    final answer = await checkCloudPassword(
      ref.read(bridgeHttpClientProvider),
      address,
      password,
    );
    if (answer != CloudPasswordCheck.accepted) return answer;
    await ref.read(cloudPasswordStorageProvider).write(password);
    if (ref.mounted) state = const AsyncData(CloudAccess.ready);
    return answer;
  }

  /// Removes the password from this device.
  Future<void> forget() async {
    await ref.read(cloudPasswordStorageProvider).delete();
    if (ref.mounted) ref.invalidateSelf();
  }

  /// A protected store that cannot answer reads as empty: entering the
  /// password again is the way out either way.
  Future<String?> _read() async {
    try {
      return await ref.read(cloudPasswordStorageProvider).read();
    } on Exception {
      return null;
    }
  }
}
