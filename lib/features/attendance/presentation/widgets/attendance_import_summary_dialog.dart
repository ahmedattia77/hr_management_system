import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef AttendanceImportError = ({int rowNumber, String reason});

class AttendanceImportSummaryDialog extends StatelessWidget {
  const AttendanceImportSummaryDialog({
    super.key,
    required this.successCount,
    required this.errors,
  });

  final int successCount;
  final List<AttendanceImportError> errors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final failedCount = errors.length;

    return AlertDialog(
      title: Text('attendance.import_summary_title'.tr()),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryChip(
                      label: 'attendance.imported_success'.tr(),
                      value: successCount.toString(),
                      color: Colors.green,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: _SummaryChip(
                      label: 'attendance.imported_failed'.tr(),
                      value: failedCount.toString(),
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ),
              if (errors.isNotEmpty) ...[
                SizedBox(height: 14.h),
                Text(
                  'attendance.import_errors'.tr(),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                ...errors.map(
                  (err) => Padding(
                    padding: EdgeInsets.only(bottom: 6.h),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        color: theme.colorScheme.errorContainer.withValues(
                          alpha: 0.35,
                        ),
                      ),
                      child: Text(
                        '${'attendance.row'.tr()} ${err.rowNumber}: ${err.reason}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('common.ok'.tr()),
        ),
      ],
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        color: color.withValues(alpha: 0.08),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
