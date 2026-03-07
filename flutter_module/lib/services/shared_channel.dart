import 'package:flutter/services.dart';
import '../repositories/user_repository.dart';
import '../services/native_channel_service.dart';
import '../util/shared_preference_util.dart';

/// 统一管理 MethodChannel 的调用与分发
class SharedChannel {
  SharedChannel._();

  static final SharedChannel instance = SharedChannel._();

  /// 频道名称（原生与 Flutter 保持一致）
  static const String channelName = 'com.example.guetapp/native';

  /// 示例：供 switch 使用的常量
  static const String httpRequest = 'httpRequest';
  static const String flutterLogin = 'flutterLogin';
  static const String flutterRegister = 'flutterRegister';
  static const String flutterLogout = 'flutterLogout';
  static const String editHyperlinkAlert = 'EditHyperlinkAlert';

  /// Token refresh 失败：通知原生跳转到 LoginActivity 并提示
  static const String sessionExpired = 'sessionExpired';

  final MethodChannel _channel = const MethodChannel(channelName);

  /// 初始化：注册默认回调
  void setup() {
    _channel.setMethodCallHandler(_onMethodCall);
  }

  /// Flutter 主动调原生
  Future<T?> invoke<T>(String method, [dynamic arguments]) {
    return _channel.invokeMethod<T>(method, arguments);
  }

  /// 默认分发逻辑
  Future<dynamic> _onMethodCall(MethodCall call) async {
    switch (call.method) {
      case flutterLogin:
        return _handleFlutterLogin(call);
      case flutterRegister:
        return _handleFlutterRegister(call);
      case flutterLogout:
        return _handleFlutterLogout();
      case httpRequest:
        // 可在此集中处理原生请求网络的透传，这里返回一个占位
        return {'status': 200, 'msg': 'mock httpRequest'};
      case editHyperlinkAlert:
        // 示例占位：返回 true 代表已处理
        return true;
      case sessionExpired:
        // 通知原生：会话过期，需要跳转登录页
        return _handleSessionExpired(call);
      default:
        return null;
    }
  }

  /// 登录：调用 UserRepository 发起网络请求，返回登录结果
  /// 原生通过返回值判断登录状态并更新 SessionManager想
  Future<Map<String, dynamic>> _handleFlutterLogin(MethodCall call) async {
    try {
      final args = Map<String, dynamic>.from(call.arguments as Map);
      final userName = args['userName'] as String? ?? '';
      final passWord = args['passWord'] as String? ?? '';

      // 调用 UserRepository 发起登录请求
      final loginModel = await UserRepository.instance.login(
        userName: userName,
        passWord: passWord,
      );

      // 每次登录成功都保存新 token，后续请求由 TokenInterceptor 自动带新 token
      if (loginModel.isSuccess && loginModel.data != null) {
        await SharedPreferenceUtil.saveLoginResult(loginModel);
      }

      // 返回登录结果（原生根据 status、accessToken、refreshToken、userName 判断登录状态）
      return {
        'status': loginModel.isSuccess ? 0 : loginModel.code,
        'msg': loginModel.msg,
        'accessToken': loginModel.data?.accessToken ?? '',
        'refreshToken': loginModel.data?.refreshToken ?? '',
        'userName': userName,
      };
    } catch (e) {
      // 异常时返回错误信息
      return {
        'status': 500,
        'msg': '登录失败: $e',
        'accessToken': '',
        'refreshToken': '',
        'userName': '',
      };
    }

  }

  /// 会话过期：让原生侧跳转登录并提示
  Future<bool> _handleSessionExpired(MethodCall call) async {
    try {
      final args = call.arguments is Map ? Map<String, dynamic>.from(call.arguments as Map) : <String, dynamic>{};
      // 复用 NativeChannelService 的通用 callNativeFunction（如果可用）
      // 这里只负责把“会话过期”这个语义交给原生处理
      final message = (args['message'] as String?) ?? '您的身份信息已过期，请重新登录';
      await NativeChannelService.callNativeFunction('logout', params: {
        'message': message,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> _handleFlutterLogout() async {
    try {
      await SharedPreferenceUtil.clear();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 注册：调用 UserRepository 发起网络请求，返回注册结果
  /// 只返回bool值给原生，true表示注册成功，false表示注册失败
  Future<int?> _handleFlutterRegister(MethodCall call) async {

    try {
      final args = Map<String, dynamic>.from(call.arguments as Map);
      final username = args['userName'] as String? ?? '';
      final password = args['passWord'] as String? ?? '';

      // 调用 UserRepository 发起注册请求
      final result = await UserRepository.instance.register(
        username: username,
        password: password,
      );

      // 检查注册结果
      final code = result['code'] as int?;

      return code;
    } catch (e) {
      // 异常时返回false
      return -1;
    }
  }
}

