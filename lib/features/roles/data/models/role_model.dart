import 'package:hr_management_system/features/roles/data/models/page_permission_model.dart';
import 'package:hr_management_system/features/roles/domain/entities/page_permission_entity.dart';
import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';

class RoleModel extends RoleEntity {
  const RoleModel({
    required super.id,
    required super.name,
    required super.permissions,
    super.isSystemRole,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    final rawPermissions = json['permissions'];
    final parsedPermissions = <String, PagePermissionEntity>{};

    if (rawPermissions is Map) {
      rawPermissions.forEach((key, value) {
        if (key is String && value is Map<String, dynamic>) {
          parsedPermissions[key] = PagePermissionModel.fromJson(value);
        } else if (key is String && value is Map) {
          parsedPermissions[key] = PagePermissionModel.fromJson(
            Map<String, dynamic>.from(value),
          );
        }
      });
    }

    return RoleModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      permissions: parsedPermissions,
      isSystemRole: json['is_system_role'] == true,
    );
  }

  factory RoleModel.fromEntity(RoleEntity entity) {
    return RoleModel(
      id: entity.id,
      name: entity.name,
      permissions: entity.permissions,
      isSystemRole: entity.isSystemRole,
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    final permissionsMap = <String, dynamic>{};

    permissions.forEach((pageKey, permissionEntity) {
      permissionsMap[pageKey] = PagePermissionModel.fromEntity(
        permissionEntity,
      ).toJson();
    });

    return {
      if (includeId && id.isNotEmpty) 'id': id,
      'name': name.trim(),
      'permissions': permissionsMap,
      'is_system_role': isSystemRole,
    };
  }
}
