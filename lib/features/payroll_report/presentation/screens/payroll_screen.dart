import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/payroll_report/data/model/payroll_report_model.dart';
import 'package:hr_management_system/features/payroll_report/presentation/cubit/payroll_cubit.dart';
import 'package:hr_management_system/features/payroll_report/presentation/cubit/payroll_state.dart';
import 'package:hr_management_system/features/payroll_report/presentation/widgets/payroll_excel_service.dart';
import 'package:hr_management_system/features/payroll_report/presentation/widgets/payroll_filter_bar.dart';
import 'package:hr_management_system/features/payroll_report/presentation/widgets/payroll_pagination_bar.dart';
import 'package:hr_management_system/features/payroll_report/presentation/widgets/payroll_table_section.dart';

class PayrollScreen extends StatefulWidget {
  const PayrollScreen({
    super.key,
    this.excelService = const PayrollExcelService(),
  });

  final PayrollExcelService excelService;

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  late int _selectedMonth;
  late int _selectedYear;
  String _searchQuery = '';
  bool _isExporting = false;

  List<int> get _years {
    final currentYear = DateTime.now().year;
    return List.generate(7, (index) => currentYear - 5 + index);
  }

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PayrollCubit>().loadReport(
        month: _selectedMonth,
        year: _selectedYear,
        searchQuery: '',
        page: 1,
        pageSize: PayrollCubit.defaultPageSize,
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
    context.read<PayrollCubit>().applyFilters(
      month: _selectedMonth,
      year: _selectedYear,
      searchQuery: _searchQuery,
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

  void _clearFilters() {
    _searchDebounce?.cancel();
    final now = DateTime.now();
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedMonth = now.month;
      _selectedYear = now.year;
    });
    _applyFilters();
  }

  Future<void> _onExportExcel(List<PayrollReportModel> items) async {
    if (_isExporting || items.isEmpty) return;

    setState(() => _isExporting = true);
    try {
      await widget.excelService.exportToExcel(
        records: items,
        month: _selectedMonth,
        year: _selectedYear,
        searchQuery: _searchQuery,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showPayslipDialog(PayrollReportModel item) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('payroll.payslip_title'.tr()),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PayslipRow(
                label: 'payroll.columns.employee'.tr(),
                value: item.employeeName,
              ),
              _PayslipRow(
                label: 'payroll.columns.department'.tr(),
                value: item.departmentName.isEmpty ? '-' : item.departmentName,
              ),
              _PayslipRow(
                label: 'payroll.period'.tr(),
                value:
                    '${'payroll.months.$_selectedMonth'.tr()} $_selectedYear',
              ),
              const Divider(),
              _PayslipRow(
                label: 'payroll.columns.base_salary'.tr(),
                value: item.baseSalary.toStringAsFixed(2),
              ),
              _PayslipRow(
                label: 'payroll.columns.attendance_days'.tr(),
                value: '${item.attendanceDays}',
              ),
              _PayslipRow(
                label: 'payroll.columns.absent_days'.tr(),
                value: '${item.absentDays}',
              ),
              _PayslipRow(
                label: 'payroll.columns.overtime_hours'.tr(),
                value: item.overtimeHours.toStringAsFixed(2),
              ),
              _PayslipRow(
                label: 'payroll.columns.deduction_hours'.tr(),
                value: item.deductionHours.toStringAsFixed(2),
              ),
              _PayslipRow(
                label: 'payroll.columns.total_overtime'.tr(),
                value: '+${item.totalOvertime.toStringAsFixed(2)}',
              ),
              _PayslipRow(
                label: 'payroll.columns.total_deduction'.tr(),
                value: '-${item.totalDeduction.toStringAsFixed(2)}',
              ),
              const Divider(),
              _PayslipRow(
                label: 'payroll.columns.net_salary'.tr(),
                value: item.netSalary.toStringAsFixed(2),
                isBold: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('common.close'.tr()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('navigation.payroll'.tr()),
        centerTitle: true,
        actions: [
          BlocBuilder<PayrollCubit, PayrollState>(
            builder: (context, state) {
              final items = state is PayrollLoaded
                  ? state.items
                  : const <PayrollReportModel>[];
              return IconButton(
                tooltip: 'common.export_excel'.tr(),
                icon: _isExporting
                    ? SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.file_download_outlined),
                onPressed: (_isExporting || items.isEmpty)
                    ? null
                    : () => _onExportExcel(items),
              );
            },
          ),
          IconButton(
            tooltip: 'common.refresh'.tr(),
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<PayrollCubit>().refresh(),
          ),
        ],
      ),
      body: BlocConsumer<PayrollCubit, PayrollState>(
        listener: (context, state) {
          if (state is PayrollError) {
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
          final loaded = state is PayrollLoaded
              ? state
              : (state is PayrollError ? state.previousLoaded : null);

          final items = loaded?.items ?? const <PayrollReportModel>[];
          final isPageLoading = loaded?.isPageLoading ?? false;
          final hasAttendanceData = loaded?.hasAttendanceData ?? true;

          return RefreshIndicator(
            onRefresh: () => context.read<PayrollCubit>().refresh(),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
              children: [
                PayrollFilterBar(
                  searchController: _searchController,
                  selectedMonth: _selectedMonth,
                  selectedYear: _selectedYear,
                  years: _years,
                  onSearchChanged: _onSearchChanged,
                  onMonthChanged: (month) {
                    setState(() => _selectedMonth = month);
                    _applyFilters();
                  },
                  onYearChanged: (year) {
                    setState(() => _selectedYear = year);
                    _applyFilters();
                  },
                  onSearchSubmit: _applyFilters,
                  onClearFilters: _clearFilters,
                ),
                if (loaded != null && !hasAttendanceData) ...[
                  SizedBox(height: 10.h),
                  MaterialBanner(
                    content: Text('payroll.no_attendance_warning'.tr()),
                    leading: const Icon(Icons.info_outline),
                    actions: const [SizedBox.shrink()],
                  ),
                ],
                SizedBox(height: 14.h),
                if (state is PayrollLoading)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 48.h),
                    child: const Center(child: CircularProgressIndicator()),
                  )
                else if (state is PayrollError && items.isEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 48.h),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.message.tr()),
                          SizedBox(height: 12.h),
                          OutlinedButton(
                            onPressed: _applyFilters,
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
                      child: PayrollTableSection(
                        items: items,
                        onPrintPayslip: _showPayslipDialog,
                      ),
                    ),
                  ),
                  if (loaded != null) ...[
                    SizedBox(height: 14.h),
                    PayrollPaginationBar(
                      currentPage: loaded.currentPage,
                      totalPages: loaded.totalPages,
                      totalCount: loaded.totalCount,
                      pageSize: loaded.pageSize,
                      isDisabled: isPageLoading || _isExporting,
                      onPageSelected: (page) {
                        context.read<PayrollCubit>().goToPage(page);
                      },
                    ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PayslipRow extends StatelessWidget {
  const _PayslipRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyMedium;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
