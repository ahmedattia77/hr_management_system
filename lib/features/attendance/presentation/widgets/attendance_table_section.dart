import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';

class AttendanceTableSection extends StatelessWidget {
  const AttendanceTableSection({
    super.key,
    required this.records,
    this.employeeNamesById = const {},
    this.departmentNamesById = const {},
    required this.canEdit,
    required this.canDelete,
    required this.onEdit,
    required this.onDelete,
  });

  final List<AttendanceModel> records;
  final Map<String, String> employeeNamesById;
  final Map<String, String> departmentNamesById;
  final bool canEdit;
  final bool canDelete;
  final ValueChanged<AttendanceModel> onEdit;
  final ValueChanged<AttendanceModel> onDelete;

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatTime(String raw) {
    return raw.length >= 5 ? raw.substring(0, 5) : raw;
  }

  String _resolveEmployeeLabel(AttendanceModel record) {
    final fromRecord = record.employeeName?.trim();
    if (fromRecord != null && fromRecord.isNotEmpty) {
      return fromRecord;
    }

    final fromLookup = employeeNamesById[record.employeeId]?.trim();
    if (fromLookup != null && fromLookup.isNotEmpty) {
      return fromLookup;
    }

    return record.employeeId;
  }

  String _resolveDepartmentLabel(AttendanceModel record) {
    final fromRecord = record.departmentName?.trim();
    if (fromRecord != null && fromRecord.isNotEmpty) {
      return fromRecord;
    }

    final fromLookup = departmentNamesById[record.employeeId]?.trim();
    if (fromLookup != null && fromLookup.isNotEmpty) {
      return fromLookup;
    }

    return '-';
  }

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 16.w),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.event_busy_outlined,
                  size: 40.sp,
                  color: Theme.of(context).colorScheme.outline,
                ),
                SizedBox(height: 8.h),
                Text(
                  'attendance.no_records'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final showActions = canEdit || canDelete;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 20.w,
          columns: [
            DataColumn(label: Text('attendance.employee'.tr())),
            DataColumn(label: Text('attendance.department'.tr())),
            DataColumn(label: Text('attendance.date'.tr())),
            DataColumn(label: Text('attendance.check_in'.tr())),
            DataColumn(label: Text('attendance.check_out'.tr())),
            DataColumn(label: Text('attendance.notes'.tr())),
            if (showActions) DataColumn(label: Text('common.actions'.tr())),
          ],
          rows: records.map((record) {
            return DataRow(
              cells: [
                DataCell(Text(_resolveEmployeeLabel(record))),
                DataCell(Text(_resolveDepartmentLabel(record))),
                DataCell(Text(_formatDate(record.attendanceDate))),
                DataCell(Text(_formatTime(record.checkIn))),
                DataCell(Text(_formatTime(record.checkOut))),
                DataCell(
                  SizedBox(
                    width: 140.w,
                    child: Text(
                      record.notes?.trim().isNotEmpty == true
                          ? record.notes!
                          : '-',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (showActions)
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (canEdit)
                          IconButton(
                            tooltip: 'common.edit'.tr(),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => onEdit(record),
                          ),
                        if (canDelete && record.id != null)
                          IconButton(
                            tooltip: 'common.delete'.tr(),
                            icon: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            onPressed: () => onDelete(record),
                          ),
                      ],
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
