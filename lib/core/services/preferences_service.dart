import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._preferences);

  final SharedPreferencesAsync _preferences;

  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    return await _preferences.getBool(key) ?? defaultValue;
  }

  Future<void> setBool(String key, bool value) =>
      _preferences.setBool(key, value);
  Future<String?> getString(String key) => _preferences.getString(key);
  Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);
  Future<void> remove(String key) => _preferences.remove(key);

  Future<void> clear() => _preferences.clear();
}
