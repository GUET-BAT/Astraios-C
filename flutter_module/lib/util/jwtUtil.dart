import 'dart:convert';
import 'dart:typed_data';

/// JWT Token解析工具类
class JwtUtil {
  /// 解析JWT Token的Payload（核心业务数据）
  /// [token] 待解析的JWT Token字符串
  /// 返回值：解析后的Payload Map（失败返回空Map）
  static Map<String, dynamic> parseJwtPayload(String token) {
    try {
      // 1. 校验Token格式（必须包含2个分隔符.）
      final parts = token.split('.');
      if (parts.length != 3) {
        throw const FormatException('JWT Token格式错误，必须包含Header.Payload.Signature三部分');
      }

      // 2. 提取Payload部分（索引1），处理Base64URL编码兼容
      String payload = parts[1];
      // Base64URL转标准Base64（替换-→+，_→/）
      payload = payload.replaceAll('-', '+').replaceAll('_', '/');
      // 补全Base64填充字符=（避免解码失败）
      payload = _padBase64(payload);

      // 3. Base64解码并转换为JSON
      final Uint8List decodedBytes = base64.decode(payload);
      final String decodedString = utf8.decode(decodedBytes);
      final Map<String, dynamic> payloadMap = json.decode(decodedString);

      return payloadMap;
    } catch (e) {
      print('JWT解析失败：$e');
      return {};
    }
  }

  /// 解析JWT Token的Header
  /// [token] 待解析的JWT Token字符串
  /// 返回值：解析后的Header Map（失败返回空Map）
  static Map<String, dynamic> parseJwtHeader(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw const FormatException('JWT Token格式错误');
      }

      String header = parts[0];
      header = header.replaceAll('-', '+').replaceAll('_', '/');
      header = _padBase64(header);

      final Uint8List decodedBytes = base64.decode(header);
      final String decodedString = utf8.decode(decodedBytes);
      final Map<String, dynamic> headerMap = json.decode(decodedString);

      return headerMap;
    } catch (e) {
      print('JWT Header解析失败：$e');
      return {};
    }
  }

  /// 检查Token是否过期
  /// [token] 待检查的JWT Token字符串
  /// 返回值：true=已过期，false=未过期/解析失败
  static bool isTokenExpired(String token) {
    final payload = parseJwtPayload(token);
    if (payload.isEmpty || !payload.containsKey('exp')) {
      return true; // 无过期时间默认视为过期
    }

    // 将Unix时间戳（秒）转为DateTime
    final int expTimestamp = payload['exp'] as int;
    final DateTime expireTime =
    DateTime.fromMillisecondsSinceEpoch(expTimestamp * 1000);
    final DateTime now = DateTime.now();

    // 对比当前时间和过期时间（提前10秒判定过期，避免临界值问题）
    return now.isAfter(expireTime.subtract(const Duration(seconds: 10)));
  }

  /// 获取Token中的用户名
  /// [token] JWT Token字符串
  /// 返回值：用户名（空字符串表示解析失败）
  static String getUsernameFromToken(String token) {
    final payload = parseJwtPayload(token);
    return payload['username']?.toString() ?? '';
  }

  /// 获取Token中的用户唯一ID（sub字段）
  /// [token] JWT Token字符串
  /// 返回值：用户ID（空字符串表示解析失败）
  static String getUserIdFromToken(String token) {
    final payload = parseJwtPayload(token);
    return payload['sub']?.toString() ?? '';
  }

  /// 补全Base64编码的填充字符=
  /// Base64编码长度必须是4的倍数，不足补=
  static String _padBase64(String base64Str) {
    int padLength = (4 - (base64Str.length % 4)) % 4;
    return base64Str.padRight(base64Str.length + padLength, '=');
  }
}