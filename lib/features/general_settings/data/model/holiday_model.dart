enum HolidayType {
  official('official'),
  unofficial('unofficial');

  final String value;
  const HolidayType(this.value);

  static HolidayType fromValue(String? raw) {
    if (raw == 'unofficial') return HolidayType.unofficial;
    return HolidayType.official;
  }
}

class HolidayModel {
  final String id;
  final String name;
  final DateTime holidayDate;
  final HolidayType holidayType;

  const HolidayModel({
    required this.id,
    required this.name,
    required this.holidayDate,
    required this.holidayType,
  });

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    return HolidayModel(
      id: json['id'].toString(),
      name: (json['name'] as String?) ?? '',
      holidayDate: DateTime.parse(json['holiday_date'].toString()),
      holidayType: HolidayType.fromValue(json['holiday_type'] as String?),
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'name': name.trim(),
      'holiday_date': _formatDate(holidayDate),
      'holiday_type': holidayType.value,
    };
  }

  Map<String, dynamic> toUpdateJson() => toInsertJson();

  static String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
