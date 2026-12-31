import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PayrollFilterBar extends StatelessWidget {
  const PayrollFilterBar({
    super.key,
    required this.searchController,
    required this.selectedMonth,
    required this.selectedYear,
    required this.years,
    required this.onSearchChanged,
    required this.onMonthChanged,
    required this.onYearChanged,
    required this.onSearchSubmit,
    required this.onClearFilters,
  });

  final TextEditingController searchController;
  final int selectedMonth;
  final int selectedYear;
  final List<int> years;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<int> onYearChanged;
  final VoidCallback onSearchSubmit;
  final VoidCallback onClearFilters;

  Future<void> _pickMonthYear(BuildContext context) async {
    final minYear = years.isNotEmpty ? years.first : DateTime.now().year - 5;
    final maxYear = years.isNotEmpty ? years.last : DateTime.now().year + 1;

    var tempYear = selectedYear.clamp(minYear, maxYear);
    var tempMonth = selectedMonth.clamp(1, 12);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('payroll.period'.tr()),
              content: SizedBox(
                width: 320.w,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: tempYear > minYear
                              ? () => setDialogState(() => tempYear--)
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text(
                          '$tempYear',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: tempYear < maxYear
                              ? () => setDialogState(() => tempYear++)
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 12,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 2.2,
                          ),
                      itemBuilder: (context, index) {
                        final month = index + 1;
                        final isSelected = month == tempMonth;
                        return ChoiceChip(
                          label: Center(
                            child: Text(
                              'payroll.months.$month'.tr(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (_) {
                            setDialogState(() => tempMonth = month);
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text('common.cancel'.tr()),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    if (tempYear != selectedYear) {
                      onYearChanged(tempYear);
                    }
                    if (tempMonth != selectedMonth) {
                      onMonthChanged(tempMonth);
                    }
                  },
                  child: Text('common.confirm'.tr()),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final periodLabel = '${'payroll.months.$selectedMonth'.tr()} $selectedYear';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(12.w),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              onSubmitted: (_) => onSearchSubmit(),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'payroll.search_hint'.tr(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                isDense: true,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickMonthYear(context),
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(periodLabel, overflow: TextOverflow.ellipsis),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 12.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                FilledButton(
                  onPressed: onSearchSubmit,
                  child: Text('common.search'.tr()),
                ),
                IconButton(
                  tooltip: 'common.clear_filters'.tr(),
                  onPressed: onClearFilters,
                  icon: const Icon(Icons.filter_alt_off),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
