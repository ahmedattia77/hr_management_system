import '../../domain/entities/user_entity.dart';
import 'role_model.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    required super.isActive,
    required super.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final roleJson = json['roles'] as Map<String, dynamic>? ?? {};
    return UserModel(
      id: json['id'].toString(),
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
      role: RoleModel.fromJson(roleJson),
    );
  }
}
