import 'package:flutter/material.dart';
import 'services/native_channel_service.dart';
import 'util/shared_preference_util.dart';
import 'repositories/user_repository.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  String _userDisplayName = '游客';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadUserInfo();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 当应用从后台恢复或页面重新可见时，刷新用户信息
    if (state == AppLifecycleState.resumed) {
      _loadUserInfo();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 页面依赖变化时（如从登录页返回），刷新用户信息
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    // 先从原生 SessionManager 获取登录状态和用户名，保证多次登录/退出后一致
    final native = await NativeChannelService.getUserData();
    if (!mounted) return;

    final bool isLoggedIn = (native['isLoggedIn'] == true) && (native['isGuest'] != true);
    final String nativeName = (native['userName'] as String?) ?? '';

    // 每次有登录态时把原生 token 同步到 Flutter，保证后续请求都带新 token
    if (isLoggedIn) {
      final accessToken = native['accessToken'] as String?;
      final refreshToken = native['refreshToken'] as String?;
      if (accessToken != null && accessToken.isNotEmpty) {
        await SharedPreferenceUtil.saveTokensFromNative(accessToken, refreshToken);
      }
    }

    if (!isLoggedIn) {
      setState(() {
        _userDisplayName = '游客';
        _isLoading = false;
      });
      return;
    }

    try {
      // 尝试从后端获取更完整的用户信息
      final info = await UserRepository.instance.fetchUserInfo();
      final name = info.nickName.isNotEmpty ? info.nickName : info.userId;
      if (mounted) {
        setState(() {
          _userDisplayName = name.isNotEmpty ? name : (nativeName.isNotEmpty ? nativeName : '已登录');
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _userDisplayName = nativeName.isNotEmpty ? nativeName : '已登录';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, // 禁用返回按钮，避免返回到原生后再复用错误路由
        title: const Text('主页'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 显示用户名/游客状态
            if (_isLoading)
              const CircularProgressIndicator()
            else
              Text(
                _userDisplayName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            const SizedBox(height: 20),
            const Text(
              '主页（Flutter）',
              style: TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await NativeChannelService.showToast('来自主页的Toast');
              },
              child: const Text('显示Toast'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                await NativeChannelService.navigateToPage(1);
              },
              child: const Text('跳转到视频页'),
            ),
          ],
        ),
      ),
    );
  }
}


