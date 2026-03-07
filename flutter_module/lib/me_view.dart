import 'package:flutter/material.dart';
import 'services/native_channel_service.dart';
import 'repositories/user_repository.dart';
import 'model/user_info_model.dart';
import 'view_model/user_info_view_model.dart';
import 'edit_profile_view.dart';
import 'util/shared_preference_util.dart';
import 'util/image_util.dart';

class MeView extends StatefulWidget {
  const MeView({Key? key}) : super(key: key);

  @override
  State<MeView> createState() => _MeViewState();
}

class _MeViewState extends State<MeView> with WidgetsBindingObserver {
  late final UserInforViewModel _viewModel = UserInforViewModel();
  bool _isGuest = false;
  String? _sessionUserName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 当应用从后台恢复时，刷新用户信息
    if (state == AppLifecycleState.resumed) {
      _loadSession();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 页面依赖变化时（如从登录页返回），刷新用户信息
    _loadSession();
  }

  Future<void> _loadSession() async {
    // 优先从原生 SessionManager 获取登录状态和用户名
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

    setState(() {
      _isGuest = !isLoggedIn;
      _sessionUserName = isLoggedIn && nativeName.isNotEmpty ? nativeName : '游客';
    });

    if (isLoggedIn) {
      await _viewModel.getUserInfor();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false, // 禁用返回按钮，避免返回后复用错误路由
        title: const Text('我的', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              if (_isGuest) ...[
                _buildGuestHeader(),
              ] else ...[
                _buildUserHeader(),
              ],
              const SizedBox(height: 30),
              _buildMenuSection(),
              const SizedBox(height: 30),
              if (!_isGuest) _buildLogoutButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestHeader() {
    return Column(
      children: [
        const SizedBox(height: 20),
        ImageUtil.avatar(null, radius: 45),
        const SizedBox(height: 16),
        Text(
          _sessionUserName ?? '游客',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('登录后即可享受更多精彩内容',
            style: TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 24),
        SizedBox(
          width: 160,
          height: 45,
          child: ElevatedButton(
            onPressed: () async {
              await NativeChannelService.callNativeFunction('navigateToLogin');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              elevation: 0,
            ),
            child: const Text('立即登录', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildUserHeader() {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        if (_viewModel.isLoading) {
          return const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final UserInfoModel? info = _viewModel.userInfo;
        if (info == null) {
          return const SizedBox(
            height: 180,
            child: Center(child: Text('无法获取用户信息')),
          );
        }

        final String displayName = info.nickName.isNotEmpty ? info.nickName : info.userId;
        
        return Column(
          children: [
            const SizedBox(height: 10),
            ImageUtil.avatar(info.avatar, radius: 45),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    displayName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                _getGenderIcon(info.gender),
              ],
            ),
            const SizedBox(height: 6),
            if (info.nickName.isNotEmpty)
              Text('ID: ${info.userId}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            if (info.bio.isNotEmpty) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  info.bio,
                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _getGenderIcon(int gender) {
    if (gender == 1) {
      return const Icon(Icons.male, color: Colors.blue, size: 20);
    } else if (gender == 2) {
      return const Icon(Icons.female, color: Colors.pinkAccent, size: 20);
    }
    return const SizedBox.shrink();
  }

  Widget _buildMenuSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          _buildMenuItem(Icons.person_outline, '编辑资料', _goEditProfile),
          _buildDivider(),
          _buildMenuItem(Icons.settings_outlined, '通用设置', () {
            NativeChannelService.showToast('通用设置');
          }),
          _buildDivider(),
          _buildMenuItem(Icons.info_outline, '关于 Astraios', () {
            NativeChannelService.showToast('版本 1.0.0');
          }),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: Colors.blue[600], size: 24),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 56, endIndent: 16, color: Colors.grey[200]);
  }

  Future<void> _goEditProfile() async {
    final current = _viewModel.userInfo;
    if (current == null) {
      await NativeChannelService.showToast('用户信息加载中，请稍后重试');
      return;
    }

    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditProfileView(initialInfo: current),
      ),
    );

    if (updated == true) {
      await _viewModel.getUserInfor();
      if (!mounted) return;
      await NativeChannelService.showToast('资料更新成功');
    }
  }

  Future<void> _logout() async {
    try {
      final res = await UserRepository.instance.logout();
      final code = res['code'];
      final message = (res['message'] ?? '').toString();

      if (code != 0) {
        if (!mounted) return;
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('退出失败'),
            content: Text(message.isEmpty ? '请求失败，请稍后重试' : message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('确定'),
              ),
            ],
          ),
        );
        return;
      }
    } catch (_) {
      // 接口异常（如 401/code7）时仍清理本地并退出，保证用户能退出
    }

    await SharedPreferenceUtil.clear();

    if (!mounted) return;
    setState(() {
      _isGuest = true;
      _sessionUserName = '游客';
    });

    await NativeChannelService.callNativeFunction('logout');
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: _logout,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('退出登录', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}


