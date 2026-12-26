class GeneralSettingsModel {
  final int id;
  final double overtimeRateHours;
  final double deductionRateHours;
  final String weeklyHoliday1;
  final String? weeklyHoliday2;
  final DateTime? updatedAt;

  const GeneralSettingsModel({
    this.id = 1,
    required this.overtimeRateHours,
    required this.deductionRateHours,
    required this.weeklyHoliday1,
    this.weeklyHoliday2,
    this.updatedAt,
  });

  factory GeneralSettingsModel.fromJson(Map<String, dynamic> json) {
    return GeneralSettingsModel(
      id: (json['id'] as num?)?.toInt() ?? 1,
      overtimeRateHours:
          (json['overtime_rate_hours'] as num?)?.toDouble() ?? 1.0,
      deductionRateHours:
          (json['deduction_rate_hours'] as num?)?.toDouble() ?? 1.0,
      weeklyHoliday1: (json['weekly_holiday_1'] as String?) ?? 'friday',
      weeklyHoliday2: json['weekly_holiday_2'] as String?,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toUpdateJson({String? updatedBy}) {
    return {
      'overtime_rate_hours': overtimeRateHours,
      'deduction_rate_hours': deductionRateHours,
      'weekly_holiday_1': weeklyHoliday1,
      'weekly_holiday_2': weeklyHoliday2,
      if (updatedBy != null) 'updated_by': updatedBy,
    };
  }

  GeneralSettingsModel copyWith({
    double? overtimeRateHours,
    double? deductionRateHours,
    String? weeklyHoliday1,
    String? weeklyHoliday2,
    bool clearHoliday2 = false,
    DateTime? updatedAt,
  }) {
    return GeneralSettingsModel(
      id: id,
      overtimeRateHours: overtimeRateHours ?? this.overtimeRateHours,
      deductionRateHours: deductionRateHours ?? this.deductionRateHours,
      weeklyHoliday1: weeklyHoliday1 ?? this.weeklyHoliday1,
      weeklyHoliday2: clearHoliday2
          ? null
          : (weeklyHoliday2 ?? this.weeklyHoliday2),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
