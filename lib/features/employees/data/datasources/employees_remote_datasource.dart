import 'package:hr_management_system/core/errors/supabase_error_mapper.dart';
import 'package:hr_management_system/features/employees/data/model/employee_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef EmployeeLookupOption = ({
  String id,
  String name,
  String? departmentName,
});

class EmployeesRemoteDataSource {
  EmployeesRemoteDataSource({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const String _table = 'employees';
  static const String _selectWithDept = '*, departments(id, name)';

  Future<List<EmployeeModel>> getEmployees({String? search}) async {
    try {
      var query = _client.from(_table).select(_selectWithDept);

      final trimmed = search?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        query = query.or(
          'full_name.ilike.%$trimmed%,phone.ilike.%$trimmed%,national_id.ilike.%$trimmed%',
        );
      }

      final response = await query.order('created_at', ascending: false);
      return (response as List)
          .map((row) => EmployeeModel.fromJson(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      throw SupabaseErrorMapper.mapToException(e);
    }
  }

  Future<List<EmployeeLookupOption>> getAttendanceEmployeeOptions({
    String? search,
  }) async {
    try {
      final rawResponse = await _client.rpc('get_attendance_employee_options');
      final rows = rawResponse as List<dynamic>;
      final trimmed = search?.trim().toLowerCase() ?? '';

      return rows
          .map((row) => Map<String, dynamic>.from(row as Map))
          .map((row) {
            final rawDept = row['department_name']?.toString().trim();
            return (
              id: row['id']?.toString() ?? '',
              name: (row['full_name'] ?? '').toString(),
              departmentName: (rawDept == null || rawDept.isEmpty)
                  ? null
                  : rawDept,
            );
          })
          .where((item) => item.id.isNotEmpty)
          .where((item) {
            if (trimmed.isEmpty) return true;
            return item.name.toLowerCase().contains(trimmed) ||
                (item.departmentName?.toLowerCase().contains(trimmed) ??
                    false) ||
                item.id.toLowerCase().contains(trimmed);
          })
          .toList();
    } catch (e) {
      throw SupabaseErrorMapper.mapToException(e);
    }
  }

  Future<EmployeeModel> getEmployeeById(String id) async {
    try {
      final response = await _client
          .from(_table)
          .select(_selectWithDept)
          .eq('id', id)
          .single();
      return EmployeeModel.fromJson(Map<String, dynamic>.from(response));
    } catch (e) {
      throw SupabaseErrorMapper.mapToException(e);
    }
  }

  Future<EmployeeModel> createEmployee(EmployeeModel employee) async {
    try {
      final response = await _client
          .from(_table)
          .insert(employee.toJson())
          .select(_selectWithDept)
          .single();
      return EmployeeModel.fromJson(Map<String, dynamic>.from(response));
    } catch (e) {
      throw SupabaseErrorMapper.mapToException(e);
    }
  }

  Future<EmployeeModel> updateEmployee(
    String id,
    EmployeeModel employee,
  ) async {
    try {
      final response = await _client
          .from(_table)
          .update(employee.toJson())
          .eq('id', id)
          .select(_selectWithDept)
          .single();
      return EmployeeModel.fromJson(Map<String, dynamic>.from(response));
    } catch (e) {
      throw SupabaseErrorMapper.mapToException(e);
    }
  }

  Future<void> deleteEmployee(String id) async {
    try {
      await _client.from(_table).delete().eq('id', id);
    } catch (e) {
      throw SupabaseErrorMapper.mapToException(e);
    }
  }
}
