import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/payroll_report/data/repo/payroll_repository_impl.dart';
import 'package:hr_management_system/features/payroll_report/presentation/cubit/payroll_state.dart';

class PayrollCubit extends Cubit<PayrollState> {
  PayrollCubit(this._repository) : super(const PayrollInitial());

  final PayrollRepositoryImpl _repository;

  static const int defaultPageSize = 10;

  int _month = DateTime.now().month;
  int _year = DateTime.now().year;
  String _searchQuery = '';
  int _currentPage = 1;
  int _pageSize = defaultPageSize;

  int get month => _month;
  int get year => _year;
  String get searchQuery => _searchQuery;
  int get currentPage => _currentPage;
  int get pageSize => _pageSize;

  Future<void> loadReport({
    int? month,
    int? year,
    String? searchQuery,
    int page = 1,
    int pageSize = defaultPageSize,
    bool showFullLoading = true,
  }) async {
    _month = month ?? _month;
    _year = year ?? _year;
    _searchQuery = searchQuery ?? _searchQuery;
    _currentPage = page < 1 ? 1 : page;
    _pageSize = pageSize < 1 ? defaultPageSize : pageSize;

    final currentState = state;
    if (showFullLoading || currentState is! PayrollLoaded) {
      emit(const PayrollLoading());
    } else {
      emit(currentState.copyWith(isPageLoading: true));
    }

    try {
      final result = await _repository.getPayrollReportPage(
        month: _month,
        year: _year,
        searchQuery: _searchQuery,
        page: _currentPage,
        pageSize: _pageSize,
      );

      emit(
        PayrollLoaded(
          items: result.items,
          month: _month,
          year: _year,
          searchQuery: _searchQuery,
          currentPage: result.page,
          pageSize: result.pageSize,
          totalCount: result.totalCount,
          hasAttendanceData: result.hasAttendanceData,
          isPageLoading: false,
        ),
      );
    } catch (e) {
      final isSamePeriod =
          currentState is PayrollLoaded &&
          currentState.month == _month &&
          currentState.year == _year;

      emit(
        PayrollError(
          message: e.toString(),
          previousLoaded: isSamePeriod
              ? currentState.copyWith(isPageLoading: false)
              : null,
        ),
      );
    }
  }

  Future<void> applyFilters({
    required int month,
    required int year,
    required String searchQuery,
  }) {
    return loadReport(
      month: month,
      year: year,
      searchQuery: searchQuery,
      page: 1,
      pageSize: _pageSize,
      showFullLoading: false,
    );
  }

  Future<void> goToPage(int page) {
    if (page < 1) return Future.value();
    return loadReport(
      month: _month,
      year: _year,
      searchQuery: _searchQuery,
      page: page,
      pageSize: _pageSize,
      showFullLoading: false,
    );
  }

  Future<void> refresh() {
    return loadReport(
      month: _month,
      year: _year,
      searchQuery: _searchQuery,
      page: _currentPage,
      pageSize: _pageSize,
      showFullLoading: false,
    );
  }
}
