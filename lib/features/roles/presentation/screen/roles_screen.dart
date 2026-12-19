import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';
import 'package:hr_management_system/features/roles/presentation/cubit/roles_cubit.dart';
import 'package:hr_management_system/features/roles/presentation/cubit/roles_state.dart';
import 'package:hr_management_system/features/roles/presentation/screen/role_form_screen.dart';
import 'package:hr_management_system/features/roles/presentation/widgets/role_card.dart';
import 'package:hr_management_system/features/roles/presentation/widgets/role_delete_dialog.dart';
import 'package:hr_management_system/features/roles/presentation/widgets/role_empty_state.dart';

class RolesScreen extends StatelessWidget {
  const RolesScreen({super.key, this.onAddRoleTap, this.onEditRoleTap});

  final VoidCallback? onAddRoleTap;
  final ValueChanged<RoleEntity>? onEditRoleTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('roles.title'.tr()), centerTitle: true),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openRoleForm(context),
        icon: const Icon(Icons.add),
        label: Text('roles.add_role'.tr()),
      ),
      body: BlocConsumer<RolesCubit, RolesState>(
        listener: (context, state) {
          if (state is RolesError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message.tr()),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
          } else if (state is RolesSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text('common.saved_successfully'.tr())),
              );
          }
        },
        builder: (context, state) {
          if (state is RolesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is RolesLoaded) {
            if (state.roles.isEmpty) {
              return const RoleEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () => context.read<RolesCubit>().loadRoles(),
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 88.h),
                itemCount: state.roles.length,
                separatorBuilder: (_, __) => SizedBox(height: 10.h),
                itemBuilder: (context, index) {
                  final role = state.roles[index];
                  return RoleCard(
                    role: role,
                    onTap: () => _openRoleForm(context, role: role),
                    onEdit: () => _openRoleForm(context, role: role),
                    onDelete: () => _handleDelete(context, role),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _openRoleForm(BuildContext context, {RoleEntity? role}) {
    final cubit = context.read<RolesCubit>();

    // تهيئة الـ draftRole في الكوبيت قبل فتح الفورم
    if (role == null) {
      cubit.startNewRole();
      if (onAddRoleTap != null) {
        onAddRoleTap!();
        return;
      }
    } else {
      cubit.startEditingRole(role);
      if (onEditRoleTap != null) {
        onEditRoleTap!(role);
        return;
      }
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: RoleFormScreen(role: role),
        ),
      ),
    );
  }

  Future<void> _handleDelete(BuildContext context, RoleEntity role) async {
    final cubit = context.read<RolesCubit>();
    final confirmed = await showRoleDeleteDialog(context);

    if (confirmed) {
      await cubit.deleteRole(role.id);
    }
  }
}
