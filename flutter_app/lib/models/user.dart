import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String email;
  final String? token;
  final String? refreshToken;
  final String role;

  const User({
    required this.id,
    required this.email,
    this.token,
    this.refreshToken,
    this.role = 'USER',
  });

  bool get isAdmin => role == 'ADMIN';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      email: json['email'] as String,
      token: json['token'] as String?,
      refreshToken: json['refreshToken'] as String?,
      role: json['role'] as String? ?? 'USER',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'token': token,
      'refreshToken': refreshToken,
      'role': role,
    };
  }

  User copyWith({
    int? id,
    String? email,
    String? token,
    String? refreshToken,
    String? role,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      role: role ?? this.role,
    );
  }

  @override
  List<Object?> get props => [id, email, token, refreshToken, role];
}
