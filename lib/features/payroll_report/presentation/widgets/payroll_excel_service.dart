import 'dart:io';

import 'package:excel/excel.dart';
import 'package:hr_management_system/features/payroll_report/data/model/payroll_report_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class PayrollExcelService {
  const PayrollExcelService();

  Future<void> exportToExcel({
    required List<PayrollReportModel> records,
    required int month,
    required int year,
    String? searchQuery,
  }) async {
    final excel = Excel.createExcel();
    final sheetName = excel.getDefaultSheet() ?? 'Payroll';
    final sheet = excel[sheetName];

    sheet.appendRow([
      // TextCellValue('employee_id'),
      TextCellValue('employee_name'),
      TextCellValue('department'),
      IntCellValue(month),
      IntCellValue(year),
      TextCellValue('base_salary'),
      TextCellValue('attendance_days'),
      TextCellValue('absent_days'),
      TextCellValue('overtime_hours'),
      TextCellValue('deduction_hours'),
      TextCellValue('total_overtime'),
      TextCellValue('total_deduction'),
      TextCellValue('net_salary'),
      TextCellValue('has_attendance_data'),
    ]);

    double sumBaseSalary = 0;
    int sumAttendanceDays = 0;
    int sumAbsentDays = 0;
    double sumOvertimeHours = 0;
    double sumDeductionHours = 0;
    double sumTotalOvertime = 0;
    double sumTotalDeduction = 0;
    double sumNetSalary = 0;

    for (final record in records) {
      sumBaseSalary += record.baseSalary;
      sumAttendanceDays += record.attendanceDays;
      sumAbsentDays += record.absentDays;
      sumOvertimeHours += record.overtimeHours;
      sumDeductionHours += record.deductionHours;
      sumTotalOvertime += record.totalOvertime;
      sumTotalDeduction += record.totalDeduction;
      sumNetSalary += record.netSalary;

      sheet.appendRow([
        TextCellValue(record.employeeName),
        TextCellValue(record.departmentName),
        IntCellValue(month),
        IntCellValue(year),
        DoubleCellValue(record.baseSalary),
        IntCellValue(record.attendanceDays),
        IntCellValue(record.absentDays),
        DoubleCellValue(record.overtimeHours),
        DoubleCellValue(record.deductionHours),
        DoubleCellValue(record.totalOvertime),
        DoubleCellValue(record.totalDeduction),
        DoubleCellValue(record.netSalary),
        TextCellValue(record.hasAttendanceData ? 'true' : 'false'),
      ]);
    }

    if (records.isNotEmpty) {
      sheet.appendRow([
        TextCellValue('TOTAL'),
        TextCellValue(''),
        TextCellValue(''),
        IntCellValue(month),
        IntCellValue(year),
        DoubleCellValue(_round2(sumBaseSalary)),
        IntCellValue(sumAttendanceDays),
        IntCellValue(sumAbsentDays),
        DoubleCellValue(_round2(sumOvertimeHours)),
        DoubleCellValue(_round2(sumDeductionHours)),
        DoubleCellValue(_round2(sumTotalOvertime)),
        DoubleCellValue(_round2(sumTotalDeduction)),
        DoubleCellValue(_round2(sumNetSalary)),
        TextCellValue(''),
      ]);
    }

    final fileBytes = excel.encode();
    if (fileBytes == null) {
      throw Exception('payroll.excel_export_error');
    }

    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final cleanMonth = month.toString().padLeft(2, '0');
    final searchPart = (searchQuery != null && searchQuery.trim().isNotEmpty)
        ? '_filtered'
        : '';
    final filePath =
        '${dir.path}/payroll_${year}_$cleanMonth${searchPart}_$timestamp.xlsx';

    final file = File(filePath);
    await file.writeAsBytes(fileBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath)],
        text: 'Payroll Export ($cleanMonth/$year)',
      ),
    );
  }

  double _round2(double value) => (value * 100).roundToDouble() / 100;
}
