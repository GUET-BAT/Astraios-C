import 'package:flutter_module/Util/logUtil.dart';

import '../model/user_info_model.dart';
import '../model/login_model.dart';
import '../network/http_unit.dart';


class UserRepository {
  UserRepository._internal();
  static final UserRepository instance = UserRepository._internal();
  String tag = '登录';

  /// 登录接口，返回 LoginModel
  Future<LoginModel> login({
    required String userName,
    required String passWord,
  }) async {
    final res = await HttpUnit.shared.post(
      path: '/api/v1/users/login',
      body: {
        'username': userName,
        'password': passWord,
      },
    );

    return LoginModel.fromJson(res);
  }

//获取用户信息
  Future<UserInfoModel> fetchUserInfo({String? userId}) async {
    final path = '/api/v1/users/user-data';

    final res = await HttpUnit.shared.get(path: path);

    // 这里可以根据 status / msg 做统一错误处理，当前先简单解析
    return UserInfoModel.fromApiJson(res);
  }

  /// 获取预签名 URL (用于获取头像等)
  Future<String?> fetchPresignedUrl(String objectKey) async {
    try {
      final res = await HttpUnit.shared.get(
        path: '/api/v1/users/presign-url',
      );
      if (res['code'] == 0 && res['data'] != null) {
        return res['data'] as String?;
      }
    } catch (e) {
      LogUtil.guetLogW('获取预签名URL失败: $e');
    }
    return null;
  }

  /// 更新用户资料
  /// 请求体：{ "user_info": { "nickname", "gender", "birthday", "bio", "city", "school", ... } }
  /// 成功响应：{ "code": 0, "message": "", "data": { "user_info": { ... } } }
  Future<Map<String, dynamic>> updateUserInfo({
    required Map<String, dynamic> userInfo,
  }) async {
    try {
      final res = await HttpUnit.shared.post(
        path: '/api/v1/users/user-data',
        body: {
          'user_info': userInfo,
        },
      );
      return res;
    } catch (e, stackTrace) {
      LogUtil.guetLogEWithError('更新用户资料异常', e, stackTrace, tag);
      rethrow;
    }
  }

  /// 更新用户资料并解析成功响应中的 data.user_info 为 UserInfoModel
  Future<UserInfoModel?> updateUserInfoAndParse({
    required Map<String, dynamic> userInfo,
  }) async {
    final res = await updateUserInfo(userInfo: userInfo);
    final code = res['code'] is num ? (res['code'] as num).toInt() : res['code'] as int?;
    if (code != 0) return null;
    return UserInfoModel.fromApiJson(res);
  }

  /// 退出登录
  Future<Map<String, dynamic>> logout() async {
    try {
      final res = await HttpUnit.shared.post(path: '/api/v1/users/logout');
      return res;
    } catch (e, stackTrace) {
      LogUtil.guetLogEWithError('退出登录异常', e, stackTrace, tag);
      rethrow;
    }
  }

  //注册
  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
  }) async {

    try {
      final path = '/api/v1/users/register';
      final body = {'username': username, 'password': password};

      final res = await HttpUnit.shared.post(
        path: path,
        body: body,
      );


      return res;
    } catch (e, stackTrace) {
      LogUtil.guetLogEWithError('注册异常', e, stackTrace, tag);
      rethrow;
    }
  }
}


