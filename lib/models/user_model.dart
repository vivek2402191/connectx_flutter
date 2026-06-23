class UserModel {
  final int id;
  final String fullName;
  final String email;
  final String? phone;
  final String? avatar;
  final String? bio;
  final String userType;
  final String? gender;
  final bool isOnline;
  final bool isVerified;
  final double walletBalance;
  final String createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.avatar,
    this.bio,
    this.userType = 'user',
    this.gender,
    this.isOnline = false,
    this.isVerified = false,
    this.walletBalance = 0.0,
    this.createdAt = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      bio: json['bio'],
      userType: json['user_type'] ?? 'user',
      gender: json['gender'],
      isOnline: json['is_online'] == 1 || json['is_online'] == true,
      isVerified: json['is_verified'] == 1 || json['is_verified'] == true,
      walletBalance: (json['wallet_balance'] ?? 0).toDouble(),
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'bio': bio,
      'user_type': userType,
      'gender': gender,
    };
  }
}
