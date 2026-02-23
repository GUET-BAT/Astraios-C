import 'package:flutter/foundation.dart';
import '../model/user_info_model.dart';
import '../repositories/user_repository.dart';

/// Me 页面的 ViewModel，负责持有 UI 状态并调度数据请求
class MeViewModel extends ChangeNotifier {
  final UserRepository _repository;

  UserInfoModel? userInfo;
  bool isLoading = false;
  String? error;

  MeViewModel({UserRepository? repository})
      : _repository = repository ?? UserRepository.instance;

  Future<void> loadUserInfo({String? userId}) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final info = await _repository.fetchUserInfo(userId: userId);
      
      // 如果头像为空或者只是一个 key，尝试获取预签名 URL
      if (info.avatar.isEmpty && !info.avatar.startsWith('http')) {
        final presignedUrl = await _repository.fetchPresignedUrl(info.avatar);
        if (presignedUrl != null) {
          userInfo = info.copyWith(avatar: presignedUrl);
        } else {
          userInfo = info;
        }
      } else if (info.avatar.isEmpty) {
        // 如果头像为空，可以获取一个默认头像
        final defaultAvatar = await _repository.fetchPresignedUrl('default_avatar.png');
        if (defaultAvatar != null) {
          userInfo = info.copyWith(avatar: defaultAvatar);
        } else {
          userInfo = info;
        }
      } else {
        userInfo = info;
      }
    } catch (_) {
      error = '加载用户信息失败';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}


