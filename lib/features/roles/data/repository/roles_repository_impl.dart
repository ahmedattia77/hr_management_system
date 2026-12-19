import 'package:hr_management_system/features/roles/data/datasources/roles_remote_data_source.dart';
import 'package:hr_management_system/features/roles/data/models/role_model.dart';
import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';
import 'package:hr_management_system/features/roles/domain/repositories/roles_repository.dart';

class RolesRepositoryImpl implements RolesRepository {
  RolesRepositoryImpl(this._remoteDataSource);

  final RolesRemoteDataSource _remoteDataSource;

  @override
  Future<List<RoleEntity>> getRoles() {
    return _remoteDataSource.getRoles();
  }

  @override
  Future<RoleEntity> createRole(RoleEntity role) {
    return _remoteDataSource.createRole(RoleModel.fromEntity(role));
  }

  @override
  Future<RoleEntity> updateRole(RoleEntity role) {
    return _remoteDataSource.updateRole(RoleModel.fromEntity(role));
  }

  @override
  Future<void> deleteRole(String roleId) {
    return _remoteDataSource.deleteRole(roleId);
  }
}
