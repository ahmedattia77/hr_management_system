import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/employees/presentation/cubit/employees_state.dart';
import '../../../../core/errors/supabase_error_mapper.dart';
import '../../data/datasources/employees_remote_datasource.dart';

class EmployeesCubit extends Cubit<EmployeesState> {
  EmployeesCubit({EmployeesRemoteDataSource? remoteDataSource})
    : _remoteDataSource = remoteDataSource ?? EmployeesRemoteDataSource(),
      super(const EmployeesState());

  final EmployeesRemoteDataSource _remoteDataSource;

  Future<void> loadEmployees({String? search}) async {
    final query = search ?? state.searchQuery;
    emit(
      state.copyWith(
        status: EmployeesStatus.loading,
        searchQuery: query,
        clearError: true,
      ),
    );

    try {
      final list = await _remoteDataSource.getEmployees(search: query);
      emit(state.copyWith(status: EmployeesStatus.loaded, employees: list));
    } catch (e) {
      emit(
        state.copyWith(status: EmployeesStatus.error, errorKey: _extractKey(e)),
      );
    }
  }

  Future<List<EmployeeLookupOption>> loadAttendanceEmployeeOptions({
    String? search,
    bool forceRefresh = false,
  }) async {
    final hasCache = state.attendanceEmployeeOptions.isNotEmpty;
    final trimmed = search?.trim() ?? '';

    if (hasCache && !forceRefresh && trimmed.isEmpty) {
      return state.attendanceEmployeeOptions;
    }

    emit(state.copyWith(isLoadingEmployeeOptions: true));
    try {
      final options = await _remoteDataSource.getAttendanceEmployeeOptions(
        search: trimmed.isEmpty ? null : trimmed,
      );

      emit(
        state.copyWith(
          attendanceEmployeeOptions: trimmed.isEmpty
              ? options
              : state.attendanceEmployeeOptions,
          isLoadingEmployeeOptions: false,
        ),
      );
      return options;
    } catch (_) {
      emit(state.copyWith(isLoadingEmployeeOptions: false));
      return state.attendanceEmployeeOptions;
    }
  }

  Future<void> deleteEmployee(String id) async {
    emit(state.copyWith(isDeleting: true, clearError: true));
    try {
      await _remoteDataSource.deleteEmployee(id);
      final updated = state.employees.where((e) => e.id != id).toList();
      emit(
        state.copyWith(
          status: EmployeesStatus.loaded,
          employees: updated,
          isDeleting: false,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isDeleting: false, errorKey: _extractKey(e)));
    }
  }

  String _extractKey(Object error) {
    final raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '');
    }
    return SupabaseErrorMapper.mapToTranslationKey(error);
  }
}
