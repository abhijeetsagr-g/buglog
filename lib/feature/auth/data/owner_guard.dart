import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class OwnerGuard {
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  static const _key = "owner_uid";

  OwnerGuard({required this._storage, required this._localAuth});

  Future<bool> isAllowed(String uid) async {
    final ownerUid = await _storage.read(key: _key);
    if (ownerUid != null) return ownerUid == uid;

    // First sign in: ask for the phone's fingerprint or PIN
    final verified = await _localAuth.authenticate(
      localizedReason: 'Confirm you own this device',
    );
    if (verified) await _storage.write(key: _key, value: uid);
    return verified;
  }
}
