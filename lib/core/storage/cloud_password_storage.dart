import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the family password of an Android or iPhone app on this device only.
///
/// It belongs to one device, like the pairing token and the parent PIN: no
/// backup, story file or preference ever holds it.
abstract class CloudPasswordStorage {
  /// Reads the password, or null when a parent has not entered one.
  Future<String?> read();

  /// Replaces the password after the Worker accepted it.
  Future<void> write(String value);

  /// Removes the password from this device.
  Future<void> delete();
}

/// Keeps the password in the platform's protected storage.
class SecureCloudPasswordStorage implements CloudPasswordStorage {
  /// Creates a store backed by the platform plugin.
  const SecureCloudPasswordStorage();

  static const _key = 'cloud_family_password';

  /// On iPhone: readable while a book is made behind the lock screen, and left
  /// out of device backups and iCloud Keychain.
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String value) => _storage.write(key: _key, value: value);

  @override
  Future<void> delete() => _storage.delete(key: _key);
}

/// In-memory password store for tests.
class InMemoryCloudPasswordStorage implements CloudPasswordStorage {
  /// Creates a store that optionally starts with a password.
  InMemoryCloudPasswordStorage({this.value});

  /// The password held now.
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;

  @override
  Future<void> delete() async => value = null;
}
