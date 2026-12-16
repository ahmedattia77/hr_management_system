import 'app_module.dart';
import 'module_permission_entity.dart';

class RoleEntity {
  final String id;
  final String name;
  final bool hasAllPermissions;
  final Map<AppModule, ModulePermissionEntity> permissions;

  const RoleEntity({
    required this.id,
    required this.name,
    required this.hasAllPermissions,
    required this.permissions,
  });

  ModulePermissionEntity permissionFor(AppModule module) {
    if (hasAllPermissions) {
      return ModulePermissionEntity.all(module);
    }
    return permissions[module] ?? ModulePermissionEntity.none(module);
  }

  bool canAccess(AppModule module, PermissionAction action) {
    if (hasAllPermissions) return true;
    return permissionFor(module).allows(action);
  }
}
