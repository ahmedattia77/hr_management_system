import 'package:hr_management_system/features/employees/data/datasources/employees_remote_datasource.dart';
import 'package:hr_management_system/features/employees/data/model/employee_model.dart';

enum EmployeesStatus { initial, loading, loaded, error }

class EmployeesState {
  final EmployeesStatus status;
  final List<EmployeeModel> employees;
  final List<EmployeeLookupOption> attendanceEmployeeOptions;
  final bool isLoadingEmployeeOptions;
  final String searchQuery;
  final String? errorKey;
  final bool isDeleting;

  const EmployeesState({
    this.status = EmployeesStatus.initial,
    this.employees = const [],
    this.attendanceEmployeeOptions = const [],
    this.isLoadingEmployeeOptions = false,
    this.searchQuery = '',
    this.errorKey,
    this.isDeleting = false,
  });

  EmployeesState copyWith({
    EmployeesStatus? status,
    List<EmployeeModel>? employees,
    List<EmployeeLookupOption>? attendanceEmployeeOptions,
    bool? isLoadingEmployeeOptions,
    String? searchQuery,
    String? errorKey,
    bool clearError = false,
    bool? isDeleting,
  }) {
    return EmployeesState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      attendanceEmployeeOptions:
          attendanceEmployeeOptions ?? this.attendanceEmployeeOptions,
      isLoadingEmployeeOptions:
          isLoadingEmployeeOptions ?? this.isLoadingEmployeeOptions,
      searchQuery: searchQuery ?? this.searchQuery,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      isDeleting: isDeleting ?? this.isDeleting,
    );
  }
}
