import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferenceHandler {
  static late SharedPreferences _prefs;
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static const _keyIsLogin = "is_logged_in";
  static const _keyThemeMode = "theme_mode";
  static const _keyLanguage = "app_language";

  static Future<void> setLogin(bool isLogin) async {
    await _prefs.setBool(_keyIsLogin, isLogin);
  }

  static bool get isLogin {
    return _prefs.getBool(_keyIsLogin) ?? false;
  }

  static Future<void> logOut() async {
    await _prefs.remove(_keyIsLogin);
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_keyThemeMode, mode.name);
  }

  static ThemeMode get themeMode {
    final modeStr = _prefs.getString(_keyThemeMode);
    if (modeStr == ThemeMode.dark.name) {
      return ThemeMode.dark;
    } else if (modeStr == ThemeMode.light.name) {
      return ThemeMode.light;
    }
    return ThemeMode.light;
  }

  static Future<void> setLanguage(String langCode) async {
    await _prefs.setString(_keyLanguage, langCode);
  }

  static String get language {
    return _prefs.getString(_keyLanguage) ?? 'id';
  }
}
