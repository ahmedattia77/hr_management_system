import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';
import 'package:hr_management_system/features/roles/presentation/cubit/roles_cubit.dart';
import 'package:hr_management_system/features/roles/presentation/cubit/roles_state.dart';
import 'package:hr_management_system/features/roles/presentation/models/permission_row_item.dart';
import 'package:hr_management_system/features/roles/presentation/widgets/role_permissions_matrix.dart';
import 'package:hr_management_system/features/roles/presentation/widgets/role_save_bar.dart';

class RoleFormScreen extends StatefulWidget {
  const RoleFormScreen({super.key, this.role});

  final RoleEntity? role;

  @override
  State<RoleFormScreen> createState() => _RoleFormScreenState();
}

class _RoleFormScreenState extends State<RoleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late List<PermissionRowItem> _rows;
  bool _isSaving = false;

  bool get _isEditing => widget.role != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.role?.name ?? '');
    _rows = _initRowsFromRole(widget.role);
  }

  List<PermissionRowItem> _initRowsFromRole(RoleEntity? role) {
    final baseRows = <PermissionRowItem>[
      PermissionRowItem(
        moduleKey: 'employees',
        titleKey: 'navigation.employees',
      ),
      PermissionRowItem(
        moduleKey: 'general_settings',
        titleKey: 'navigation.general_settings',
      ),
      PermissionRowItem(
        moduleKey: 'attendance',
        titleKey: 'navigation.attendance',
      ),
      PermissionRowItem(moduleKey: 'payroll', titleKey: 'navigation.payroll'),
    ];

    if (role == null) return baseRows;

    if (role.isAllSelected) {
      for (final row in baseRows) {
        row.setAll(true);
      }
      return baseRows;
    }

    for (final row in baseRows) {
      final perm = role.permissionFor(row.moduleKey);
      row.canView = perm.canView;
      row.canAdd = perm.canAdd;
      row.canEdit = perm.canEdit;
      row.canDelete = perm.canDelete;
    }

    return baseRows;
  }

  bool get _areAllPermissionsSelected {
    if (_rows.isEmpty) return false;
    return _rows.every((row) => row.isFullAccess);
  }

  void _toggleAllPermissions() {
    final targetValue = !_areAllPermissionsSelected;
    setState(() {
      for (final row in _rows) {
        row.setAll(targetValue);
      }
    });
  }

  Future<void> _onSavePressed() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final roleName = _nameController.text.trim();
    final cubit = context.read<RolesCubit>();

    setState(() => _isSaving = true);

    if (_isEditing) {
      cubit.startEditingRole(widget.role!);
    } else {
      cubit.startNewRole();
    }

    cubit.updateRoleName(roleName);

    for (final row in _rows) {
      cubit.togglePermission(
        pageKey: row.moduleKey,
        action: 'can_view',
        value: row.canView,
      );
      cubit.togglePermission(
        pageKey: row.moduleKey,
        action: 'can_add',
        value: row.canAdd,
      );
      cubit.togglePermission(
        pageKey: row.moduleKey,
        action: 'can_edit',
        value: row.canEdit,
      );
      cubit.togglePermission(
        pageKey: row.moduleKey,
        action: 'can_delete',
        value: row.canDelete,
      );
    }

    final hasAnyPermission =
        _areAllPermissionsSelected ||
        _rows.any(
          (row) => row.canView || row.canAdd || row.canEdit || row.canDelete,
        );

    if (!hasAnyPermission) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('roles.permissions_required'.tr()),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      return;
    }

    await cubit.saveDraftRole();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'roles.edit_role'.tr() : 'roles.add_role'.tr(),
        ),
        centerTitle: true,
      ),
      body: BlocListener<RolesCubit, RolesState>(
        listener: (context, state) {
          if (state is RolesError) {
            setState(() => _isSaving = false);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.message.tr()),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
          } else if (state is RolesSuccess) {
            setState(() => _isSaving = false);
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            }
          } else if (state is RolesLoaded && !state.isSubmitting) {
            if (_isSaving) {
              setState(() => _isSaving = false);
            }
          }
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Form(
                  key: _formKey,
                  child: Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      side: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'roles.group_name'.tr(),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _nameController,
                            enabled: !_isSaving,
                            decoration: InputDecoration(
                              hintText: 'roles.group_name'.tr(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 12.h,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'roles.role_name_required'.tr();
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),
                          RolePermissionsMatrix(
                            rows: _rows,
                            isEnabled: !_isSaving,
                            areAllSelected: _areAllPermissionsSelected,
                            onToggleAll: _toggleAllPermissions,
                            onRowChanged: () => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            RoleSaveBar(isSaving: _isSaving, onPressed: _onSavePressed),
          ],
        ),
      ),
    );
  }
}
