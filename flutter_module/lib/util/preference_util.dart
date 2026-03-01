import 'package:shared_preferences/shared_preferences.dart';

import '../model/login_model.dart';

/// SharedPreferences 工具类：保存/读取登录相关信息
///
/// 说明：
/// - 不在本地判断 token 是否过期
/// - token 是否过期仅以服务端接口返回 code==7 为准（由拦截器处理 refresh + 重试）
class PreferenceUtil {
  PreferenceUtil._();

  /// 统一单例实例（instance）
  static final PreferenceUtil instance = PreferenceUtil._();

  /// SharedPreferences 全局单例：仅初始化一次
  static SharedPreferences? _prefs;
  static Future<SharedPreferences>? _prefsFuture;

  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';

  Future<SharedPreferences> _instance() {
    if (_prefs != null) return Future.value(_prefs!);

    _prefsFuture ??= SharedPreferences.getInstance().then((value) {
      _prefs = value;
      return value;
    });

    return _prefsFuture!;
  }

  Future<void> _setString(String key, String value) async {
    await (await _instance()).setString(key, value);
  }

  Future<String?> _getNonEmptyString(String key) async {
    final value = (await _instance()).getString(key);
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> _remove(String key) async {
    await (await _instance()).remove(key);
  }

  /// 登录成功后保存 accessToken / refreshToken
  Future<void> saveLoginResult(LoginModel model) async {
    final data = model.data;
    await _setString(_keyAccessToken, data?.accessToken ?? '');
    await _setString(_keyRefreshToken, data?.refreshToken ?? '');
  }

  /// 是否登录：本地是否保存了 accessToken
  Future<bool> isLoggedIn() async {
    return (await _getNonEmptyString(_keyAccessToken)) != null;
  }

  Future<String?> getAccessToken() {
    return _getNonEmptyString(_keyAccessToken);
  }

  Future<String?> getRefreshToken() {
    return _getNonEmptyString(_keyRefreshToken);
  }

  /// refresh 成功后更新 accessToken
  Future<void> updateAccessToken(String newAccessToken) async {
    if (newAccessToken.isEmpty) return;
    await _setString(_keyAccessToken, newAccessToken);
  }

  /// 退出登录/清理本地信息
  Future<void> clear() async {
    await _remove(_keyAccessToken);
    await _remove(_keyRefreshToken);
  }
}
