import '../../domain/entities/app_module.dart';
import '../../domain/entities/module_permission_entity.dart';
import '../../domain/entities/role_entity.dart';
import 'module_permission_model.dart';

class RoleModel extends RoleEntity {
  const RoleModel({
    required super.id,
    required super.name,
    required super.hasAllPermissions,
    required super.permissions,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    final map = <AppModule, ModulePermissionEntity>{};
    final rawPermissions = json['permissions'];

    if (rawPermissions is Map<String, dynamic>) {
      for (final entry in rawPermissions.entries) {
        final module = AppModule.fromKey(entry.key);
        if (module != null && entry.value is Map<String, dynamic>) {
          map[module] = ModulePermissionModel.fromJson(
            entry.value as Map<String, dynamic>,
            fallbackModule: module,
          );
        }
      }
    } else if (rawPermissions is List<dynamic>) {
      for (final item in rawPermissions) {
        if (item is Map<String, dynamic>) {
          final model = ModulePermissionModel.fromJson(item);
          map[model.module] = model;
        }
      }
    }

    return RoleModel(
      id: json['id'].toString(),
      name: json['name'] as String? ?? '',
      hasAllPermissions:
          (json['is_full_access'] ?? json['has_all_permissions']) as bool? ??
          false,
      permissions: map,
    );
  }
}
