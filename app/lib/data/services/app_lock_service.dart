import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';

class AppLockService {
  AppLockService._();
  static final AppLockService instance = AppLockService._();

  static const _storage = FlutterSecureStorage();
  static const _uuidKey = 'folio_device_uuid';
  static const _pinKey = 'folio_app_pin';
  static const _biometricEnabledKey = 'folio_biometric_enabled';

  final LocalAuthentication _auth = LocalAuthentication();

  /// Menghasilkan atau mengambil anonymous device UUID (tanpa login).
  Future<String> getOrCreateDeviceUuid() async {
    final existing = await _storage.read(key: _uuidKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final generated = const Uuid().v4();
    await _storage.write(key: _uuidKey, value: generated);
    return generated;
  }

  Future<bool> isLockEnabled() async {
    final pin = await _storage.read(key: _pinKey);
    final bio = await _storage.read(key: _biometricEnabledKey);
    return (pin != null && pin.isNotEmpty) || bio == 'true';
  }

  Future<bool> isBiometricEnabled() async {
    final bio = await _storage.read(key: _biometricEnabledKey);
    return bio == 'true';
  }

  Future<void> setPin(String? pin) async {
    if (pin == null || pin.isEmpty) {
      await _storage.delete(key: _pinKey);
    } else {
      final encoded = base64Encode(utf8.encode(pin));
      await _storage.write(key: _pinKey, value: encoded);
    }
  }

  Future<bool> verifyPin(String input) async {
    final stored = await _storage.read(key: _pinKey);
    if (stored == null) return true;
    return base64Encode(utf8.encode(input)) == stored;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: _biometricEnabledKey,
      value: enabled ? 'true' : 'false',
    );
  }

  Future<bool> authenticateBiometric() async {
    try {
      final canCheck = await _auth.canCheckBiometrics ||
          await _auth.isDeviceSupported();
      if (!canCheck) return false;
      return await _auth.authenticate(
        localizedReason: 'Buka kunci FOLIO untuk melihat portofolio Anda',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
