import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendancePaginationBar extends StatelessWidget {
  const AttendancePaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.pageSize,
    required this.isDisabled,
    required this.onPageSelected,
  });

  final int currentPage;
  final int totalPages;
  final int totalCount;
  final int pageSize;
  final bool isDisabled;
  final ValueChanged<int> onPageSelected;

  List<int> _visiblePages() {
    if (totalPages <= 7) {
      return List.generate(totalPages, (index) => index + 1);
    }

    final pages = <int>{1, totalPages};
    for (var i = currentPage - 1; i <= currentPage + 1; i++) {
      if (i > 1 && i < totalPages) pages.add(i);
    }
    return pages.toList()..sort();
  }

  @override
  Widget build(BuildContext context) {
    if (totalCount == 0) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final visible = _visiblePages();
    final startItem = ((currentPage - 1) * pageSize) + 1;
    final endItem = (currentPage * pageSize).clamp(0, totalCount);

    return Column(
      children: [
        Text(
          'attendance.pagination_summary'.tr(
            namedArgs: {
              'start': startItem.toString(),
              'end': endItem.toString(),
              'total': totalCount.toString(),
            },
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (totalPages > 1) ...[
          SizedBox(height: 8.h),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              IconButton(
                onPressed: isDisabled || currentPage <= 1
                    ? null
                    : () => onPageSelected(currentPage - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0 && visible[i] - visible[i - 1] > 1)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: const Text('...'),
                  ),
                Builder(
                  builder: (context) {
                    final page = visible[i];
                    final isSelected = page == currentPage;
                    return SizedBox(
                      width: 38.w,
                      height: 36.h,
                      child: isSelected
                          ? FilledButton(
                              style: FilledButton.styleFrom(
                                padding: EdgeInsets.zero,
                              ),
                              onPressed: isDisabled
                                  ? null
                                  : () => onPageSelected(page),
                              child: Text('$page'),
                            )
                          : OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                foregroundColor: colorScheme.onSurface,
                              ),
                              onPressed: isDisabled
                                  ? null
                                  : () => onPageSelected(page),
                              child: Text('$page'),
                            ),
                    );
                  },
                ),
              ],
              IconButton(
                onPressed: isDisabled || currentPage >= totalPages
                    ? null
                    : () => onPageSelected(currentPage + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
