import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';
import '../../data/datasources/attendance_remote_datasource.dart';
import 'attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  final AttendanceRemoteDataSource _dataSource;

  AttendanceCubit(this._dataSource) : super(const AttendanceInitial());

  static const int defaultPageSize = 20;

  Future<void> loadAttendance({
    int page = 1,
    int pageSize = defaultPageSize,
    String? searchQuery,
    DateTime? fromDate,
    DateTime? toDate,
    bool showFullLoading = true,
  }) async {
    final current = state;
    final effectiveSearch =
        searchQuery ?? (current is AttendanceLoaded ? current.searchQuery : '');
    final effectiveFrom =
        fromDate ?? (current is AttendanceLoaded ? current.fromDate : null);
    final effectiveTo =
        toDate ?? (current is AttendanceLoaded ? current.toDate : null);

    if (showFullLoading || current is! AttendanceLoaded) {
      emit(const AttendanceLoading());
    } else {
      emit(current.copyWith(isPageLoading: true));
    }

    try {
      final result = await _dataSource.getAttendancePage(
        page: page,
        pageSize: pageSize,
        search: effectiveSearch,
        fromDate: effectiveFrom,
        toDate: effectiveTo,
      );

      emit(
        AttendanceLoaded(
          records: result.items,
          currentPage: result.page,
          pageSize: result.pageSize,
          totalCount: result.totalCount,
          searchQuery: effectiveSearch,
          fromDate: effectiveFrom,
          toDate: effectiveTo,
        ),
      );
    } catch (e) {
      emit(AttendanceError(_extractErrorMessage(e)));
    }
  }

  Future<void> goToPage(int page) async {
    final current = state;
    if (current is! AttendanceLoaded) return;
    if (current.isPageLoading || current.isSubmitting) return;
    if (page < 1 || page > current.totalPages) return;

    await loadAttendance(
      page: page,
      pageSize: current.pageSize,
      searchQuery: current.searchQuery,
      fromDate: current.fromDate,
      toDate: current.toDate,
      showFullLoading: false,
    );
  }

  Future<void> applyFilters({
    String? searchQuery,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
  }) async {
    final current = state;
    final nextSearch =
        searchQuery ?? (current is AttendanceLoaded ? current.searchQuery : '');
    final nextFrom = clearFromDate
        ? null
        : (fromDate ?? (current is AttendanceLoaded ? current.fromDate : null));
    final nextTo = clearToDate
        ? null
        : (toDate ?? (current is AttendanceLoaded ? current.toDate : null));

    await loadAttendance(
      page: 1,
      pageSize: current is AttendanceLoaded
          ? current.pageSize
          : defaultPageSize,
      searchQuery: nextSearch,
      fromDate: nextFrom,
      toDate: nextTo,
      showFullLoading: true,
    );
  }

  Future<bool> addAttendance(AttendanceModel record) async {
    final currentState = state;
    if (currentState is AttendanceLoaded) {
      emit(currentState.copyWith(isSubmitting: true));
    } else {
      emit(const AttendanceLoading());
    }

    try {
      await _dataSource.createAttendance(record);
      if (currentState is AttendanceLoaded) {
        await loadAttendance(
          page: 1,
          pageSize: currentState.pageSize,
          searchQuery: currentState.searchQuery,
          fromDate: currentState.fromDate,
          toDate: currentState.toDate,
          showFullLoading: false,
        );
      } else {
        await loadAttendance(page: 1);
      }
      return true;
    } catch (e) {
      if (currentState is AttendanceLoaded) {
        emit(currentState.copyWith(isSubmitting: false));
      }
      emit(AttendanceError(_extractErrorMessage(e)));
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
        final updatedList = currentState.records.map((item) {
          if (item.id != updated.id) return item;
          return updated.copyWith(
            employeeName: updated.employeeName ?? item.employeeName,
            departmentName: updated.departmentName ?? item.departmentName,
          );
        }).toList();
        emit(currentState.copyWith(records: updatedList, isSubmitting: false));
      }
      return true;
    } catch (e) {
      if (currentState is AttendanceLoaded) {
        emit(currentState.copyWith(isSubmitting: false));
      }
      emit(AttendanceError(_extractErrorMessage(e)));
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
        final remaining = currentState.records
            .where((item) => item.id != id)
            .toList();
        final nextTotal = (currentState.totalCount - 1).clamp(0, 1 << 30);
        final nextTotalPages = nextTotal == 0
            ? 1
            : (nextTotal / currentState.pageSize).ceil();
        final targetPage = currentState.currentPage > nextTotalPages
            ? nextTotalPages
            : currentState.currentPage;

        if (remaining.isEmpty && nextTotal > 0) {
          await loadAttendance(
            page: targetPage,
            pageSize: currentState.pageSize,
            searchQuery: currentState.searchQuery,
            fromDate: currentState.fromDate,
            toDate: currentState.toDate,
            showFullLoading: false,
          );
        } else {
          emit(
            currentState.copyWith(
              records: remaining,
              totalCount: nextTotal,
              currentPage: targetPage,
              isSubmitting: false,
            ),
          );
        }
      }
      return true;
    } catch (e) {
      if (currentState is AttendanceLoaded) {
        emit(currentState.copyWith(isSubmitting: false));
      }
      emit(AttendanceError(_extractErrorMessage(e)));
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
