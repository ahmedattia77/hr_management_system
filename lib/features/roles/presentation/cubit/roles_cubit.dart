import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/roles/domain/entities/page_permission_entity.dart';
import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';
import 'package:hr_management_system/features/roles/domain/repositories/roles_repository.dart';
import 'package:hr_management_system/features/roles/presentation/cubit/roles_state.dart';
import 'package:easy_localization/easy_localization.dart';

class RolesCubit extends Cubit<RolesState> {
  RolesCubit(this._repository) : super(const RolesInitial());

  final RolesRepository _repository;

  static const List<String> defaultPageKeys = [
    'employees',
    'general_settings',
    'attendance',
    'payroll',
    'holidays',
    'roles',
    'users',
  ];

  Future<void> loadRoles() async {
    emit(const RolesLoading());
    try {
      final roles = await _repository.getRoles();
      emit(RolesLoaded(roles: roles));
    } catch (e) {
      emit(RolesError(e.toString()));
    }
  }

  void startNewRole({List<String> pageKeys = defaultPageKeys}) {
    final currentState = state;
    final existingRoles = currentState is RolesLoaded
        ? currentState.roles
        : <RoleEntity>[];

    final initialPermissions = <String, PagePermissionEntity>{
      for (final key in pageKeys) key: const PagePermissionEntity(),
    };

    emit(
      RolesLoaded(
        roles: existingRoles,
        draftRole: RoleEntity(
          id: '',
          name: '',
          permissions: initialPermissions,
        ),
      ),
    );
  }

  void startEditingRole(
    RoleEntity role, {
    List<String> pageKeys = defaultPageKeys,
  }) {
    final currentState = state;
    final existingRoles = currentState is RolesLoaded
        ? currentState.roles
        : <RoleEntity>[];

    final mergedPermissions = <String, PagePermissionEntity>{
      for (final key in pageKeys) key: role.permissionFor(key),
    };

    emit(
      RolesLoaded(
        roles: existingRoles,
        draftRole: role.copyWith(permissions: mergedPermissions),
      ),
    );
  }

  void cancelDraft() {
    final currentState = state;
    if (currentState is RolesLoaded) {
      emit(currentState.copyWith(clearDraft: true));
    }
  }

  void updateRoleName(String name) {
    final currentState = state;
    if (currentState is! RolesLoaded || currentState.draftRole == null) return;

    emit(
      currentState.copyWith(
        draftRole: currentState.draftRole!.copyWith(name: name),
      ),
    );
  }

  void togglePermission({
    required String pageKey,
    required String action,
    required bool value,
  }) {
    final currentState = state;
    if (currentState is! RolesLoaded || currentState.draftRole == null) return;

    final draft = currentState.draftRole!;
    final currentPage = draft.permissionFor(pageKey);
    PagePermissionEntity updatedPage;

    switch (action) {
      case 'can_view':
        updatedPage = currentPage.copyWith(canView: value);
        break;
      case 'can_add':
        updatedPage = currentPage.copyWith(canAdd: value);
        break;
      case 'can_edit':
        updatedPage = currentPage.copyWith(canEdit: value);
        break;
      case 'can_delete':
        updatedPage = currentPage.copyWith(canDelete: value);
        break;
      default:
        return;
    }

    final updatedPermissions = Map<String, PagePermissionEntity>.from(
      draft.permissions,
    )..[pageKey] = updatedPage;

    emit(
      currentState.copyWith(
        draftRole: draft.copyWith(permissions: updatedPermissions),
      ),
    );
  }

  void togglePageAll(String pageKey, bool value) {
    final currentState = state;
    if (currentState is! RolesLoaded || currentState.draftRole == null) return;

    final draft = currentState.draftRole!;
    final updatedPermissions = Map<String, PagePermissionEntity>.from(
      draft.permissions,
    )..[pageKey] = draft.permissionFor(pageKey).toggleAll(value);

    emit(
      currentState.copyWith(
        draftRole: draft.copyWith(permissions: updatedPermissions),
      ),
    );
  }

  void toggleAllPermissions(bool value) {
    final currentState = state;
    if (currentState is! RolesLoaded || currentState.draftRole == null) return;

    final draft = currentState.draftRole!;
    final updatedPermissions = <String, PagePermissionEntity>{
      for (final entry in draft.permissions.entries)
        entry.key: entry.value.toggleAll(value),
    };

    emit(
      currentState.copyWith(
        draftRole: draft.copyWith(permissions: updatedPermissions),
      ),
    );
  }

  Future<void> saveDraftRole() async {
    final currentState = state;
    if (currentState is! RolesLoaded || currentState.draftRole == null) return;

    final draft = currentState.draftRole!;
    final trimmedName = draft.name.trim();

    if (trimmedName.isEmpty) {
      emit(RolesError('roles.role_name_required'.tr()));
      emit(currentState);
      return;
    }

    emit(currentState.copyWith(isSubmitting: true));

    try {
      final roleToSave = draft.copyWith(name: trimmedName);
      if (roleToSave.id.isEmpty) {
        await _repository.createRole(roleToSave);
      } else {
        await _repository.updateRole(roleToSave);
      }

      final updatedRoles = await _repository.getRoles();
      emit(RolesSuccess(updatedRoles));
      emit(RolesLoaded(roles: updatedRoles));
    } catch (e) {
      emit(RolesError(e.toString()));
      emit(currentState.copyWith(isSubmitting: false));
    }
  }

  Future<void> deleteRole(String roleId) async {
    final currentState = state;
    if (currentState is RolesLoaded) {
      emit(currentState.copyWith(isSubmitting: true));
    } else {
      emit(const RolesLoading());
    }

    try {
      await _repository.deleteRole(roleId);
      final updatedRoles = await _repository.getRoles();
      emit(RolesSuccess(updatedRoles));
      emit(RolesLoaded(roles: updatedRoles));
    } catch (e) {
      emit(RolesError(e.toString()));
      if (currentState is RolesLoaded) {
        emit(currentState.copyWith(isSubmitting: false));
      }
    }
  }
}
