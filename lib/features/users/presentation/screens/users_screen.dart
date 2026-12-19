import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/users/data/datasources/users_remote_datasource.dart';
import 'package:hr_management_system/features/users/presentation/screens/add_admin_user_screen.dart';
import '../../../../core/routing/app_routes.dart';
import '../../data/models/role_option_model.dart';
import '../../data/models/system_user_model.dart';
import '../cubit/create_admin_user_cubit.dart';
import '../cubit/create_admin_user_state.dart';
import '../widgets/edit_user_dialog.dart';
import '../widgets/system_user_tile.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  (List<SystemUserModel>, List<RoleOptionModel>) _extractData(
    CreateAdminUserState state,
  ) {
    return switch (state) {
      CreateAdminUserInitial() => (const [], const []),
      CreateAdminUserLoadingRoles() => (const [], const []),
      CreateAdminUserRolesLoaded(:final users, :final roles) => (users, roles),
      CreateAdminUserSubmitting(:final users, :final roles) => (users, roles),
      CreateAdminUserSuccess(:final users, :final roles) => (users, roles),
      CreateAdminUserActionSuccess(:final users, :final roles) => (
        users,
        roles,
      ),
      CreateAdminUserError(:final users, :final roles) => (users, roles),
    };
  }

  Future<void> _onEdit(
    BuildContext context,
    SystemUserModel user,
    List<RoleOptionModel> roles,
  ) async {
    final result = await showDialog<EditUserResult>(
      context: context,
      builder: (_) => EditUserDialog(user: user, roles: roles),
    );
    if (result == null || !context.mounted) return;

    context.read<CreateAdminUserCubit>().updateUser(
      userId: user.id,
      fullName: result.fullName,
      username: result.username,
      roleId: result.roleId,
      isActive: result.isActive,
    );
  }

  Future<void> _onDelete(BuildContext context, SystemUserModel user) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('users.delete'.tr()),
        content: Text('users.confirm_delete'.tr(args: [user.fullName])),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('common.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('users.delete'.tr()),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    context.read<CreateAdminUserCubit>().deleteUser(user.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('navigation.users'.tr())),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          debugPrint('FAB tapped -> ${AppRoutes.addAdminUser}');
          Navigator.of(context).push(
            MaterialPageRoute<SystemUserModel>(
              builder: (_) => BlocProvider(
                create: (_) => CreateAdminUserCubit(
                  remoteDataSource: UsersRemoteDataSourceImpl(),
                )..loadRoles(),
                child: const AddAdminUserScreen(),
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<CreateAdminUserCubit, CreateAdminUserState>(
        listener: (context, state) {
          if (state is CreateAdminUserError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is CreateAdminUserActionSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is CreateAdminUserLoadingRoles) {
            return const Center(child: CircularProgressIndicator());
          }

          final (users, roles) = _extractData(state);
          final roleMap = {for (final r in roles) r.id: r.name};

          if (users.isEmpty) {
            return Center(child: Text('users.empty'.tr()));
          }

          return ListView.builder(
            padding: EdgeInsets.all(16.r),
            itemCount: users.length,
            itemBuilder: (_, i) {
              final user = users[i];
              return SystemUserTile(
                user: user,
                roleName: roleMap[user.roleId] ?? user.roleId,
                onEdit: () => _onEdit(context, user, roles),
                onDelete: () => _onDelete(context, user),
              );
            },
          );
        },
      ),
    );
  }
}
