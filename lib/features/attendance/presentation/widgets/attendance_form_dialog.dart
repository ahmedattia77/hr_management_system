import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';

typedef AttendanceEmployeeOption = ({String id, String name});

class AttendanceFormDialog extends StatefulWidget {
  const AttendanceFormDialog({
    super.key,
    required this.employees,
    this.initialRecord,
  });

  final List<AttendanceEmployeeOption> employees;
  final AttendanceModel? initialRecord;

  @override
  State<AttendanceFormDialog> createState() => _AttendanceFormDialogState();
}

class _AttendanceFormDialogState extends State<AttendanceFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  String? _selectedEmployeeId;
  late DateTime _attendanceDate;
  late TimeOfDay _checkInTime;
  late TimeOfDay _checkOutTime;
  String? _validationError;

  bool get _isEditing => widget.initialRecord != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialRecord;
    if (initial != null) {
      _selectedEmployeeId = initial.employeeId;
      _attendanceDate = initial.attendanceDate;
      _checkInTime =
          _parseTime(initial.checkIn) ?? const TimeOfDay(hour: 9, minute: 0);
      _checkOutTime =
          _parseTime(initial.checkOut) ?? const TimeOfDay(hour: 17, minute: 0);
      _notesController.text = initial.notes ?? '';
    } else {
      _selectedEmployeeId = widget.employees.isNotEmpty
          ? widget.employees.first.id
          : null;
      _attendanceDate = DateTime.now();
      _checkInTime = const TimeOfDay(hour: 9, minute: 0);
      _checkOutTime = const TimeOfDay(hour: 17, minute: 0);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _resolveEmployeeLabel(AttendanceModel record) {
    final directName = record.employeeName?.trim();
    if (directName != null && directName.isNotEmpty) {
      return directName;
    }

    for (final emp in widget.employees) {
      if (emp.id == record.employeeId) {
        return emp.name;
      }
    }

    return record.employeeId;
  }

  TimeOfDay? _parseTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTimeForDb(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  String _formatTimeLabel(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDateLabel(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _attendanceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() {
        _attendanceDate = picked;
        _validationError = null;
      });
    }
  }

  Future<void> _pickTime({required bool isCheckIn}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isCheckIn ? _checkInTime : _checkOutTime,
    );
    if (picked != null && mounted) {
      setState(() {
        if (isCheckIn) {
          _checkInTime = picked;
        } else {
          _checkOutTime = picked;
        }
        _validationError = null;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final checkInMinutes = _checkInTime.hour * 60 + _checkInTime.minute;
    final checkOutMinutes = _checkOutTime.hour * 60 + _checkOutTime.minute;

    if (checkOutMinutes <= checkInMinutes) {
      setState(() {
        _validationError = 'errors.invalid_attendance_times'.tr();
      });
      return;
    }

    final model = AttendanceModel(
      id: widget.initialRecord?.id,
      employeeId: _selectedEmployeeId!,
      attendanceDate: _attendanceDate,
      checkIn: _formatTimeForDb(_checkInTime),
      checkOut: _formatTimeForDb(_checkOutTime),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    Navigator.of(context).pop(model);
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.initialRecord;

    return AlertDialog(
      title: Text(
        _isEditing
            ? 'attendance.edit_record'.tr()
            : 'attendance.add_record'.tr(),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_isEditing)
                DropdownButtonFormField<String>(
                  initialValue: _selectedEmployeeId,
                  decoration: InputDecoration(
                    labelText: 'attendance.employee'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  items: widget.employees
                      .map(
                        (emp) => DropdownMenuItem<String>(
                          value: emp.id,
                          child: Text(
                            emp.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _selectedEmployeeId = value),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'validation.required'.tr()
                      : null,
                )
              else
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'attendance.employee'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: Text(
                    _resolveEmployeeLabel(initial!),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              SizedBox(height: 12.h),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  '${'attendance.date'.tr()}: ${_formatDateLabel(_attendanceDate)}',
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isCheckIn: true),
                      icon: const Icon(Icons.login),
                      label: Text(
                        '${'attendance.check_in'.tr()} ${_formatTimeLabel(_checkInTime)}',
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickTime(isCheckIn: false),
                      icon: const Icon(Icons.logout),
                      label: Text(
                        '${'attendance.check_out'.tr()} ${_formatTimeLabel(_checkOutTime)}',
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'attendance.notes'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
              if (_validationError != null) ...[
                SizedBox(height: 8.h),
                Text(
                  _validationError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('common.cancel'.tr()),
        ),
        FilledButton(onPressed: _submit, child: Text('common.save'.tr())),
      ],
    );
  }
}
