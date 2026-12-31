import 'package:hr_management_system/features/payroll_report/data/model/payroll_report_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PayrollRepositoryImpl {
  PayrollRepositoryImpl(this._client);

  final SupabaseClient _client;

  Future<PayrollReportPageResult> getPayrollReportPage({
    required int month,
    required int year,
    String? searchQuery,
    int page = 1,
    int pageSize = 10,
  }) async {
    final trimmedSearch = searchQuery?.trim();

    final response = await _client.rpc(
      'get_payroll_report_page',
      params: {
        'p_month': month,
        'p_year': year,
        'p_search': (trimmedSearch == null || trimmedSearch.isEmpty)
            ? null
            : trimmedSearch,
        'p_page': page,
        'p_page_size': pageSize,
      },
    );

    final rows = (response as List<dynamic>? ?? const [])
        .map(
          (row) => PayrollReportModel.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .toList();

    final firstRow = (response as List<dynamic>? ?? const []).isNotEmpty
        ? Map<String, dynamic>.from((response as List<dynamic>).first as Map)
        : const <String, dynamic>{};

    final totalCount = _toInt(firstRow['total_count']);
    final hasAttendanceData = rows.any((item) => item.hasAttendanceData);

    return PayrollReportPageResult(
      items: rows,
      totalCount: totalCount,
      page: page,
      pageSize: pageSize,
      hasAttendanceData: hasAttendanceData,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
