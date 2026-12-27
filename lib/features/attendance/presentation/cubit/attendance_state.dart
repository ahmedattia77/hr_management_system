import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';

sealed class AttendanceState {
  const AttendanceState();
}

final class AttendanceInitial extends AttendanceState {
  const AttendanceInitial();
}

final class AttendanceLoading extends AttendanceState {
  const AttendanceLoading();
}

final class AttendanceLoaded extends AttendanceState {
  final List<AttendanceModel> records;
  final String? selectedEmployeeId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool isSubmitting;

  const AttendanceLoaded({
    required this.records,
    this.selectedEmployeeId,
    this.fromDate,
    this.toDate,
    this.isSubmitting = false,
  });

  AttendanceLoaded copyWith({
    List<AttendanceModel>? records,
    String? selectedEmployeeId,
    bool clearEmployeeFilter = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    bool? isSubmitting,
  }) {
    return AttendanceLoaded(
      records: records ?? this.records,
      selectedEmployeeId: clearEmployeeFilter
          ? null
          : (selectedEmployeeId ?? this.selectedEmployeeId),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

final class AttendanceError extends AttendanceState {
  final String message;

  const AttendanceError(this.message);
}
