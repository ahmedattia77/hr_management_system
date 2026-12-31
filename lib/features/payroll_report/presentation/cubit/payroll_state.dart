import 'package:hr_management_system/features/payroll_report/data/model/payroll_report_model.dart';

sealed class PayrollState {
  const PayrollState();
}

final class PayrollInitial extends PayrollState {
  const PayrollInitial();
}

final class PayrollLoading extends PayrollState {
  const PayrollLoading();
}

final class PayrollLoaded extends PayrollState {
  const PayrollLoaded({
    required this.items,
    required this.month,
    required this.year,
    required this.searchQuery,
    required this.currentPage,
    required this.pageSize,
    required this.totalCount,
    required this.hasAttendanceData,
    this.isPageLoading = false,
  });

  final List<PayrollReportModel> items;
  final int month;
  final int year;
  final String searchQuery;
  final int currentPage;
  final int pageSize;
  final int totalCount;
  final bool hasAttendanceData;
  final bool isPageLoading;

  int get totalPages {
    if (totalCount <= 0) return 1;
    return (totalCount / pageSize).ceil();
  }

  PayrollLoaded copyWith({
    List<PayrollReportModel>? items,
    int? month,
    int? year,
    String? searchQuery,
    int? currentPage,
    int? pageSize,
    int? totalCount,
    bool? hasAttendanceData,
    bool? isPageLoading,
  }) {
    return PayrollLoaded(
      items: items ?? this.items,
      month: month ?? this.month,
      year: year ?? this.year,
      searchQuery: searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      pageSize: pageSize ?? this.pageSize,
      totalCount: totalCount ?? this.totalCount,
      hasAttendanceData: hasAttendanceData ?? this.hasAttendanceData,
      isPageLoading: isPageLoading ?? this.isPageLoading,
    );
  }
}

final class PayrollError extends PayrollState {
  const PayrollError({required this.message, this.previousLoaded});

  final String message;
  final PayrollLoaded? previousLoaded;
}
