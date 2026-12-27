import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';

typedef AttendanceEmployeeOption = ({
  String id,
  String name,
  String? departmentName,
});

class AttendanceFormScreen extends StatefulWidget {
  const AttendanceFormScreen({
    super.key,
    required this.employees,
    this.initialRecord,
    this.canSave = true,
  });

  final List<AttendanceEmployeeOption> employees;
  final AttendanceModel? initialRecord;
  final bool canSave;

  @override
  State<AttendanceFormScreen> createState() => _AttendanceFormScreenState();
}

class _AttendanceFormScreenState extends State<AttendanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _employeeSearchController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedEmployeeId;
  String _employeeQuery = '';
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
      _attendanceDate = DateTime.now();
      _checkInTime = const TimeOfDay(hour: 9, minute: 0);
      _checkOutTime = const TimeOfDay(hour: 17, minute: 0);
    }
  }

  @override
  void dispose() {
    _employeeSearchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  List<AttendanceEmployeeOption> get _filteredEmployees {
    final q = _employeeQuery.trim().toLowerCase();
    if (q.isEmpty) return widget.employees;
    return widget.employees
        .where(
          (emp) =>
              emp.name.toLowerCase().contains(q) ||
              emp.id.toLowerCase().contains(q),
        )
        .toList();
  }

  String _resolveEmployeeLabel(AttendanceModel record) {
    final directName = record.employeeName?.trim();
    if (directName != null && directName.isNotEmpty) {
      return directName;
    }
    for (final emp in widget.employees) {
      if (emp.id == record.employeeId) return emp.name;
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
    if (!widget.canSave) return;
    if (!_formKey.currentState!.validate()) return;

    if (!_isEditing &&
        (_selectedEmployeeId == null || _selectedEmployeeId!.isEmpty)) {
      setState(() => _validationError = 'validation.required'.tr());
      return;
    }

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
      employeeId: _isEditing
          ? widget.initialRecord!.employeeId
          : _selectedEmployeeId!,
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
    final employees = _filteredEmployees;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? 'attendance.edit_record'.tr()
              : 'attendance.add_record'.tr(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            if (!_isEditing) ...[
              Text(
                'attendance.employee'.tr(),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: _employeeSearchController,
                enabled: widget.canSave,
                decoration: InputDecoration(
                  hintText: 'common.search_by_name'.tr(),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _employeeQuery.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _employeeSearchController.clear();
                            setState(() => _employeeQuery = '');
                          },
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onChanged: (value) => setState(() => _employeeQuery = value),
              ),
              SizedBox(height: 8.h),
              Container(
                constraints: BoxConstraints(maxHeight: 220.h),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: employees.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.w),
                          child: Text('attendance.no_employees_found'.tr()),
                        ),
                      )
                    : ListView.separated(
                        itemCount: employees.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final emp = employees[index];
                          final isSelected = emp.id == _selectedEmployeeId;
                          return ListTile(
                            enabled: widget.canSave,
                            selected: isSelected,
                            leading: Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                            ),
                            title: Text(
                              emp.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onTap: widget.canSave
                                ? () {
                                    setState(() {
                                      _selectedEmployeeId = emp.id;
                                      _validationError = null;
                                    });
                                  }
                                : null,
                          );
                        },
                      ),
              ),
            ] else ...[
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'attendance.employee'.tr(),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  _resolveEmployeeLabel(initial!),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            SizedBox(height: 16.h),
            OutlinedButton.icon(
              onPressed: widget.canSave ? _pickDate : null,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                '${'attendance.date'.tr()}: ${_formatDateLabel(_attendanceDate)}',
              ),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.canSave
                        ? () => _pickTime(isCheckIn: true)
                        : null,
                    icon: const Icon(Icons.login),
                    label: Text(
                      '${'attendance.check_in'.tr()} ${_formatTimeLabel(_checkInTime)}',
                    ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: widget.canSave
                        ? () => _pickTime(isCheckIn: false)
                        : null,
                    icon: const Icon(Icons.logout),
                    label: Text(
                      '${'attendance.check_out'.tr()} ${_formatTimeLabel(_checkOutTime)}',
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            TextFormField(
              controller: _notesController,
              enabled: widget.canSave,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'attendance.notes'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
            if (_validationError != null) ...[
              SizedBox(height: 10.h),
              Text(
                _validationError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12.sp,
                ),
              ),
            ],
            if (widget.canSave) ...[
              SizedBox(height: 24.h),
              FilledButton(onPressed: _submit, child: Text('common.save'.tr())),
            ],
          ],
        ),
      ),
    );
  }
}
