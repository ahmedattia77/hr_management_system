import 'package:hr_management_system/features/employees/data/model/employee_model.dart';

enum EmployeeFormMode { add, view, edit }

enum EmployeeFormStatus { idle, submitting, success, error }

class EmployeeFormState {
  final EmployeeFormMode mode;
  final EmployeeFormStatus status;
  final EmployeeModel? initialEmployee;
  final bool hasChanges;
  final String? errorKey;
  final EmployeeModel? savedEmployee;

  const EmployeeFormState({
    required this.mode,
    this.status = EmployeeFormStatus.idle,
    this.initialEmployee,
    this.hasChanges = false,
    this.errorKey,
    this.savedEmployee,
  });

  bool get isReadOnly => mode == EmployeeFormMode.view;

  EmployeeFormState copyWith({
    EmployeeFormMode? mode,
    EmployeeFormStatus? status,
    EmployeeModel? initialEmployee,
    bool? hasChanges,
    String? errorKey,
    bool clearError = false,
    EmployeeModel? savedEmployee,
  }) {
    return EmployeeFormState(
      mode: mode ?? this.mode,
      status: status ?? this.status,
      initialEmployee: initialEmployee ?? this.initialEmployee,
      hasChanges: hasChanges ?? this.hasChanges,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      savedEmployee: savedEmployee ?? this.savedEmployee,
    );
  }
}
