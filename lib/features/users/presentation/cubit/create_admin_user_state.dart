import '../../data/models/role_option_model.dart';
import '../../data/models/system_user_model.dart';

sealed class CreateAdminUserState {
  const CreateAdminUserState();
}

final class CreateAdminUserInitial extends CreateAdminUserState {
  const CreateAdminUserInitial();
}

final class CreateAdminUserLoadingRoles extends CreateAdminUserState {
  const CreateAdminUserLoadingRoles();
}

final class CreateAdminUserRolesLoaded extends CreateAdminUserState {
  const CreateAdminUserRolesLoaded({
    required this.roles,
    this.users = const [],
  });

  final List<RoleOptionModel> roles;
  final List<SystemUserModel> users;
}

final class CreateAdminUserSubmitting extends CreateAdminUserState {
  const CreateAdminUserSubmitting({required this.roles, this.users = const []});

  final List<RoleOptionModel> roles;
  final List<SystemUserModel> users;
}

final class CreateAdminUserSuccess extends CreateAdminUserState {
  const CreateAdminUserSuccess({
    required this.roles,
    required this.user,
    this.users = const [],
  });

  final List<RoleOptionModel> roles;
  final SystemUserModel user;
  final List<SystemUserModel> users;
}

final class CreateAdminUserActionSuccess extends CreateAdminUserState {
  const CreateAdminUserActionSuccess({
    required this.roles,
    required this.users,
    required this.message,
  });

  final List<RoleOptionModel> roles;
  final List<SystemUserModel> users;
  final String message;
}

final class CreateAdminUserError extends CreateAdminUserState {
  const CreateAdminUserError({
    required this.message,
    this.roles = const [],
    this.users = const [],
  });

  final String message;
  final List<RoleOptionModel> roles;
  final List<SystemUserModel> users;
}
