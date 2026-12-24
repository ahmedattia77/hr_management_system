class EmployeeModel {
  final String? id;
  final String fullName;
  final String departmentId;
  final String? departmentName;
  final String address;
  final String phone;
  final DateTime birthDate;
  final String gender;
  final String nationalId;
  final String nationality;
  final DateTime contractDate;
  final double salary;
  final String checkInTime;
  final String checkOutTime;

  const EmployeeModel({
    this.id,
    required this.fullName,
    required this.departmentId,
    this.departmentName,
    required this.address,
    required this.phone,
    required this.birthDate,
    required this.gender,
    required this.nationalId,
    required this.nationality,
    required this.contractDate,
    required this.salary,
    required this.checkInTime,
    required this.checkOutTime,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    final departmentRow = json['departments'];
    String? deptName;
    if (departmentRow is Map<String, dynamic>) {
      deptName = departmentRow['name'] as String?;
    } else if (departmentRow is Map) {
      deptName = departmentRow['name']?.toString();
    }

    return EmployeeModel(
      id: json['id'] as String?,
      fullName: json['full_name'] as String,
      departmentId: (json['department_id'] as String?) ?? '',
      departmentName: deptName ?? json['department_name'] as String?,
      address: json['address'] as String,
      phone: json['phone'] as String,
      birthDate: DateTime.parse(json['birth_date'] as String),
      gender: json['gender'] as String,
      nationalId: json['national_id'] as String,
      nationality: json['nationality'] as String,
      contractDate: DateTime.parse(json['contract_date'] as String),
      salary: (json['salary'] as num).toDouble(),
      checkInTime: (json['check_in_time'] as String).substring(0, 5),
      checkOutTime: (json['check_out_time'] as String).substring(0, 5),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName.trim(),
      'department_id': departmentId.trim(),
      'address': address.trim(),
      'phone': phone.trim(),
      'birth_date': _formatDate(birthDate),
      'gender': gender,
      'national_id': nationalId.trim(),
      'nationality': nationality.trim(),
      'contract_date': _formatDate(contractDate),
      'salary': salary,
      'check_in_time': _normalizeTime(checkInTime),
      'check_out_time': _normalizeTime(checkOutTime),
    };
  }

  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _normalizeTime(String time) {
    final parts = time.trim().split(':');
    if (parts.length == 2) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}:00';
    }
    return time.trim();
  }
}
