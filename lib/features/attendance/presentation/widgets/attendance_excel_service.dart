import 'dart:io';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

typedef AttendanceExcelRowError = ({int rowNumber, String reason});

class AttendanceExcelImportResult {
  const AttendanceExcelImportResult({
    required this.records,
    required this.errors,
    this.cancelled = false,
  });

  final List<AttendanceModel> records;
  final List<AttendanceExcelRowError> errors;
  final bool cancelled;
}

class AttendanceExcelService {
  const AttendanceExcelService();

  /// expected Excel format -> (.xlsx)
  /// 0: employee_id | 1: attendance_date (YYYY-MM-DD) | 2: check_in (HH:mm) | 3: check_out (HH:mm) | 4: notes ()
  Future<AttendanceExcelImportResult> importFromExcel() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx'],
    );

    if (result.isEmpty) {
      return const AttendanceExcelImportResult(
        records: [],
        errors: [],
        cancelled: true,
      );
    }

    final file = result.single;
    final bytes = file.path != null
        ? await File(file.path!).readAsBytes()
        : null;

    if (bytes == null) {
      return const AttendanceExcelImportResult(
        records: [],
        errors: [(rowNumber: 0, reason: 'attendance.excel_read_error')],
      );
    }

    final excel = Excel.decodeBytes(bytes);
    if (excel.tables.isEmpty) {
      return const AttendanceExcelImportResult(
        records: [],
        errors: [(rowNumber: 0, reason: 'attendance.excel_empty_file')],
      );
    }

    final sheet = excel.tables.values.first;
    final records = <AttendanceModel>[];
    final errors = <AttendanceExcelRowError>[];

    for (var i = 1; i < sheet.rows.length; i++) {
      final row = sheet.rows[i];
      final rowNumber = i + 1;

      if (row.every(
        (cell) => cell?.value == null || cell!.value.toString().trim().isEmpty,
      )) {
        continue;
      }

      if (row.length < 4) {
        errors.add((
          rowNumber: rowNumber,
          reason: 'attendance.excel_missing_columns',
        ));
        continue;
      }

      final employeeId = row[0]?.value?.toString().trim() ?? '';
      final dateRaw = row[1]?.value?.toString().trim() ?? '';
      final checkInRaw = row[2]?.value?.toString().trim() ?? '';
      final checkOutRaw = row[3]?.value?.toString().trim() ?? '';
      final notes = row.length > 4 ? row[4]?.value?.toString().trim() : null;

      if (employeeId.isEmpty ||
          dateRaw.isEmpty ||
          checkInRaw.isEmpty ||
          checkOutRaw.isEmpty) {
        errors.add((
          rowNumber: rowNumber,
          reason: 'attendance.excel_missing_fields',
        ));
        continue;
      }

      final parsedDate = DateTime.tryParse(dateRaw);
      if (parsedDate == null) {
        errors.add((
          rowNumber: rowNumber,
          reason: 'attendance.excel_invalid_date',
        ));
        continue;
      }

      final checkIn = _normalizeTime(checkInRaw);
      final checkOut = _normalizeTime(checkOutRaw);
      if (checkIn == null || checkOut == null) {
        errors.add((
          rowNumber: rowNumber,
          reason: 'attendance.excel_invalid_time',
        ));
        continue;
      }

      records.add(
        AttendanceModel(
          employeeId: employeeId,
          attendanceDate: parsedDate,
          checkIn: checkIn,
          checkOut: checkOut,
          notes: (notes != null && notes.isNotEmpty) ? notes : null,
        ),
      );
    }

    return AttendanceExcelImportResult(records: records, errors: errors);
  }

  Future<void> exportToExcel(List<AttendanceModel> records) async {
    final excel = Excel.createExcel();
    final sheetName = excel.getDefaultSheet() ?? 'Attendance';
    final sheet = excel[sheetName];

    sheet.appendRow([
      TextCellValue('employee_id'),
      TextCellValue('employee_name'),
      TextCellValue('department'),
      TextCellValue('attendance_date'),
      TextCellValue('check_in'),
      TextCellValue('check_out'),
      TextCellValue('notes'),
    ]);

    for (final record in records) {
      sheet.appendRow([
        TextCellValue(record.employeeId),
        TextCellValue(record.employeeName ?? ''),
        TextCellValue(record.departmentName ?? ''),
        TextCellValue(_formatDate(record.attendanceDate)),
        TextCellValue(record.checkIn),
        TextCellValue(record.checkOut),
        TextCellValue(record.notes ?? ''),
      ]);
    }

    final fileBytes = excel.encode();
    if (fileBytes == null) {
      throw Exception('attendance.excel_export_error');
    }

    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '${dir.path}/attendance_$timestamp.xlsx';
    final file = File(filePath);
    await file.writeAsBytes(fileBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)], text: 'Attendance Export'),
    );
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String? _normalizeTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2 || parts.length > 3) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final s = parts.length == 3 ? int.tryParse(parts[2]) : 0;
    if (h == null || m == null || s == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59 || s < 0 || s > 59) return null;

    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
