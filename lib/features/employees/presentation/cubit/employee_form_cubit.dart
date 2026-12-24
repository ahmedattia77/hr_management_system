import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/employees/data/model/employee_model.dart';
import '../../../../core/errors/supabase_error_mapper.dart';
import '../../data/datasources/employees_remote_datasource.dart';
import 'employee_form_state.dart';

class EmployeeFormCubit extends Cubit<EmployeeFormState> {
  EmployeeFormCubit({
    EmployeesRemoteDataSource? remoteDataSource,
    EmployeeModel? initialEmployee,
    EmployeeFormMode? initialMode,
    DateTime? companyStartDate,
  }) : _remoteDataSource = remoteDataSource ?? EmployeesRemoteDataSource(),
       _companyStartDate = companyStartDate ?? DateTime(2008, 1, 1),
       super(
         EmployeeFormState(
           mode:
               initialMode ??
               (initialEmployee == null
                   ? EmployeeFormMode.add
                   : EmployeeFormMode.view),
           initialEmployee: initialEmployee,
         ),
       );

  final EmployeesRemoteDataSource _remoteDataSource;
  final DateTime _companyStartDate;

  void switchToEdit() {
    if (state.initialEmployee == null) return;
    emit(state.copyWith(mode: EmployeeFormMode.edit, clearError: true));
  }

  void markDirty(EmployeeModel draft) {
    if (state.mode == EmployeeFormMode.add) {
      emit(state.copyWith(hasChanges: true, clearError: true));
      return;
    }

    final base = state.initialEmployee;
    if (base == null) return;

    final changed =
        base.fullName.trim() != draft.fullName.trim() ||
        base.address.trim() != draft.address.trim() ||
        base.phone.trim() != draft.phone.trim() ||
        base.nationalId.trim() != draft.nationalId.trim() ||
        base.nationality.trim() != draft.nationality.trim() ||
        base.gender != draft.gender ||
        !_isSameDate(base.birthDate, draft.birthDate) ||
        !_isSameDate(base.contractDate, draft.contractDate) ||
        base.salary != draft.salary ||
        base.checkInTime != draft.checkInTime ||
        base.checkOutTime != draft.checkOutTime;

    emit(state.copyWith(hasChanges: changed, clearError: true));
  }

  String? validate(EmployeeModel draft) {
    if (draft.fullName.trim().length < 3) return 'validation.full_name_min';
    if (draft.address.trim().isEmpty) return 'validation.required';
    if (!RegExp(r'^\d{10,15}$').hasMatch(draft.phone.trim())) {
      return 'validation.phone_invalid';
    }
    if (!RegExp(r'^\d{14}$').hasMatch(draft.nationalId.trim())) {
      return 'validation.national_id_length';
    }
    if (draft.nationality.trim().isEmpty) return 'validation.required';

    final now = DateTime.now();
    final minBirthDate = DateTime(now.year - 20, now.month, now.day);
    if (draft.birthDate.isAfter(minBirthDate)) {
      return 'validation.birth_date_under_20';
    }

    final startOnly = DateTime(
      _companyStartDate.year,
      _companyStartDate.month,
      _companyStartDate.day,
    );
    final contractOnly = DateTime(
      draft.contractDate.year,
      draft.contractDate.month,
      draft.contractDate.day,
    );
    if (contractOnly.isBefore(startOnly)) {
      return 'validation.contract_date_invalid';
    }

    if (draft.salary <= 0 || draft.salary.isNaN || draft.salary.isInfinite) {
      return 'validation.salary_invalid';
    }

    return null;
  }

  Future<void> submit(EmployeeModel draft) async {
    if (state.isReadOnly) return;

    final validationError = validate(draft);
    if (validationError != null) {
      emit(
        state.copyWith(
          status: EmployeeFormStatus.error,
          errorKey: validationError,
        ),
      );
      return;
    }

    if (state.mode == EmployeeFormMode.edit && !state.hasChanges) {
      emit(
        state.copyWith(
          status: EmployeeFormStatus.success,
          savedEmployee: state.initialEmployee,
          clearError: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: EmployeeFormStatus.submitting, clearError: true),
    );

    try {
      final EmployeeModel result;
      if (state.mode == EmployeeFormMode.add) {
        result = await _remoteDataSource.createEmployee(draft);
      } else {
        final id = state.initialEmployee!.id!;
        result = await _remoteDataSource.updateEmployee(id, draft);
      }

      emit(
        state.copyWith(
          mode: EmployeeFormMode.view,
          status: EmployeeFormStatus.success,
          initialEmployee: result,
          savedEmployee: result,
          hasChanges: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: EmployeeFormStatus.error,
          errorKey: _extractKey(e),
        ),
      );
    }
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _extractKey(Object error) {
    final raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '');
    }
    return SupabaseErrorMapper.mapToTranslationKey(error);
  }
}
