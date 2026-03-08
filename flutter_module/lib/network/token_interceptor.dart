import 'dart:async';

import 'package:dio/dio.dart';

import '../Util/logUtil.dart';
import '../services/native_channel_service.dart';
import '../util/shared_preference_util.dart';

/// Token 拦截器：
/// - 请求前：若本地有 accessToken，则自动加入请求头 Authorization: Bearer <accessToken>
/// - 响应后：若业务 code==7（accessToken 过期），则用 refreshToken 调 api/v1/auth/refresh 换新 token，
///           更新本地后重放原请求
class TokenInterceptor extends Interceptor {
  TokenInterceptor(this._dio);

  final Dio _dio;

  static const _tag = 'Token';
  static const _extraSkipAuth = 'skipAuth';
  static const _extraRetried = 'retried';

  Future<void>? _refreshing;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      final skip = options.extra[_extraSkipAuth] == true;
      if (!skip) {
        // 如果调用方已手动设置 Authorization，则不覆盖
        final hasAuthHeader = options.headers.keys.any(
          (k) => k.toLowerCase() == 'authorization',
        );
        if (!hasAuthHeader) {
          final token = await SharedPreferenceUtil.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        }
      }
    } catch (e) {
      LogUtil.guetLogW('onRequest attach token failed: $e', _tag);
    }
    handler.next(options);
  }

  /// 是否为退出登录请求（此类请求收到 401/code7 时不重试，仅清 token 并通知原生）
  bool _isLogoutRequest(RequestOptions options) {
    final path = (options.uri.path).toLowerCase();
    return path.contains('logout');
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    try {
      final data = err.response?.data;
      if (data is Map) {
        final code = data['code'];
        final isExpiredCode = code is num ? code.toInt() == 7 : code == 7;
        final skip = err.requestOptions.extra[_extraSkipAuth] == true;
        final retried = err.requestOptions.extra[_extraRetried] == true;

        if (isExpiredCode && !skip && !retried) {
          LogUtil.guetLogW('accessToken expired(code=7) in onError, refreshing...', _tag);

          if (_isLogoutRequest(err.requestOptions)) {
            await SharedPreferenceUtil.clear();
            await NativeChannelService.callNativeFunction('logout', params: {
              'message': '您的身份信息已过期，请重新登录',
            });
            handler.next(err);
            return;
          }

          await _refreshAccessTokenIfNeeded();

          final newAccess = await SharedPreferenceUtil.getAccessToken();
          if (newAccess == null || newAccess.isEmpty) {
            handler.next(err);
            return;
          }

          final RequestOptions req = err.requestOptions;
          final Options opts = Options(
            method: req.method,
            headers: Map<String, dynamic>.from(req.headers)
              ..['Authorization'] = 'Bearer $newAccess',
            responseType: req.responseType,
            contentType: req.contentType,
            followRedirects: req.followRedirects,
            receiveDataWhenStatusError: req.receiveDataWhenStatusError,
            validateStatus: req.validateStatus,
            sendTimeout: req.sendTimeout,
            receiveTimeout: req.receiveTimeout,
            extra: Map<String, dynamic>.from(req.extra)..[_extraRetried] = true,
          );

          try {
            final retryResponse = await _dio.request<dynamic>(
              req.path,
              data: req.data,
              queryParameters: req.queryParameters,
              options: opts,
              cancelToken: req.cancelToken,
              onReceiveProgress: req.onReceiveProgress,
              onSendProgress: req.onSendProgress,
            );
            handler.resolve(retryResponse);
            return;
          } catch (e) {
            LogUtil.guetLogW('onError retry failed: $e', _tag);
          }
        }
      }
    } catch (e) {
      LogUtil.guetLogW('onError refresh/retry failed: $e', _tag);
    }
    handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) async {
    try {
      final data = response.data;
      if (data is Map) {
        final code = data['code'];
        final isExpiredCode = code is num ? code.toInt() == 7 : code == 7;

        final skip = response.requestOptions.extra[_extraSkipAuth] == true;
        final retried = response.requestOptions.extra[_extraRetried] == true;

        if (isExpiredCode && !skip && !retried) {
          LogUtil.guetLogW('accessToken expired(code=7), refreshing...', _tag);

          await _refreshAccessTokenIfNeeded();

          final newAccess = await SharedPreferenceUtil.getAccessToken();
          if (newAccess == null || newAccess.isEmpty) {
            handler.next(response);
            return;
          }

          final RequestOptions req = response.requestOptions;
          final Options opts = Options(
            method: req.method,
            headers: Map<String, dynamic>.from(req.headers)
              ..['Authorization'] = 'Bearer $newAccess',
            responseType: req.responseType,
            contentType: req.contentType,
            followRedirects: req.followRedirects,
            receiveDataWhenStatusError: req.receiveDataWhenStatusError,
            validateStatus: req.validateStatus,
            sendTimeout: req.sendTimeout,
            receiveTimeout: req.receiveTimeout,
            extra: Map<String, dynamic>.from(req.extra)..[_extraRetried] = true,
          );

          final retryResponse = await _dio.request<dynamic>(
            req.path,
            data: req.data,
            queryParameters: req.queryParameters,
            options: opts,
            cancelToken: req.cancelToken,
            onReceiveProgress: req.onReceiveProgress,
            onSendProgress: req.onSendProgress,
          );

          handler.resolve(retryResponse);
          return;
        }
      }
    } catch (e) {
      LogUtil.guetLogW('onResponse refresh/retry failed: $e', _tag);
    }

    handler.next(response);
  }

  Future<void> _refreshAccessTokenIfNeeded() async {
    if (_refreshing != null) return _refreshing!;

    final completer = Completer<void>();
    _refreshing = completer.future;

    try {
      final refresh = await SharedPreferenceUtil.getRefreshToken();
      if (refresh == null || refresh.isEmpty) {
        LogUtil.guetLogW('no refreshToken, cannot refresh', _tag);
        await SharedPreferenceUtil.clear();
        await NativeChannelService.callNativeFunction('logout', params: {
          'message': '您的身份信息已过期，请重新登录',
        });
        completer.complete();
        return;
      }

      final resp = await _dio.post<dynamic>(
        '/api/v1/users/refresh',
        data: {
          'refresh_token': refresh,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $refresh'},
          extra: {_extraSkipAuth: true},
        ),
      );

      final body = resp.data;
      if (body is Map) {
        final code = body['code'];
        final ok = code is num ? code.toInt() == 0 : code == 0;
        final data = body['data'];
        final token = (data is Map) ? (data['access_token'] as String?) : null;

        if (ok && token != null && token.isNotEmpty) {
          await SharedPreferenceUtil.updateAccessToken(token);
          LogUtil.guetLog('refresh success, accessToken updated', _tag);
        } else {
          LogUtil.guetLogW('refresh failed, body=$body', _tag);
          await SharedPreferenceUtil.clear();
          await NativeChannelService.callNativeFunction('logout', params: {
            'message': '您的身份信息已过期，请重新登录',
          });
        }
      } else {
        LogUtil.guetLogW('refresh failed, invalid body=$body', _tag);
        await SharedPreferenceUtil.clear();
        await NativeChannelService.callNativeFunction('logout', params: {
          'message': '您的身份信息已过期，请重新登录',
        });
      }
    } catch (e) {
      LogUtil.guetLogW('refresh exception: $e', _tag);
      await SharedPreferenceUtil.clear();
      await NativeChannelService.callNativeFunction('logout', params: {
        'message': '您的身份信息已过期，请重新登录',
      });
    } finally {
      completer.complete();
      _refreshing = null;
    }
  }
}
