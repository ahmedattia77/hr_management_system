import 'package:hr_management_system/features/employees/data/model/employee_model.dart';

enum EmployeesStatus { initial, loading, loaded, error }

class EmployeesState {
  final EmployeesStatus status;
  final List<EmployeeModel> employees;
  final String searchQuery;
  final String? errorKey;
  final bool isDeleting;

  const EmployeesState({
    this.status = EmployeesStatus.initial,
    this.employees = const [],
    this.searchQuery = '',
    this.errorKey,
    this.isDeleting = false,
  });

  EmployeesState copyWith({
    EmployeesStatus? status,
    List<EmployeeModel>? employees,
    String? searchQuery,
    String? errorKey,
    bool clearError = false,
    bool? isDeleting,
  }) {
    return EmployeesState(
      status: status ?? this.status,
      employees: employees ?? this.employees,
      searchQuery: searchQuery ?? this.searchQuery,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      isDeleting: isDeleting ?? this.isDeleting,
    );
  }
}
