import 'package:flutter_module/Util/logUtil.dart';

import '../model/user_info_model.dart';
import '../model/login_model.dart';
import '../network/http_unit.dart';


class UserRepository {
  UserRepository._internal();
  static final UserRepository instance = UserRepository._internal();
  String tag = '注册';

  /// 登录接口，返回 LoginModel
  Future<LoginModel> login({
    required String userName,
    required String passWord,
    int type = 1,
  }) async {
    final res = await HttpUnit.shared.post(
      path: '/login/',
      body: {
        'userName': userName,
        'passWord': passWord,
        'type': type,
      },
    );
    return LoginModel.fromJson(res);
  }

//获取用户信息
  Future<UserInfoModel> fetchUserInfo({String? userId}) async {
    final path = userId == null || userId.isEmpty
        ? '/users/self'
        : '/users/$userId'; // 示例路径，后端确定后可直接替换

    final res = await HttpUnit.shared.get(path: path, parameters: {
      if (userId != null && userId.isNotEmpty) 'user_id': userId,
    });

    // 这里可以根据 status / msg 做统一错误处理，当前先简单解析
    return UserInfoModel.fromApiJson(res);
  }

  //注册
  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
  }) async {

    try {
      final path = '/v1/users/register';
      final body = {'username': username, 'password': password};

      LogUtil.guetLog('请求 path=$path body=$body', tag);

      final res = await HttpUnit.shared.post(
        path: path,
        body: body,
      );

      LogUtil.guetLog('返回 $res', tag);
      return res;
    } catch (e, stackTrace) {
      LogUtil.guetLogEWithError('注册异常', e, stackTrace, tag);
      rethrow;
    }
  }
}


