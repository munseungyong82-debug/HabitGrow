class UserModel {
  final String id;
  final String email;
  final String nickname;
  final int exp;
  final int points;
  final bool isAdmin; // 관리자 권한

  UserModel({
    required this.id,
    required this.email,
    required this.nickname,
    required this.exp,
    required this.points,
    this.isAdmin = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      nickname: json['nickname'] ?? '',
      exp: json['exp'] ?? 0,
      points: json['points'] ?? 0,
      isAdmin: json['isAdmin'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nickname': nickname,
      'exp': exp,
      'points': points,
      'isAdmin': isAdmin,
    };
  }
}
