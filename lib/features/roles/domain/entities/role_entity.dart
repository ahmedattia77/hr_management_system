import 'package:hr_management_system/features/roles/domain/entities/page_permission_entity.dart';

class RoleEntity {
  const RoleEntity({
    required this.id,
    required this.name,
    required this.permissions,
    this.isSystemRole = false,
  });

  final String id;
  final String name;
  final Map<String, PagePermissionEntity> permissions;
  final bool isSystemRole;

  PagePermissionEntity permissionFor(String pageKey) {
    return permissions[pageKey] ?? const PagePermissionEntity();
  }

  bool get isAllSelected {
    if (permissions.isEmpty) return false;
    return permissions.values.every((page) => page.isAllSelected);
  }

  RoleEntity copyWith({
    String? id,
    String? name,
    Map<String, PagePermissionEntity>? permissions,
    bool? isSystemRole,
  }) {
    return RoleEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      permissions: permissions ?? this.permissions,
      isSystemRole: isSystemRole ?? this.isSystemRole,
    );
  }
}
