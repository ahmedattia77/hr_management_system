import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/module_permission_entity.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
import 'package:hr_management_system/features/employees/data/model/employee_model.dart';
import '../cubit/employee_form_state.dart';
import '../cubit/employees_cubit.dart';
import '../cubit/employees_state.dart';
import '../widgets/confirm_employee_save_dialog.dart';
import 'employee_form_page.dart';

class EmployeesListPage extends StatefulWidget {
  final UserEntity? user;
  final bool canCreate;
  final bool canEdit;
  final bool canDelete;
  final DateTime companyStartDate;

  EmployeesListPage({
    super.key,
    this.user,
    bool? canCreate,
    bool? canEdit,
    bool? canDelete,
    DateTime? companyStartDate,
  }) : canCreate = canCreate ?? _resolveCanCreate(user),
       canEdit = canEdit ?? _resolveCanEdit(user),
       canDelete = canDelete ?? _resolveCanDelete(user),
       companyStartDate = companyStartDate ?? DateTime(2008, 1, 1);

  static bool _resolveCanCreate(UserEntity? user) {
    if (user == null) return false;
    return user.hasAccessTo(
      AppModule.employees,
      action: PermissionAction.create,
    );
  }

  static bool _resolveCanEdit(UserEntity? user) {
    if (user == null) return false;
    return user.hasAccessTo(
      AppModule.employees,
      action: PermissionAction.update,
    );
  }

  static bool _resolveCanDelete(UserEntity? user) {
    if (user == null) return false;
    return user.hasAccessTo(
      AppModule.employees,
      action: PermissionAction.delete,
    );
  }

  @override
  State<EmployeesListPage> createState() => _EmployeesListPageState();
}

class _EmployeesListPageState extends State<EmployeesListPage> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(BuildContext context, String value) {
    _searchDebounce?.cancel();
    setState(() {});
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!context.mounted) return;
      context.read<EmployeesCubit>().loadEmployees(search: value.trim());
    });
  }

  Future<void> _openForm(
    BuildContext context, {
    EmployeeModel? employee,
    EmployeeFormMode? mode,
  }) async {
    final cubit = context.read<EmployeesCubit>();
    final effectiveMode = (mode == EmployeeFormMode.edit && !widget.canEdit)
        ? EmployeeFormMode.view
        : mode;

    final result = await Navigator.of(context).push<EmployeeModel>(
      MaterialPageRoute(
        builder: (_) => EmployeeFormPage(
          employee: employee,
          initialMode: effectiveMode,
          companyStartDate: widget.companyStartDate,
          canEdit: widget.canEdit,
        ),
      ),
    );

    if (result != null && mounted) {
      await cubit.loadEmployees(search: _searchController.text.trim());
    }
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    EmployeeModel employee,
  ) async {
    if (!widget.canDelete) return;
    final id = employee.id;
    if (id == null) return;

    final confirmed = await ConfirmEmployeeActionDialog.showDeleteConfirmation(
      context,
    );
    if (!confirmed || !context.mounted) return;

    await context.read<EmployeesCubit>().deleteEmployee(id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EmployeesCubit, EmployeesState>(
      listener: (context, state) {
        if (state.errorKey != null && state.status == EmployeesStatus.loaded) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorKey!.tr())));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: Text('employees.title'.tr())),
          floatingActionButton: widget.canCreate
              ? FloatingActionButton(
                  onPressed: () =>
                      _openForm(context, mode: EmployeeFormMode.add),
                  child: const Icon(Icons.add),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'employees.search_hint'.tr(),
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchDebounce?.cancel();
                              _searchController.clear();
                              setState(() {});
                              context.read<EmployeesCubit>().loadEmployees(
                                search: '',
                              );
                            },
                          ),
                  ),
                  onChanged: (value) => _onSearchChanged(context, value),
                ),
              ),
              Expanded(child: _buildBody(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, EmployeesState state) {
    if (state.status == EmployeesStatus.loading && state.employees.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == EmployeesStatus.error && state.employees.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text((state.errorKey ?? 'errors.unexpected_error').tr()),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => context.read<EmployeesCubit>().loadEmployees(
                search: _searchController.text.trim(),
              ),
              child: Text('common.retry'.tr()),
            ),
          ],
        ),
      );
    }

    if (state.employees.isEmpty) {
      return Center(child: Text('employees.empty'.tr()));
    }

    return _EmployeesListView(
      employees: state.employees,
      canEdit: widget.canEdit,
      canDelete: widget.canDelete,
      isDeleting: state.isDeleting,
      onRefresh: () => context.read<EmployeesCubit>().loadEmployees(
        search: _searchController.text.trim(),
      ),
      onView: (emp) =>
          _openForm(context, employee: emp, mode: EmployeeFormMode.view),
      onEdit: (emp) =>
          _openForm(context, employee: emp, mode: EmployeeFormMode.edit),
      onDelete: (emp) => _confirmAndDelete(context, emp),
    );
  }
}

class _EmployeesListView extends StatelessWidget {
  const _EmployeesListView({
    required this.employees,
    required this.canEdit,
    required this.canDelete,
    required this.isDeleting,
    required this.onRefresh,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final List<EmployeeModel> employees;
  final bool canEdit;
  final bool canDelete;
  final bool isDeleting;
  final Future<void> Function() onRefresh;
  final ValueChanged<EmployeeModel> onView;
  final ValueChanged<EmployeeModel> onEdit;
  final ValueChanged<EmployeeModel> onDelete;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
        itemCount: employees.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final emp = employees[index];
          return _EmployeeCard(
            employee: emp,
            canEdit: canEdit,
            canDelete: canDelete,
            isDeleting: isDeleting,
            onTap: () => onView(emp),
            onEdit: () => onEdit(emp),
            onDelete: () => onDelete(emp),
          );
        },
      ),
    );
  }
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({
    required this.employee,
    required this.canEdit,
    required this.canDelete,
    required this.isDeleting,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final EmployeeModel employee;
  final bool canEdit;
  final bool canDelete;
  final bool isDeleting;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String get _initials {
    final parts = employee.fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final hasRowActions = canEdit || canDelete;

    final cardColor = isDark
        ? colorScheme.surfaceContainerHigh
        : colorScheme.surfaceContainerLowest;
    final borderColor = colorScheme.outlineVariant.withValues(
      alpha: isDark ? 0.45 : 0.75,
    );

    return Material(
      color: cardColor,
      elevation: isDark ? 0 : 1,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.onPrimaryContainer,
                child: Text(
                  _initials,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${employee.phone} • ${employee.salary.toStringAsFixed(0)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasRowActions) ...[
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (canEdit)
                      IconButton(
                        tooltip: 'common.edit'.tr(),
                        icon: Icon(
                          Icons.edit_outlined,
                          color: colorScheme.primary,
                        ),
                        onPressed: onEdit,
                      ),
                    if (canDelete)
                      IconButton(
                        tooltip: 'common.delete'.tr(),
                        icon: Icon(
                          Icons.delete_outline,
                          color: colorScheme.error,
                        ),
                        onPressed: isDeleting ? null : onDelete,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
