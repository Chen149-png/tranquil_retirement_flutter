import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _keyUserRole = 'user_role';
  static const _keyBindingCode = 'binding_code';
  static const _keyUserName = 'user_name';
  static const _keyIsLoggedIn = 'is_logged_in';
  static const _keyEmail = 'user_email';

  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // 登录状态
  static bool get isLoggedIn => _prefs.getBool(_keyIsLoggedIn) ?? false;
  static Future<bool> setLoggedIn(bool value) =>
      _prefs.setBool(_keyIsLoggedIn, value);

  // 邮箱
  static String get email => _prefs.getString(_keyEmail) ?? '';
  static Future<bool> setEmail(String email) =>
      _prefs.setString(_keyEmail, email);

  // 用户角色
  static String get userRole => _prefs.getString(_keyUserRole) ?? 'elder';
  static set userRole(String role) => _prefs.setString(_keyUserRole, role);

  // 绑定码
  static String? get bindingCode => _prefs.getString(_keyBindingCode);
  static set bindingCode(String? code) {
    if (code != null) {
      _prefs.setString(_keyBindingCode, code);
    } else {
      _prefs.remove(_keyBindingCode);
    }
  }

  // 用户名
  static String get userName => _prefs.getString(_keyUserName) ?? '';
  static set userName(String name) => _prefs.setString(_keyUserName, name);

  // 位置守护开关
  static bool get locationGuardEnabled =>
      _prefs.getBool('location_guard_enabled') ?? false;
  static set locationGuardEnabled(bool value) =>
      _prefs.setBool('location_guard_enabled', value);

  // 通用 JSON 列表存取
  static Future<void> saveList(String key, List<Map<String, dynamic>> data) {
    return _prefs.setString(key, jsonEncode(data));
  }

  static List<Map<String, dynamic>> loadList(String key) {
    final str = _prefs.getString(key);
    if (str == null) return [];
    final list = jsonDecode(str) as List;
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> saveMap(String key, Map<String, dynamic> data) {
    return _prefs.setString(key, jsonEncode(data));
  }

  static Map<String, dynamic>? loadMap(String key) {
    final str = _prefs.getString(key);
    if (str == null) return null;
    return jsonDecode(str) as Map<String, dynamic>;
  }
}
