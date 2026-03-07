import 'package:flutter/material.dart';
import 'model/user_info_model.dart';
import 'repositories/user_repository.dart';
import 'services/native_channel_service.dart';

/// 编辑资料页：接收当前用户信息，提交后通过 UserRepository 更新
class EditProfileView extends StatefulWidget {
  const EditProfileView({Key? key, required this.initialInfo}) : super(key: key);

  final UserInfoModel initialInfo;

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late TextEditingController _nickNameController;
  late TextEditingController _bioController;
  late TextEditingController _birthdayController;
  late TextEditingController _cityController;
  late TextEditingController _schoolController;
  late int _gender;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nickNameController = TextEditingController(text: widget.initialInfo.nickName);
    _bioController = TextEditingController(text: widget.initialInfo.bio);
    _birthdayController = TextEditingController(text: widget.initialInfo.birthday);
    _cityController = TextEditingController(text: widget.initialInfo.city);
    _schoolController = TextEditingController(text: widget.initialInfo.school);
    _gender = widget.initialInfo.gender;
  }

  @override
  void dispose() {
    _nickNameController.dispose();
    _bioController.dispose();
    _birthdayController.dispose();
    _cityController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  /// 构建与 API 请求示例一致的 user_info 对象
  Map<String, dynamic> _buildUserInfoBody() {
    return {
      'nickname': _nickNameController.text.trim(),
      'gender': _gender,
      'birthday': _birthdayController.text.trim(),
      'bio': _bioController.text.trim(),
      'city': _cityController.text.trim(),
      'school': _schoolController.text.trim(),
    };
  }

  Future<void> _save() async {
    final nickName = _nickNameController.text.trim();
    if (nickName.isEmpty) {
      await NativeChannelService.showToast('昵称不能为空');
      return;
    }

    setState(() => _saving = true);
    try {
      final res = await UserRepository.instance.updateUserInfo(
        userInfo: _buildUserInfoBody(),
      );
      final code = res['code'] is num ? (res['code'] as num).toInt() : res['code'] as int?;
      final message = (res['message'] ?? '') as String;
      if (code == 0 && mounted) {
        Navigator.of(context).pop(true);
      } else {
        if (mounted) {
          await NativeChannelService.showToast(
            message.isNotEmpty ? message : '保存失败',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        await NativeChannelService.showToast('保存失败，请稍后重试');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('编辑资料'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('保存'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nickNameController,
              decoration: const InputDecoration(
                labelText: '昵称',
                border: OutlineInputBorder(),
              ),
              maxLength: 20,
            ),
            const SizedBox(height: 16),
            const Text('性别', style: TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 8),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('保密'),
                  selected: _gender == 0,
                  onSelected: (v) => setState(() => _gender = 0),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('男'),
                  selected: _gender == 1,
                  onSelected: (v) => setState(() => _gender = 1),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('女'),
                  selected: _gender == 2,
                  onSelected: (v) => setState(() => _gender = 2),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _birthdayController,
              decoration: const InputDecoration(
                labelText: '生日',
                hintText: '2000-01-01',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(
                labelText: '个人简介',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
              maxLength: 200,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _cityController,
              decoration: const InputDecoration(
                labelText: '城市',
                hintText: '广州',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _schoolController,
              decoration: const InputDecoration(
                labelText: '学校',
                hintText: '某大学',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('确认'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
