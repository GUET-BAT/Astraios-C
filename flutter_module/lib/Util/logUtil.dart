import 'package:flutter/foundation.dart';

/// 统一日志工具，默认带上 "GUET" 标签。
/// 使用 [guetLog] 可只传内容，或传入子标签与内容。
class LogUtil {
  LogUtil._();

  static const String _defaultTag = 'GUET_LOG';

  /// 使用默认标签 GUET 打印日志。
  /// [msg] 打印内容
  /// [tag] 可选子标签（如页面名、模块名），有则输出为 [GUET][tag] msg
  static void guetLog(String msg, [String? tag]) {
    if (tag != null && tag.isNotEmpty) {
      debugPrint('[$_defaultTag][$tag] $msg');
    } else {
      debugPrint('[$_defaultTag] $msg');
    }
  }

  /// Info 级别
  static void guetLogI(String msg, [String? tag]) {
    if (tag != null && tag.isNotEmpty) {
      debugPrint('[$_defaultTag][$tag] $msg');
    } else {
      debugPrint('[$_defaultTag] $msg');
    }
  }

  /// Warning 级别
  static void guetLogW(String msg, [String? tag]) {
    final prefix = tag != null && tag.isNotEmpty ? '[$_defaultTag][$tag]' : '[$_defaultTag]';
    debugPrint('$prefix ⚠ $msg');
  }

  /// Error 级别：仅内容或带子标签
  static void guetLogE(String msg, [String? tag]) {
    final prefix = tag != null && tag.isNotEmpty ? '[$_defaultTag][$tag]' : '[$_defaultTag]';
    debugPrint('$prefix ❌ $msg');
  }

  /// Error 级别：带异常与栈
  static void guetLogEWithError(String msg, Object? error, [StackTrace? stackTrace, String? tag]) {
    final prefix = tag != null && tag.isNotEmpty ? '[$_defaultTag][$tag]' : '[$_defaultTag]';
    debugPrint('$prefix ❌ $msg');
    if (error != null) debugPrint('$prefix $error');
    if (stackTrace != null) debugPrint('$prefix $stackTrace');
  }
}
