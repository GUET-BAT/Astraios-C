import 'dart:async';
import 'package:dio/dio.dart';
import '../Util/logUtil.dart';
import 'token_interceptor.dart';
import 'log_interceptor.dart';


class HttpUnit {
  HttpUnit._internal() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://astraios.g-oss.top',
    ));

    // 添加鉴权拦截器（自动携带 accessToken，code==7 时自动 refresh 并重试）
    _dio.interceptors.add(TokenInterceptor(_dio));

    // 添加日志拦截器
    _dio.interceptors.add(AppLogInterceptor());
  }

  static final HttpUnit shared = HttpUnit._internal();

  late Dio _dio;

  /// 获取 Dio 实例（用于高级配置）
  Dio get dio => _dio;


  Future<Map<String, dynamic>> get({
    required String path,
    Map<String, dynamic>? parameters,

  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: parameters,
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      // 处理 Dio 错误
      return _handleDioError(e);
    } catch (e) {
      // 处理其他错误
      return {
        'code': -1,
        'msg': '网络请求失败: $e',
        'data': null,
      };
    }
  }


  Future<Map<String, dynamic>> post({
    required String path,
    Map<String, dynamic>? body,

  }) async {
    try {
      LogUtil.guetLog('post请求 path=$path body=$body');
      final response = await _dio.post(
        path,
        data: body,
      );
      final res  = response.data as Map<String, dynamic>;
      LogUtil.guetLog('post返回 $res');
      return res ;
    } on DioException catch (e) {
      // 处理 Dio 错误
      LogUtil.guetLog('post请求失败 path=$path error=$e');
      return _handleDioError(e);
    } catch (e) {
      // 处理其他错误
      return {
        'code': -1,
        'msg': '网络请求失败: $e',
        'data': null,
      };
    }
  }

  /// 处理 Dio 错误，转换为统一的错误格式
  Map<String, dynamic> _handleDioError(DioException error) {
    String errorMsg = '网络请求失败';
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        errorMsg = '请求超时，请检查网络连接';
        break;
      case DioExceptionType.badResponse:
        // 服务器返回了错误状态码
        errorMsg = '服务器错误: ${error.response?.statusCode}';
        break;
      case DioExceptionType.cancel:
        errorMsg = '请求已取消';
        break;
      case DioExceptionType.connectionError:
        errorMsg = '网络连接失败，请检查网络';
        break;
      default:
        errorMsg = error.message ?? '未知错误';
    }

    return {
      'code': error.response?.statusCode ?? -1,
      'msg': errorMsg,
      'data': null,
    };
  }
}


