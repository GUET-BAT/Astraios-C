import 'dart:convert';
import 'package:dio/dio.dart';

import '../util/logUtil.dart';

/// 应用自定义日志拦截器
///
/// 用于打印详细的请求和响应信息，便于调试和排查问题
/// 注意：为避免与 Dio 内置的 LogInterceptor 冲突，命名为 AppLogInterceptor
class AppLogInterceptor extends InterceptorsWrapper {
  AppLogInterceptor();

  static const String _tag = 'http_info';

  void _log(String msg) => LogUtil.guetLog(msg, _tag);
  void _logW(String msg) => LogUtil.guetLogW(msg, _tag);
  void _logE(String msg) => LogUtil.guetLogE(msg, _tag);

  /// 按行打印，避免 logcat 截断长内容
  void _logBody(String content) {
    for (final line in content.split('\n')) {
      _log(line);
    }
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _printRequest(options);
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _printResponse(response);
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _printError(err);
    super.onError(err, handler);
  }

  /// 打印请求信息
  void _printRequest(RequestOptions options) {
    _log('═══════════════════════════════════════════════════════════');
    _log('📤 请求信息');
    _log('═══════════════════════════════════════════════════════════');
    _log('🌐 URL: ${options.method} ${options.uri}');
    _log('⏰ 时间: ${DateTime.now().toString().substring(0, 19)}');
    if (options.headers.isNotEmpty) {
      _log('📋 请求头:');
      options.headers.forEach((key, value) {
        _log('   $key: $value');
      });
    }
    if (options.queryParameters.isNotEmpty) {
      _log('🔍 Query参数:');
      options.queryParameters.forEach((key, value) {
        _log('   $key: $value');
      });
    }
    if (options.data != null) {
      _log('📦 请求体:');
      try {
        if (options.data is Map || options.data is List) {
          _logBody(const JsonEncoder.withIndent('   ').convert(options.data));
        } else {
          _logBody(options.data.toString());
        }
      } catch (e) {
        _log('   ${options.data}');
      }
    }
    _log('═══════════════════════════════════════════════════════════');
  }

  /// 打印响应信息
  void _printResponse(Response response) {
    _log('═══════════════════════════════════════════════════════════');
    _log('📥 响应信息');
    _log('═══════════════════════════════════════════════════════════');
    _log('🌐 URL: ${response.requestOptions.method} ${response.requestOptions.uri}');
    _log('✅ 状态码: ${response.statusCode}');
    _log('⏰ 时间: ${DateTime.now().toString().substring(0, 19)}');
    if (response.headers.map.isNotEmpty) {
      _log('📋 响应头:');
      response.headers.map.forEach((key, value) {
        _log('   $key: ${value.join(', ')}');
      });
    }
    if (response.data != null) {
      _log('📦 响应体:');
      try {
        if (response.data is Map || response.data is List) {
          _logBody(const JsonEncoder.withIndent('   ').convert(response.data));
        } else {
          _logBody(response.data.toString());
        }
      } catch (e) {
        _log('   ${response.data}');
      }
    }
    _log('═══════════════════════════════════════════════════════════');
  }

  /// 打印错误信息
  void _printError(DioException error) {
    _logE('═══════════════════════════════════════════════════════════');
    _logE('❌ 错误信息');
    _logE('═══════════════════════════════════════════════════════════');
    _logE('🌐 URL: ${error.requestOptions.method} ${error.requestOptions.uri}');
    _logE('⏰ 时间: ${DateTime.now().toString().substring(0, 19)}');
    _logE('🔴 错误类型: ${error.type}');
    _logE('📝 错误消息: ${error.message}');
    if (error.response != null) {
      _logE('📊 响应状态码: ${error.response?.statusCode}');
      _logE('📋 响应头:');
      error.response?.headers.map.forEach((key, value) {
        _log('   $key: ${value.join(', ')}');
      });
      if (error.response?.data != null) {
        _logE('📦 错误响应体:');
        try {
          if (error.response!.data is Map || error.response!.data is List) {
            _logBody(const JsonEncoder.withIndent('   ').convert(error.response!.data));
          } else {
            _logBody(error.response!.data.toString());
          }
        } catch (e) {
          _log('   ${error.response!.data}');
        }
      }
    } else {
      _logW('无响应数据（可能是网络错误或超时）');
    }
    _logE('═══════════════════════════════════════════════════════════');
  }
}

