import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';
import 'package:hr_management_system/features/attendance/presentation/screens/attendance_form_screen.dart';
import 'package:hr_management_system/features/attendance/presentation/widgets/attendance_excel_service.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/module_permission_entity.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
import 'package:hr_management_system/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:hr_management_system/features/employees/presentation/cubit/employees_state.dart';
import '../cubit/attendance_cubit.dart';
import '../cubit/attendance_state.dart';
import '../widgets/attendance_actions_bar.dart';
import '../widgets/attendance_filter_bar.dart';
import '../widgets/attendance_import_summary_dialog.dart';
import '../widgets/attendance_pagination_bar.dart';
import '../widgets/attendance_table_section.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
    required this.user,
    this.employees = const [],
    this.excelService = const AttendanceExcelService(),
  });

  final UserEntity user;
  final List<AttendanceEmployeeOption> employees;
  final AttendanceExcelService excelService;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isExcelBusy = false;

  bool get _canView => widget.user.hasAccessTo(
    AppModule.attendance,
    action: PermissionAction.view,
  );
  bool get _canCreate => widget.user.hasAccessTo(
    AppModule.attendance,
    action: PermissionAction.create,
  );
  bool get _canEdit => widget.user.hasAccessTo(
    AppModule.attendance,
    action: PermissionAction.update,
  );
  bool get _canDelete => widget.user.hasAccessTo(
    AppModule.attendance,
    action: PermissionAction.delete,
  );
  bool get _canExport => _canView;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _reloadAttendance() {
    context.read<AttendanceCubit>().applyFilters(
      searchQuery: _searchQuery,
      fromDate: _fromDate,
      clearFromDate: _fromDate == null,
      toDate: _toDate,
      clearToDate: _toDate == null,
    );
  }

  void _onSearchChanged(String value) {
    _searchQuery = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<AttendanceCubit>().applyFilters(
        searchQuery: _searchQuery,
        fromDate: _fromDate,
        clearFromDate: _fromDate == null,
        toDate: _toDate,
        clearToDate: _toDate == null,
      );
    });
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = isFrom
        ? (_fromDate ?? DateTime.now())
        : (_toDate ?? _fromDate ?? DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isFrom) {
        _fromDate = picked;
        if (_toDate != null && _toDate!.isBefore(_fromDate!)) {
          _toDate = _fromDate;
        }
      } else {
        _toDate = picked;
        if (_fromDate != null && _fromDate!.isAfter(_toDate!)) {
          _fromDate = _toDate;
        }
      }
    });

    _reloadAttendance();
  }

  void _clearFilters() {
    _searchDebounce?.cancel();
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _fromDate = null;
      _toDate = null;
    });
    context.read<AttendanceCubit>().applyFilters(
      searchQuery: '',
      clearFromDate: true,
      clearToDate: true,
    );
  }

  Map<String, String> _buildEmployeeNamesMap(EmployeesState employeesState) {
    final map = <String, String>{};

    for (final option in widget.employees) {
      if (option.id.isNotEmpty && option.name.trim().isNotEmpty) {
        map[option.id] = option.name.trim();
      }
    }

    for (final option in employeesState.attendanceEmployeeOptions) {
      if (option.id.isNotEmpty && option.name.trim().isNotEmpty) {
        map[option.id] = option.name.trim();
      }
    }

    for (final emp in employeesState.employees) {
      final id = emp.id;
      if (id != null && id.isNotEmpty && emp.fullName.trim().isNotEmpty) {
        map[id] = emp.fullName.trim();
      }
    }

    return map;
  }

  Map<String, String> _buildDepartmentNamesMap(EmployeesState employeesState) {
    final map = <String, String>{};

    for (final option in widget.employees) {
      final dept = option.departmentName?.trim();
      if (option.id.isNotEmpty && dept != null && dept.isNotEmpty) {
        map[option.id] = dept;
      }
    }

    for (final option in employeesState.attendanceEmployeeOptions) {
      final dept = option.departmentName?.trim();
      if (option.id.isNotEmpty && dept != null && dept.isNotEmpty) {
        map[option.id] = dept;
      }
    }

    for (final emp in employeesState.employees) {
      final id = emp.id;
      final dept = emp.departmentName?.trim();
      if (id != null && id.isNotEmpty && dept != null && dept.isNotEmpty) {
        map[id] = dept;
      }
    }

    return map;
  }

  Future<List<AttendanceEmployeeOption>> _resolveEmployeeOptions() async {
    final employeesCubit = context.read<EmployeesCubit>();
    final employeesState = employeesCubit.state;

    if (employeesState.employees.isNotEmpty) {
      return employeesState.employees
          .where((emp) => emp.id != null && emp.id!.isNotEmpty)
          .map(
            (emp) => (
              id: emp.id!,
              name: emp.fullName,
              departmentName: emp.departmentName,
            ),
          )
          .toList();
    }

    final rpcOptions = await employeesCubit.loadAttendanceEmployeeOptions();
    if (!mounted) return widget.employees;

    if (rpcOptions.isNotEmpty) {
      return rpcOptions
          .map(
            (item) => (
              id: item.id,
              name: item.name,
              departmentName: item.departmentName,
            ),
          )
          .toList();
    }

    return widget.employees;
  }

  Future<void> _onAddTap() async {
    if (!_canCreate) return;

    final employeeOptions = await _resolveEmployeeOptions();
    if (!mounted) return;

    final record = await Navigator.of(context).push<AttendanceModel>(
      MaterialPageRoute(
        builder: (_) => AttendanceFormScreen(
          employees: employeeOptions,
          canSave: _canCreate,
        ),
      ),
    );

    if (record == null || !mounted) return;
    await context.read<AttendanceCubit>().addAttendance(record);
  }

  Future<void> _onEditTap(AttendanceModel record) async {
    if (!_canEdit) return;

    final employeeOptions = await _resolveEmployeeOptions();
    if (!mounted) return;

    final updated = await Navigator.of(context).push<AttendanceModel>(
      MaterialPageRoute(
        builder: (_) => AttendanceFormScreen(
          employees: employeeOptions,
          initialRecord: record,
          canSave: _canEdit,
        ),
      ),
    );

    if (updated == null || !mounted) return;
    await context.read<AttendanceCubit>().updateAttendance(updated);
  }

  Future<void> _onDeleteTap(AttendanceModel record) async {
    if (!_canDelete || record.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('attendance.delete_title'.tr()),
        content: Text('attendance.delete_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('common.cancel'.tr()),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('common.delete'.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AttendanceCubit>().deleteAttendance(record.id!);
    }
  }

  Future<void> _onImportExcel() async {
    if (!_canCreate || _isExcelBusy) return;

    setState(() => _isExcelBusy = true);
    try {
      final importResult = await widget.excelService.importFromExcel();
      if (importResult.cancelled || !mounted) return;

      final cubit = context.read<AttendanceCubit>();
      final errors = <AttendanceImportError>[
        ...importResult.errors.map(
          (e) => (rowNumber: e.rowNumber, reason: e.reason.tr()),
        ),
      ];

      var successCount = 0;
      for (var i = 0; i < importResult.records.length; i++) {
        final record = importResult.records[i];
        try {
          await cubit.addAttendance(record);
          successCount++;
        } catch (_) {
          errors.add((
            rowNumber: i + 2,
            reason: 'attendance.import_row_failed'.tr(),
          ));
        }
      }

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => AttendanceImportSummaryDialog(
          successCount: successCount,
          errors: errors,
        ),
      );
      _reloadAttendance();
    } finally {
      if (mounted) setState(() => _isExcelBusy = false);
    }
  }

  Future<void> _onExportExcel(
    List<AttendanceModel> records,
    Map<String, String> employeeNamesById,
    Map<String, String> departmentNamesById,
  ) async {
    if (!_canExport || _isExcelBusy) return;

    setState(() => _isExcelBusy = true);
    try {
      final resolvedRecords = records.map((record) {
        final existingName = record.employeeName?.trim();
        final mappedName = (existingName != null && existingName.isNotEmpty)
            ? existingName
            : employeeNamesById[record.employeeId]?.trim();

        final existingDept = record.departmentName?.trim();
        final mappedDept = (existingDept != null && existingDept.isNotEmpty)
            ? existingDept
            : departmentNamesById[record.employeeId]?.trim();

        if (mappedName == record.employeeName &&
            mappedDept == record.departmentName) {
          return record;
        }

        return record.copyWith(
          employeeName: mappedName ?? record.employeeName,
          departmentName: mappedDept ?? record.departmentName,
        );
      }).toList();

      await widget.excelService.exportToExcel(resolvedRecords);
    } finally {
      if (mounted) setState(() => _isExcelBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canCreate = _canCreate;
    final canEdit = _canEdit;
    final canDelete = _canDelete;
    final canExport = _canExport;

    return Scaffold(
      appBar: AppBar(
        title: Text('navigation.attendance'.tr()),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'common.refresh'.tr(),
            icon: const Icon(Icons.refresh),
            onPressed: _reloadAttendance,
          ),
        ],
      ),
      floatingActionButton: canCreate
          ? BlocBuilder<AttendanceCubit, AttendanceState>(
              builder: (context, state) {
                final isBusy =
                    _isExcelBusy ||
                    (state is AttendanceLoaded && state.isSubmitting);
                return FloatingActionButton.extended(
                  onPressed: isBusy ? null : _onAddTap,
                  icon: const Icon(Icons.add),
                  label: Text('common.add'.tr()),
                );
              },
            )
          : null,
      body: BlocBuilder<EmployeesCubit, EmployeesState>(
        builder: (context, employeesState) {
          final employeeNamesById = _buildEmployeeNamesMap(employeesState);
          final departmentNamesById = _buildDepartmentNamesMap(employeesState);

          return BlocConsumer<AttendanceCubit, AttendanceState>(
            listener: (context, state) {
              if (state is AttendanceError) {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(state.message.tr()),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
              }
            },
            builder: (context, state) {
              final isSubmitting =
                  _isExcelBusy ||
                  (state is AttendanceLoaded && state.isSubmitting);
              final isPageLoading =
                  state is AttendanceLoaded && state.isPageLoading;
              final records = state is AttendanceLoaded
                  ? state.records
                  : const <AttendanceModel>[];

              return RefreshIndicator(
                onRefresh: () async => _reloadAttendance(),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 88.h),
                  children: [
                    AttendanceFilterBar(
                      searchController: _searchController,
                      fromDate: _fromDate,
                      toDate: _toDate,
                      onSearchChanged: _onSearchChanged,
                      onPickFromDate: () => _pickDate(isFrom: true),
                      onPickToDate: () => _pickDate(isFrom: false),
                      onClearFilters: _clearFilters,
                    ),
                    SizedBox(height: 12.h),
                    AttendanceActionsBar(
                      canCreate: canCreate,
                      canExport: canExport,
                      isBusy: isSubmitting,
                      onAdd: _onAddTap,
                      onImportExcel: _onImportExcel,
                      onExportExcel: () => _onExportExcel(
                        records,
                        employeeNamesById,
                        departmentNamesById,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    if (state is AttendanceLoading)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.h),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    else if (state is AttendanceError && records.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.h),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(state.message.tr()),
                              SizedBox(height: 12.h),
                              OutlinedButton(
                                onPressed: _reloadAttendance,
                                child: Text('common.retry'.tr()),
                              ),
                            ],
                          ),
                        ),
                      )
                    else ...[
                      Opacity(
                        opacity: isPageLoading ? 0.55 : 1,
                        child: IgnorePointer(
                          ignoring: isPageLoading,
                          child: AttendanceTableSection(
                            records: records,
                            employeeNamesById: employeeNamesById,
                            departmentNamesById: departmentNamesById,
                            canEdit: canEdit,
                            canDelete: canDelete,
                            onEdit: _onEditTap,
                            onDelete: _onDeleteTap,
                          ),
                        ),
                      ),
                      if (state is AttendanceLoaded) ...[
                        SizedBox(height: 14.h),
                        AttendancePaginationBar(
                          currentPage: state.currentPage,
                          totalPages: state.totalPages,
                          totalCount: state.totalCount,
                          pageSize: state.pageSize,
                          isDisabled: isPageLoading || isSubmitting,
                          onPageSelected: (page) {
                            context.read<AttendanceCubit>().goToPage(page);
                          },
                        ),
                      ],
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
