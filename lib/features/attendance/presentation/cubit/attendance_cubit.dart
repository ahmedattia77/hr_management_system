import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';
import '../../data/datasources/attendance_remote_datasource.dart';
import 'attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  final AttendanceRemoteDataSource _dataSource;

  AttendanceCubit(this._dataSource) : super(const AttendanceInitial());

  Future<void> loadAttendance({
    String? employeeId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    emit(const AttendanceLoading());
    try {
      final records = await _dataSource.getAttendanceRecords(
        employeeId: employeeId,
        fromDate: fromDate,
        toDate: toDate,
      );
      emit(
        AttendanceLoaded(
          records: records,
          selectedEmployeeId: employeeId,
          fromDate: fromDate,
          toDate: toDate,
        ),
      );
    } catch (e) {
      emit(AttendanceError(_extractErrorMessage(e)));
    }
  }

  Future<bool> addAttendance(AttendanceModel record) async {
    final currentState = state;
    if (currentState is AttendanceLoaded) {
      emit(currentState.copyWith(isSubmitting: true));
    } else {
      emit(const AttendanceLoading());
    }

    try {
      final created = await _dataSource.createAttendance(record);
      if (currentState is AttendanceLoaded) {
        final updatedList = [created, ...currentState.records];
        emit(currentState.copyWith(records: updatedList, isSubmitting: false));
      } else {
        emit(AttendanceLoaded(records: [created]));
      }
      return true;
    } catch (e) {
      emit(AttendanceError(_extractErrorMessage(e)));
      if (currentState is AttendanceLoaded) {
        emit(currentState.copyWith(isSubmitting: false));
      }
      return false;
    }
  }

  Future<bool> updateAttendance(AttendanceModel record) async {
    final currentState = state;
    if (currentState is AttendanceLoaded) {
      emit(currentState.copyWith(isSubmitting: true));
    } else {
      emit(const AttendanceLoading());
    }

    try {
      final updated = await _dataSource.updateAttendance(record);
      if (currentState is AttendanceLoaded) {
        final updatedList = currentState.records
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
        emit(currentState.copyWith(records: updatedList, isSubmitting: false));
      } else {
        emit(AttendanceLoaded(records: [updated]));
      }
      return true;
    } catch (e) {
      emit(AttendanceError(_extractErrorMessage(e)));
      if (currentState is AttendanceLoaded) {
        emit(currentState.copyWith(isSubmitting: false));
      }
      return false;
    }
  }

  Future<bool> deleteAttendance(String id) async {
    final currentState = state;
    if (currentState is AttendanceLoaded) {
      emit(currentState.copyWith(isSubmitting: true));
    } else {
      emit(const AttendanceLoading());
    }

    try {
      await _dataSource.deleteAttendance(id);
      if (currentState is AttendanceLoaded) {
        final updatedList = currentState.records
            .where((item) => item.id != id)
            .toList();
        emit(currentState.copyWith(records: updatedList, isSubmitting: false));
      }
      return true;
    } catch (e) {
      emit(AttendanceError(_extractErrorMessage(e)));
      if (currentState is AttendanceLoaded) {
        emit(currentState.copyWith(isSubmitting: false));
      }
      return false;
    }
  }

  String _extractErrorMessage(Object error) {
    final raw = error.toString();
    return raw.startsWith('Exception: ')
        ? raw.replaceFirst('Exception: ', '')
        : raw;
  }
}
