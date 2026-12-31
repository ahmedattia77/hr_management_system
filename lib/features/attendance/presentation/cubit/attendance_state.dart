import 'package:hr_management_system/features/attendance/data/model/attendance_model.dart';

sealed class AttendanceState {
  const AttendanceState();
}

final class AttendanceInitial extends AttendanceState {
  const AttendanceInitial();
}

final class AttendanceLoading extends AttendanceState {
  const AttendanceLoading();
}

final class AttendanceLoaded extends AttendanceState {
  final List<AttendanceModel> records;
  final int currentPage;
  final int pageSize;
  final int totalCount;
  final String searchQuery;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool isSubmitting;
  final bool isPageLoading;

  const AttendanceLoaded({
    required this.records,
    this.currentPage = 1,
    this.pageSize = 20,
    this.totalCount = 0,
    this.searchQuery = '',
    this.fromDate,
    this.toDate,
    this.isSubmitting = false,
    this.isPageLoading = false,
  });

  int get totalPages => totalCount == 0 ? 1 : (totalCount / pageSize).ceil();

  bool get hasNextPage => currentPage < totalPages;
  bool get hasPreviousPage => currentPage > 1;

  AttendanceLoaded copyWith({
    List<AttendanceModel>? records,
    int? currentPage,
    int? pageSize,
    int? totalCount,
    String? searchQuery,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    bool? isSubmitting,
    bool? isPageLoading,
  }) {
    return AttendanceLoaded(
      records: records ?? this.records,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalCount: totalCount ?? this.totalCount,
      searchQuery: searchQuery ?? this.searchQuery,
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isPageLoading: isPageLoading ?? this.isPageLoading,
    );
  }
}

final class AttendanceError extends AttendanceState {
  final String message;

  const AttendanceError(this.message);
}
