import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';
import 'package:hr_management_system/features/attendance/presentation/cubit/attendance_cubit.dart';
import 'package:hr_management_system/features/attendance/presentation/cubit/attendance_state.dart';
import 'package:hr_management_system/features/attendance/presentation/screens/attendance_form_screen.dart';
import 'package:hr_management_system/features/attendance/presentation/widgets/attendance_excel_service.dart';
import 'package:hr_management_system/features/attendance/presentation/widgets/attendance_filter_bar.dart';
import 'package:hr_management_system/features/attendance/presentation/widgets/attendance_table_section.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/module_permission_entity.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
import 'package:hr_management_system/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:hr_management_system/features/employees/presentation/cubit/employees_state.dart';

class AttendanceRecordsScreen extends StatefulWidget {
  const AttendanceRecordsScreen({
    super.key,
    required this.user,
    this.employees = const [],
    this.excelService = const AttendanceExcelService(),
    this.initialSearchQuery = '',
    this.initialFromDate,
    this.initialToDate,
  });

  final UserEntity user;
  final List<AttendanceEmployeeOption> employees;
  final AttendanceExcelService excelService;
  final String initialSearchQuery;
  final DateTime? initialFromDate;
  final DateTime? initialToDate;

  @override
  State<AttendanceRecordsScreen> createState() =>
      _AttendanceRecordsScreenState();
}

class _AttendanceRecordsScreenState extends State<AttendanceRecordsScreen> {
  static const int _pageSize = 10;

  late final TextEditingController _searchController;
  Timer? _searchDebounce;
  late String _searchQuery;
  DateTime? _fromDate;
  DateTime? _toDate;

  bool get _canEdit => widget.user.hasAccessTo(
    AppModule.attendance,
    action: PermissionAction.update,
  );
  bool get _canDelete => widget.user.hasAccessTo(
    AppModule.attendance,
    action: PermissionAction.delete,
  );

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialSearchQuery;
    _searchController = TextEditingController(text: _searchQuery);
    _fromDate = widget.initialFromDate;
    _toDate = widget.initialToDate;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AttendanceCubit>().loadAttendance(
        page: 1,
        pageSize: _pageSize,
        searchQuery: _searchQuery,
        fromDate: _fromDate,
        toDate: _toDate,
        showFullLoading: true,
      );
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<AttendanceCubit>().loadAttendance(
      page: 1,
      pageSize: _pageSize,
      searchQuery: _searchQuery,
      fromDate: _fromDate,
      toDate: _toDate,
      showFullLoading: false,
    );
  }

  void _onSearchChanged(String value) {
    _searchQuery = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      _applyFilters();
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

    _applyFilters();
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

  List<int> _visiblePageNumbers(int currentPage, int totalPages) {
    if (totalPages <= 7) {
      return List.generate(totalPages, (index) => index + 1);
    }

    final pages = <int>{1, totalPages};
    for (var i = currentPage - 1; i <= currentPage + 1; i++) {
      if (i > 1 && i < totalPages) pages.add(i);
    }
    final sorted = pages.toList()..sort();
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('attendance.all_records'.tr()),
        centerTitle: true,
      ),
      body: BlocBuilder<EmployeesCubit, EmployeesState>(
        builder: (context, employeesState) {
          final employeeNamesById = _buildEmployeeNamesMap(employeesState);
          final departmentNamesById = _buildDepartmentNamesMap(employeesState);

          return BlocBuilder<AttendanceCubit, AttendanceState>(
            builder: (context, state) {
              final records = state is AttendanceLoaded
                  ? state.records
                  : const <AttendanceModel>[];
              final currentPage = state is AttendanceLoaded
                  ? state.currentPage
                  : 1;
              final totalPages = state is AttendanceLoaded
                  ? state.totalPages
                  : 1;
              final totalCount = state is AttendanceLoaded
                  ? state.totalCount
                  : 0;
              final isPageLoading = state is AttendanceLoaded
                  ? state.isPageLoading
                  : false;

              return RefreshIndicator(
                onRefresh: () async => _applyFilters(),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'attendance.total_records'.tr(
                            namedArgs: {'count': totalCount.toString()},
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        if (isPageLoading)
                          SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    if (state is AttendanceLoading)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.h),
                        child: const Center(child: CircularProgressIndicator()),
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
                            canEdit: _canEdit,
                            canDelete: _canDelete,
                            onEdit: _onEditTap,
                            onDelete: _onDeleteTap,
                          ),
                        ),
                      ),
                      if (totalPages > 1) ...[
                        SizedBox(height: 16.h),
                        _PaginationBar(
                          currentPage: currentPage,
                          totalPages: totalPages,
                          visiblePages: _visiblePageNumbers(
                            currentPage,
                            totalPages,
                          ),
                          isDisabled: isPageLoading,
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

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.visiblePages,
    required this.isDisabled,
    required this.onPageSelected,
  });

  final int currentPage;
  final int totalPages;
  final List<int> visiblePages;
  final bool isDisabled;
  final ValueChanged<int> onPageSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6.w,
      runSpacing: 6.h,
      children: [
        IconButton(
          onPressed: isDisabled || currentPage <= 1
              ? null
              : () => onPageSelected(currentPage - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        for (var i = 0; i < visiblePages.length; i++) ...[
          if (i > 0 && visiblePages[i] - visiblePages[i - 1] > 1)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: const Text('...'),
            ),
          Builder(
            builder: (context) {
              final page = visiblePages[i];
              final isSelected = page == currentPage;
              return SizedBox(
                width: 38.w,
                height: 36.h,
                child: isSelected
                    ? FilledButton(
                        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: isDisabled
                            ? null
                            : () => onPageSelected(page),
                        child: Text('$page'),
                      )
                    : OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: colorScheme.onSurface,
                        ),
                        onPressed: isDisabled
                            ? null
                            : () => onPageSelected(page),
                        child: Text('$page'),
                      ),
              );
            },
          ),
        ],
        IconButton(
          onPressed: isDisabled || currentPage >= totalPages
              ? null
              : () => onPageSelected(currentPage + 1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
