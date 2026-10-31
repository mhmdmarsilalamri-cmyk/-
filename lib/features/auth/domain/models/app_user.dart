import 'package:equatable/equatable.dart';

enum UserRole { customer, courier, vendor, admin }

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.displayName,
    required this.phoneNumber,
    required this.role,
    required this.createdAt,
    this.email,
    this.avatarUrl,
  });

  final String id;
  final String displayName;
  final String phoneNumber;
  final UserRole role;
  final DateTime createdAt;
  final String? email;
  final String? avatarUrl;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    displayName: json['displayName'] as String,
    phoneNumber: json['phoneNumber'] as String,
    role: UserRole.values.byName(json['role'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String),
    email: json['email'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'phoneNumber': phoneNumber,
    'role': role.name,
    'createdAt': createdAt.toIso8601String(),
    'email': email,
    'avatarUrl': avatarUrl,
  };

  @override
  List<Object?> get props => [
    id,
    displayName,
    phoneNumber,
    role,
    createdAt,
    email,
    avatarUrl,
  ];
}
