import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the Freesound key is kept: the phone's keychain, not plain settings.
abstract interface class KeyStore {
  Future<String?> read();
  Future<void> write(String? key);
}

class SecureKeyStore implements KeyStore {
  static const _name = 'freesound_key';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String? key) => key == null
      ? _storage.delete(key: _name)
      : _storage.write(key: _name, value: key);
}

class Settings extends ChangeNotifier {
  Settings._(this._prefs, this._keys, this._freesoundKey);

  static Future<Settings> load(SharedPreferences prefs, KeyStore keys) async {
    String? key;
    try {
      key = await keys.read();
    } on Exception {
      // The keychain can be unreadable, for example after restoring a backup.
      // The user can then simply enter the key again.
      debugPrint('Could not read the Freesound key');
    }
    return Settings._(prefs, keys, key);
  }

  final SharedPreferences _prefs;
  final KeyStore _keys;
  String? _freesoundKey;

  String? get freesoundKey => _freesoundKey;

  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_prefs.getString('themeMode')] ??
      ThemeMode.system;

  bool get vibrate => _prefs.getBool('vibrate') ?? true;

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString('themeMode', mode.name);
    notifyListeners();
  }

  Future<void> setVibrate(bool value) async {
    await _prefs.setBool('vibrate', value);
    notifyListeners();
  }

  Future<void> setFreesoundKey(String? key) async {
    final clean = key?.trim();
    final value = clean == null || clean.isEmpty ? null : clean;
    await _keys.write(value);
    _freesoundKey = value;
    notifyListeners();
  }
}
