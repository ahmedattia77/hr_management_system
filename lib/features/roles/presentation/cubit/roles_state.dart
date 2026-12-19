import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';

sealed class RolesState {
  const RolesState();
}

class RolesInitial extends RolesState {
  const RolesInitial();
}

class RolesLoading extends RolesState {
  const RolesLoading();
}

class RolesLoaded extends RolesState {
  const RolesLoaded({
    required this.roles,
    this.draftRole,
    this.isSubmitting = false,
  });

  final List<RoleEntity> roles;
  final RoleEntity? draftRole;
  final bool isSubmitting;

  RolesLoaded copyWith({
    List<RoleEntity>? roles,
    RoleEntity? draftRole,
    bool clearDraft = false,
    bool? isSubmitting,
  }) {
    return RolesLoaded(
      roles: roles ?? this.roles,
      draftRole: clearDraft ? null : (draftRole ?? this.draftRole),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class RolesSuccess extends RolesState {
  const RolesSuccess(this.roles);

  final List<RoleEntity> roles;
}

class RolesError extends RolesState {
  const RolesError(this.message);

  final String message;
}
