import 'app_module.dart';
import 'module_permission_entity.dart';
import 'role_entity.dart';

class UserEntity {
  final String id;
  final String email;
  final String fullName;
  final bool isActive;
  final RoleEntity role;

  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    required this.isActive,
    required this.role,
  });

  bool hasAccessTo(
    AppModule module, {
    PermissionAction action = PermissionAction.view,
  }) {
    if (!isActive) return false;
    return role.canAccess(module, action);
  }
}
