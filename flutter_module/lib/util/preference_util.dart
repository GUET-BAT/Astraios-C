import 'package:shared_preferences/shared_preferences.dart';

import '../model/login_model.dart';

/// SharedPreferences 工具类：保存/读取登录相关信息
///
/// 说明：
/// - 不在本地判断 token 是否过期
/// - token 是否过期仅以服务端接口返回 code==7 为准（由拦截器处理 refresh + 重试）
class PreferenceUtil {
  PreferenceUtil._();

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserName = 'user_name';

  /// 登录成功后保存 accessToken / refreshToken / userName
  static Future<void> saveLoginResult(LoginModel model, String userName) async {
    final prefs = await SharedPreferences.getInstance();
    final data = model.data;
    await prefs.setString(_keyAccessToken, data?.accessToken ?? '');
    await prefs.setString(_keyRefreshToken, data?.refreshToken ?? '');
    await prefs.setString(_keyUserName, userName);
  }

  /// 是否登录：本地是否保存了 accessToken
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString(_keyAccessToken) ?? '';
    return accessToken.isNotEmpty;
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString(_keyAccessToken);
    return (t == null || t.isEmpty) ? null : t;
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString(_keyRefreshToken);
    return (t == null || t.isEmpty) ? null : t;
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_keyUserName);
    return (name == null || name.isEmpty) ? null : name;
  }

  /// refresh 成功后更新 accessToken
  static Future<void> updateAccessToken(String newAccessToken) async {
    if (newAccessToken.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAccessToken, newAccessToken);
  }

  /// 退出登录/清理本地信息
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyRefreshToken);
    await prefs.remove(_keyUserName);
  }
}

