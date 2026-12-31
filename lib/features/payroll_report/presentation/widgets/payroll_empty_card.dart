import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PayrollEmptyStateCard extends StatelessWidget {
  const PayrollEmptyStateCard({
    super.key,
    required this.month,
    required this.year,
    required this.hasSearchQuery,
    required this.onResetToCurrentMonth,
    required this.onClearFilters,
  });

  final int month;
  final int year;
  final bool hasSearchQuery;
  final VoidCallback onResetToCurrentMonth;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final period = '${'payroll.months.$month'.tr()} $year';
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 36.h, horizontal: 20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 42.sp,
              color: colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 12.h),
            Text(
              hasSearchQuery
                  ? 'payroll.empty_search'.tr(namedArgs: {'period': period})
                  : 'payroll.empty_period'.tr(namedArgs: {'period': period}),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6.h),
            Text(
              'payroll.empty_period_hint'.tr(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              alignment: WrapAlignment.center,
              children: [
                if (hasSearchQuery)
                  OutlinedButton.icon(
                    onPressed: onClearFilters,
                    icon: const Icon(Icons.filter_alt_off),
                    label: Text('common.clear_filters'.tr()),
                  ),
                FilledButton.tonalIcon(
                  onPressed: onResetToCurrentMonth,
                  icon: const Icon(Icons.today),
                  label: Text('payroll.go_to_current_month'.tr()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
