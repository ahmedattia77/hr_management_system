import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/users_remote_datasource.dart';
import '../../data/models/role_option_model.dart';
import '../../data/models/system_user_model.dart';
import 'create_admin_user_state.dart';

class CreateAdminUserCubit extends Cubit<CreateAdminUserState> {
  CreateAdminUserCubit({required UsersRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource,
      super(const CreateAdminUserInitial());

  final UsersRemoteDataSource _remoteDataSource;
  List<RoleOptionModel> _roles = const [];
  List<SystemUserModel> _users = const [];

  Future<void> loadRoles() async {
    emit(const CreateAdminUserLoadingRoles());
    try {
      final roles = await _remoteDataSource.getRoles();
      _roles = roles;
      emit(CreateAdminUserRolesLoaded(roles: _roles, users: _users));
    } catch (_) {
      emit(
        CreateAdminUserError(
          message: 'users.errors.roles_load_failed'.tr(),
          roles: _roles,
          users: _users,
        ),
      );
    }
  }

  Future<void> loadInitialData() async {
    emit(const CreateAdminUserLoadingRoles());
    try {
      final results = await Future.wait([
        _remoteDataSource.getRoles(),
        _remoteDataSource.getUsers(),
      ]);
      _roles = results[0] as List<RoleOptionModel>;
      _users = results[1] as List<SystemUserModel>;
      emit(CreateAdminUserRolesLoaded(roles: _roles, users: _users));
    } catch (_) {
      emit(
        CreateAdminUserError(
          message: 'users.errors.load_failed'.tr(),
          roles: _roles,
          users: _users,
        ),
      );
    }
  }

  Future<void> submit({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required String roleId,
  }) async {
    emit(CreateAdminUserSubmitting(roles: _roles, users: _users));
    try {
      final createdUser = await _remoteDataSource.createAdminUser(
        fullName: fullName,
        username: username,
        email: email,
        password: password,
        roleId: roleId,
      );
      _users = [createdUser, ..._users];
      emit(
        CreateAdminUserSuccess(roles: _roles, users: _users, user: createdUser),
      );
    } catch (e) {
      final raw = e.toString().replaceFirst('Exception: ', '').trim();
      emit(
        CreateAdminUserError(
          message: raw.isNotEmpty ? raw : 'users.errors.create_failed'.tr(),
          roles: _roles,
          users: _users,
        ),
      );
    }
  }

  Future<void> updateUser({
    required String userId,
    required String fullName,
    required String username,
    required String roleId,
    required bool isActive,
  }) async {
    emit(CreateAdminUserSubmitting(roles: _roles, users: _users));
    try {
      final updated = await _remoteDataSource.updateUser(
        userId: userId,
        fullName: fullName,
        username: username,
        roleId: roleId,
        isActive: isActive,
      );
      _users = _users.map((u) => u.id == userId ? updated : u).toList();
      emit(
        CreateAdminUserActionSuccess(
          roles: _roles,
          users: _users,
          message: 'users.messages.updated_success'.tr(),
        ),
      );
    } catch (e) {
      final raw = e.toString().replaceFirst('Exception: ', '').trim();
      emit(
        CreateAdminUserError(
          message: raw.isNotEmpty ? raw : 'users.errors.update_failed'.tr(),
          roles: _roles,
          users: _users,
        ),
      );
    }
  }

  Future<void> deleteUser(String userId) async {
    emit(CreateAdminUserSubmitting(roles: _roles, users: _users));
    try {
      await _remoteDataSource.deleteUser(userId);
      _users = _users.where((u) => u.id != userId).toList();
      emit(
        CreateAdminUserActionSuccess(
          roles: _roles,
          users: _users,
          message: 'users.messages.deleted_success'.tr(),
        ),
      );
    } catch (e) {
      final raw = e.toString().replaceFirst('Exception: ', '').trim();
      emit(
        CreateAdminUserError(
          message: raw.isNotEmpty ? raw : 'users.errors.delete_failed'.tr(),
          roles: _roles,
          users: _users,
        ),
      );
    }
  }
}
