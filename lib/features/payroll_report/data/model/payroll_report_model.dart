class PayrollReportModel {
  const PayrollReportModel({
    required this.employeeId,
    required this.employeeName,
    required this.departmentName,
    required this.baseSalary,
    required this.attendanceDays,
    required this.absentDays,
    required this.overtimeHours,
    required this.deductionHours,
    required this.totalOvertime,
    required this.totalDeduction,
    required this.netSalary,
    required this.hasAttendanceData,
  });

  final String employeeId;
  final String employeeName;
  final String departmentName;
  final double baseSalary;
  final int attendanceDays;
  final int absentDays;
  final double overtimeHours;
  final double deductionHours;
  final double totalOvertime;
  final double totalDeduction;
  final double netSalary;
  final bool hasAttendanceData;

  factory PayrollReportModel.fromJson(Map<String, dynamic> json) {
    return PayrollReportModel(
      employeeId: (json['employee_id'] ?? '').toString(),
      employeeName: (json['employee_name'] ?? '').toString(),
      departmentName: (json['department_name'] ?? '').toString(),
      baseSalary: _toDouble(json['base_salary']),
      attendanceDays: _toInt(json['attendance_days']),
      absentDays: _toInt(json['absent_days']),
      overtimeHours: _toDouble(json['overtime_hours']),
      deductionHours: _toDouble(json['deduction_hours']),
      totalOvertime: _toDouble(json['total_overtime']),
      totalDeduction: _toDouble(json['total_deduction']),
      netSalary: _toDouble(json['net_salary']),
      hasAttendanceData: json['has_attendance_data'] as bool? ?? false,
    );
  }

  PayrollReportModel copyWith({
    String? employeeId,
    String? employeeName,
    String? departmentName,
    double? baseSalary,
    int? attendanceDays,
    int? absentDays,
    double? overtimeHours,
    double? deductionHours,
    double? totalOvertime,
    double? totalDeduction,
    double? netSalary,
    bool? hasAttendanceData,
  }) {
    return PayrollReportModel(
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      departmentName: departmentName ?? this.departmentName,
      baseSalary: baseSalary ?? this.baseSalary,
      attendanceDays: attendanceDays ?? this.attendanceDays,
      absentDays: absentDays ?? this.absentDays,
      overtimeHours: overtimeHours ?? this.overtimeHours,
      deductionHours: deductionHours ?? this.deductionHours,
      totalOvertime: totalOvertime ?? this.totalOvertime,
      totalDeduction: totalDeduction ?? this.totalDeduction,
      netSalary: netSalary ?? this.netSalary,
      hasAttendanceData: hasAttendanceData ?? this.hasAttendanceData,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }
}

class PayrollReportPageResult {
  const PayrollReportPageResult({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
    required this.hasAttendanceData,
  });

  final List<PayrollReportModel> items;
  final int totalCount;
  final int page;
  final int pageSize;
  final bool hasAttendanceData;

  int get totalPages {
    if (totalCount <= 0) return 1;
    return (totalCount / pageSize).ceil();
  }
}
