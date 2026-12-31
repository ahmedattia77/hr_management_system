class AttendancePageResult {
  final List<AttendanceModel> items;
  final int totalCount;
  final int page;
  final int pageSize;

  const AttendancePageResult({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.pageSize,
  });

  int get totalPages => totalCount == 0 ? 1 : (totalCount / pageSize).ceil();

  bool get hasNextPage => page < totalPages;
  bool get hasPreviousPage => page > 1;
}

class AttendanceModel {
  final String? id;
  final String employeeId;
  final DateTime attendanceDate;
  final String checkIn; // format: HH:mm:ss
  final String checkOut; // format: HH:mm:ss
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? createdBy;

  final String? employeeName;
  final String? departmentName;
  final String? employeeCheckInTime;
  final String? employeeCheckOutTime;

  const AttendanceModel({
    this.id,
    required this.employeeId,
    required this.attendanceDate,
    required this.checkIn,
    required this.checkOut,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.employeeName,
    this.departmentName,
    this.employeeCheckInTime,
    this.employeeCheckOutTime,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final employee = json['employees'] as Map<String, dynamic>?;
    final department = employee?['departments'] as Map<String, dynamic>?;

    return AttendanceModel(
      id: json['id'] as String?,
      employeeId: json['employee_id'] as String,
      attendanceDate: DateTime.parse(json['attendance_date'] as String),
      checkIn: json['check_in'] as String,
      checkOut: json['check_out'] as String,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      createdBy: json['created_by'] as String?,
      employeeName: employee?['full_name'] as String?,
      departmentName: department?['name'] as String?,
      employeeCheckInTime: employee?['check_in_time'] as String?,
      employeeCheckOutTime: employee?['check_out_time'] as String?,
    );
  }

  factory AttendanceModel.fromRpcJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] as String?,
      employeeId: json['employee_id'] as String,
      attendanceDate: DateTime.parse(json['attendance_date'] as String),
      checkIn: json['check_in'] as String,
      checkOut: json['check_out'] as String,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      createdBy: json['created_by'] as String?,
      employeeName: json['employee_name'] as String?,
      departmentName: json['department_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final dateStr =
        '${attendanceDate.year.toString().padLeft(4, '0')}-${attendanceDate.month.toString().padLeft(2, '0')}-${attendanceDate.day.toString().padLeft(2, '0')}';

    return {
      'employee_id': employeeId,
      'attendance_date': dateStr,
      'check_in': checkIn,
      'check_out': checkOut,
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    };
  }

  AttendanceModel copyWith({
    String? id,
    String? employeeId,
    DateTime? attendanceDate,
    String? checkIn,
    String? checkOut,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? employeeName,
    String? departmentName,
    String? employeeCheckInTime,
    String? employeeCheckOutTime,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      attendanceDate: attendanceDate ?? this.attendanceDate,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      employeeName: employeeName ?? this.employeeName,
      departmentName: departmentName ?? this.departmentName,
      employeeCheckInTime: employeeCheckInTime ?? this.employeeCheckInTime,
      employeeCheckOutTime: employeeCheckOutTime ?? this.employeeCheckOutTime,
    );
  }
}
