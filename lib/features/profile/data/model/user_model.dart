class UserModel {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? avatarUrl;
  final String role;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.avatarUrl,
    required this.role,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      avatarUrl: json['avatar_url'],
      role: json['role'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'avatar_url': avatarUrl,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? avatarUrl,
    String? role,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      createdAt: createdAt,
    );
  }
}
