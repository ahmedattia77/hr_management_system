import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/payroll_report/data/model/payroll_report_model.dart';

class PayrollTableSection extends StatelessWidget {
  const PayrollTableSection({
    super.key,
    required this.items,
    required this.onPrintPayslip,
  });

  final List<PayrollReportModel> items;
  final ValueChanged<PayrollReportModel> onPrintPayslip;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 16.w),
          child: Center(child: Text('payroll.empty'.tr())),
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            colorScheme.surfaceContainerHighest,
          ),
          columns: [
            DataColumn(label: Text('payroll.columns.employee'.tr())),
            DataColumn(label: Text('payroll.columns.department'.tr())),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.base_salary'.tr()),
            ),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.attendance_days'.tr()),
            ),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.absent_days'.tr()),
            ),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.overtime_hours'.tr()),
            ),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.deduction_hours'.tr()),
            ),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.total_overtime'.tr()),
            ),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.total_deduction'.tr()),
            ),
            DataColumn(
              numeric: true,
              label: Text('payroll.columns.net_salary'.tr()),
            ),
            DataColumn(label: Text('common.actions'.tr())),
          ],
          rows: items.map((item) {
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    item.employeeName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                DataCell(
                  Text(item.departmentName.isEmpty ? '-' : item.departmentName),
                ),
                DataCell(Text(item.baseSalary.toStringAsFixed(2))),
                DataCell(Text('${item.attendanceDays}')),
                DataCell(Text('${item.absentDays}')),
                DataCell(Text(item.overtimeHours.toStringAsFixed(2))),
                DataCell(Text(item.deductionHours.toStringAsFixed(2))),
                DataCell(
                  Text(
                    '+${item.totalOvertime.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.green.shade700),
                  ),
                ),
                DataCell(
                  Text(
                    '-${item.totalDeduction.toStringAsFixed(2)}',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
                DataCell(
                  Text(
                    item.netSalary.toStringAsFixed(2),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataCell(
                  IconButton(
                    tooltip: 'payroll.print_payslip'.tr(),
                    icon: const Icon(Icons.print_outlined),
                    onPressed: () => onPrintPayslip(item),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
