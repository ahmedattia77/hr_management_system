import 'package:hr_management_system/core/errors/supabase_error_mapper.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AttendanceRemoteDataSource {
  final SupabaseClient _client;

  const AttendanceRemoteDataSource(this._client);

  static const String _selectWithDetails = '''
    id,
    employee_id,
    attendance_date,
    check_in,
    check_out,
    notes,
    created_at,
    updated_at,
    created_by,
    employees (
      full_name,
      check_in_time,
      check_out_time,
      departments (
        name
      )
    )
  ''';

  Future<AttendancePageResult> getAttendancePage({
    int page = 1,
    int pageSize = 20,
    String? search,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final trimmedSearch = search?.trim();
      final response = await _client.rpc(
        'get_attendance_page',
        params: {
          'p_page': page,
          'p_page_size': pageSize,
          'p_search': (trimmedSearch == null || trimmedSearch.isEmpty)
              ? null
              : trimmedSearch,
          'p_from_date': fromDate != null ? _formatDate(fromDate) : null,
          'p_to_date': toDate != null ? _formatDate(toDate) : null,
        },
      );

      final rows = (response as List<dynamic>)
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList();

      final totalCount = rows.isEmpty
          ? 0
          : ((rows.first['total_count'] as num?)?.toInt() ?? rows.length);

      final items = rows.map(AttendanceModel.fromRpcJson).toList();

      return AttendancePageResult(
        items: items,
        totalCount: totalCount,
        page: page,
        pageSize: pageSize,
      );
    } on PostgrestException catch (e) {
      throw Exception(
        SupabaseErrorMapper.mapToException(e, context: 'attendance'),
      );
    }
  }

  Future<List<AttendanceModel>> getAttendanceRecords({
    String? employeeId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      var query = _client.from('attendance').select(_selectWithDetails);

      if (employeeId != null && employeeId.isNotEmpty) {
        query = query.eq('employee_id', employeeId);
      }

      if (fromDate != null) {
        query = query.gte('attendance_date', _formatDate(fromDate));
      }

      if (toDate != null) {
        query = query.lte('attendance_date', _formatDate(toDate));
      }

      final response = await query
          .order('attendance_date', ascending: false)
          .order('created_at', ascending: false);

      return (response as List<dynamic>)
          .map((row) => AttendanceModel.fromJson(row as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception(
        SupabaseErrorMapper.mapToException(e, context: 'attendance'),
      );
    }
  }

  Future<AttendanceModel> createAttendance(AttendanceModel record) async {
    try {
      final userId = _client.auth.currentUser?.id;
      final payload = record.toJson()..['created_by'] = userId;

      final response = await _client
          .from('attendance')
          .insert(payload)
          .select(_selectWithDetails)
          .single();

      return AttendanceModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception(
        SupabaseErrorMapper.mapToException(e, context: 'attendance'),
      );
    }
  }

  Future<AttendanceModel> updateAttendance(AttendanceModel record) async {
    if (record.id == null || record.id!.isEmpty) {
      throw Exception('attendance_id_required');
    }

    try {
      final response = await _client
          .from('attendance')
          .update(record.toJson())
          .eq('id', record.id!)
          .select(_selectWithDetails)
          .single();

      return AttendanceModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception(
        SupabaseErrorMapper.mapToException(e, context: 'attendance'),
      );
    }
  }

  Future<void> deleteAttendance(String id) async {
    try {
      await _client.from('attendance').delete().eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception(
        SupabaseErrorMapper.mapToException(e, context: 'attendance'),
      );
    }
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
