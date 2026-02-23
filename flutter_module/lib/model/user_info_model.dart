
class UserInfoModel {
  final String userId;
  final String nickName;
  final String avatar;
  final int gender;
  final String birthday;
  final String bio;
  final String backgroundImage;
  final String country;
  final String province;
  final String city;
  final String school;
  final String major;
  final int graduationYear;
  final String createdAt;
  final String updatedAt;

  UserInfoModel({
    required this.userId,
    required this.nickName,
    required this.avatar,
    this.gender = 0,
    this.birthday = '',
    this.bio = '',
    this.backgroundImage = '',
    this.country = '',
    this.province = '',
    this.city = '',
    this.school = '',
    this.major = '',
    this.graduationYear = 0,
    this.createdAt = '',
    this.updatedAt = '',
  });

  UserInfoModel copyWith({
    String? userId,
    String? nickName,
    String? avatar,
    int? gender,
    String? birthday,
    String? bio,
    String? backgroundImage,
    String? country,
    String? province,
    String? city,
    String? school,
    String? major,
    int? graduationYear,
    String? createdAt,
    String? updatedAt,
  }) {
    return UserInfoModel(
      userId: userId ?? this.userId,
      nickName: nickName ?? this.nickName,
      avatar: avatar ?? this.avatar,
      gender: gender ?? this.gender,
      birthday: birthday ?? this.birthday,
      bio: bio ?? this.bio,
      backgroundImage: backgroundImage ?? this.backgroundImage,
      country: country ?? this.country,
      province: province ?? this.province,
      city: city ?? this.city,
      school: school ?? this.school,
      major: major ?? this.major,
      graduationYear: graduationYear ?? this.graduationYear,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// 从完整接口 JSON 解析出用户信息
  factory UserInfoModel.fromApiJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final userInfo = data['user_info'] as Map<String, dynamic>? ?? {};

    return UserInfoModel(
      userId: userInfo['user_id'] as String? ?? '',
      nickName: (userInfo['nickname'] ?? userInfo['nickName']) as String? ?? '',
      avatar: userInfo['avatar'] as String? ?? '',
      gender: userInfo['gender'] as int? ?? 0,
      birthday: userInfo['birthday'] as String? ?? '',
      bio: userInfo['bio'] as String? ?? '',
      backgroundImage: userInfo['backgroundImage'] as String? ?? '',
      country: userInfo['country'] as String? ?? '',
      province: userInfo['province'] as String? ?? '',
      city: userInfo['city'] as String? ?? '',
      school: userInfo['school'] as String? ?? '',
      major: userInfo['major'] as String? ?? '',
      graduationYear: userInfo['graduation_year'] as int? ?? 0,
      createdAt: userInfo['created_at'] as String? ?? '',
      updatedAt: userInfo['updated_at'] as String? ?? '',
    );
  }
}
