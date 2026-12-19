import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';

abstract class RolesRepository {
  Future<List<RoleEntity>> getRoles();

  Future<RoleEntity> createRole(RoleEntity role);

  Future<RoleEntity> updateRole(RoleEntity role);

  Future<void> deleteRole(String roleId);
}
