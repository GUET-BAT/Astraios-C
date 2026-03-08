import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/login_model.dart';

/// 本地存储工具（参考 x5 设计：静态 KEY 常量 + 静态异步方法）
///
/// - 通用方法：save/get/remove，以及 Int/Bool/StringList/Map
/// - 登录相关：saveLoginResult、isLoggedIn、getAccessToken、getRefreshToken、updateAccessToken、clear
class SharedPreferenceUtil {
  SharedPreferenceUtil._();

  // ---------- 登录 / Token ----------
  static const String KEY_ACCESS_TOKEN = 'access_token';
  static const String KEY_REFRESH_TOKEN = 'refresh_token';

  // ---------- 通用：String ----------
  static Future<bool> save(String key, String value) async {
    final sp = await SharedPreferences.getInstance();
    return sp.setString(key, value);
  }

  static Future<String?> get(String key) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(key);
  }

  static Future<bool> remove(String key) async {
    final sp = await SharedPreferences.getInstance();
    return sp.remove(key);
  }

  // ---------- Int ----------
  static Future<void> saveInt(String key, int value) async {
    final sp = await SharedPreferences.getInstance();
    sp.setInt(key, value);
  }

  static Future<int?> getInt(String key) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt(key);
  }

  // ---------- Bool ----------
  static Future<void> saveBool(String key, bool value) async {
    final sp = await SharedPreferences.getInstance();
    sp.setBool(key, value);
  }

  static Future<bool?> getBool(String key) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(key);
  }

  // ---------- StringList ----------
  static Future<void> saveStringList(String key, List<String> value) async {
    final sp = await SharedPreferences.getInstance();
    sp.setStringList(key, value);
  }

  static Future<List<String>?> getStringList(String key) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getStringList(key);
  }

  // ---------- Map (JSON) ----------
  static Future<void> saveMap(String key, Map<String, dynamic> value) async {
    final sp = await SharedPreferences.getInstance();
    sp.setString(key, json.encode(value));
  }

  static Future<Map<String, dynamic>> getMap(String key) async {
    final sp = await SharedPreferences.getInstance();
    final value = sp.getString(key) ?? '{}';
    return json.decode(value) as Map<String, dynamic>? ?? {};
  }

  // ---------- 登录相关 ----------

  /// 登录成功后保存 accessToken / refreshToken
  static Future<void> saveLoginResult(LoginModel model) async {
    final data = model.data;
    await save(KEY_ACCESS_TOKEN, data?.accessToken ?? '');
    await save(KEY_REFRESH_TOKEN, data?.refreshToken ?? '');
  }

  /// 是否已登录：本地是否有非空 accessToken
  static Future<bool> isLoggedIn() async {
    final token = await get(KEY_ACCESS_TOKEN);
    return token != null && token.isNotEmpty;
  }

  static Future<String?> getAccessToken() async {
    final v = await get(KEY_ACCESS_TOKEN);
    return (v == null || v.isEmpty) ? null : v;
  }

  static Future<String?> getRefreshToken() async {
    final v = await get(KEY_REFRESH_TOKEN);
    return (v == null || v.isEmpty) ? null : v;
  }

  /// refresh 成功后更新 accessToken
  static Future<void> updateAccessToken(String newAccessToken) async {
    if (newAccessToken.isEmpty) return;
    await save(KEY_ACCESS_TOKEN, newAccessToken);
  }

  /// 从原生回传的登录结果同步 token（每次登录成功后调用，保证后续请求带新 token）
  static Future<void> saveTokensFromNative(String? accessToken, String? refreshToken) async {
    if (accessToken != null && accessToken.isNotEmpty) {
      await save(KEY_ACCESS_TOKEN, accessToken);
    }
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await save(KEY_REFRESH_TOKEN, refreshToken);
    }
  }

  /// 退出登录：清除本地 token
  static Future<void> clear() async {
    await remove(KEY_ACCESS_TOKEN);
    await remove(KEY_REFRESH_TOKEN);
  }

  static Future<void> clearAccessToken() async {
    await remove(KEY_ACCESS_TOKEN);
  }
}
