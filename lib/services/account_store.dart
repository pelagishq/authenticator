import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/otp_account.dart';

class SecureAccountStore {
  static const _key = 'Pelagis_accounts_v2';
  static const _biometricKey = 'Pelagis_biometric_enabled';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static bool? _cachedBiometricEnabled;
  static Future<bool>? _biometricRequest;
  static Future<List<OtpAccount>>? _accountsRequest;

  void preload() {
    getBiometricEnabled();
    load();
  }

  Future<List<OtpAccount>> load() async {
    if (_accountsRequest != null) return _accountsRequest!;

    _accountsRequest = _storage.read(key: _key).then((raw) {
      if (raw == null || raw.isEmpty) return <OtpAccount>[];
      final items = jsonDecode(raw) as List<dynamic>;
      return items
          .map((item) => OtpAccount.fromJson(item as Map<String, dynamic>))
          .toList();
    }).catchError((Object error, StackTrace stackTrace) {
      _accountsRequest = null;
      Error.throwWithStackTrace(error, stackTrace);
    });

    return _accountsRequest!;
  }

  Future<void> save(List<OtpAccount> accounts) async {
    await _storage.write(
      key: _key,
      value: jsonEncode(accounts.map((account) => account.toJson()).toList()),
    );
    _accountsRequest = Future<List<OtpAccount>>.value(
      List<OtpAccount>.of(accounts),
    );
  }

  Future<bool> getBiometricEnabled() async {
    if (_cachedBiometricEnabled != null) return _cachedBiometricEnabled!;
    if (_biometricRequest != null) return _biometricRequest!;

    _biometricRequest = _storage.read(key: _biometricKey).then((raw) {
      _cachedBiometricEnabled = raw == 'true';
      return _cachedBiometricEnabled!;
    }).catchError((Object error, StackTrace stackTrace) {
      _biometricRequest = null;
      Error.throwWithStackTrace(error, stackTrace);
    });

    return _biometricRequest!;
  }

  Future<void> setBiometricEnabled(bool enabled) {
    _cachedBiometricEnabled = enabled;
    _biometricRequest = Future<bool>.value(enabled);
    return _storage.write(key: _biometricKey, value: enabled.toString());
  }
}
