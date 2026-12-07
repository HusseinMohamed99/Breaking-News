import 'package:shared_preferences/shared_preferences.dart';

class CacheHelper {
  static late SharedPreferences sharedPreferences;
  static bool _initialized = false;

  static Future<void> init() async {
    sharedPreferences = await SharedPreferences.getInstance();
    _initialized = true;
  }

  static Future<bool> putBoolean({
    required String key,
    required bool value,
  }) async {
    if (!_initialized) return false;
    return sharedPreferences.setBool(key, value);
  }

  static bool? getBoolean({
    required String key,
  }) {
    if (!_initialized) return null;
    return sharedPreferences.getBool(key);
  }

  static dynamic getData({
    required String key,
  }) {
    if (!_initialized) return null;
    return sharedPreferences.get(key);
  }

  static Future<bool> saveData({
    required String key,
    required dynamic value,
  }) async {
    if (!_initialized) return false;
    if (value is String) return sharedPreferences.setString(key, value);
    if (value is bool) return sharedPreferences.setBool(key, value);
    if (value is int) return sharedPreferences.setInt(key, value);

    return sharedPreferences.setDouble(key, value);
  }

  static Future<bool> removeData({
    required String key,
  }) async {
    if (!_initialized) return false;
    return sharedPreferences.remove(key);
  }

  static List<String> getStringList({required String key}) {
    if (!_initialized) return <String>[];
    return List<String>.from(
      sharedPreferences.getStringList(key) ?? const <String>[],
    );
  }

  static Future<bool> putStringList({
    required String key,
    required List<String> value,
  }) async {
    if (!_initialized) return false;
    return sharedPreferences.setStringList(key, value);
  }

  static String? getString({required String key}) {
    if (!_initialized) return null;
    return sharedPreferences.getString(key);
  }

  static Future<bool> putString({
    required String key,
    required String value,
  }) async {
    if (!_initialized) return false;
    return sharedPreferences.setString(key, value);
  }
}
