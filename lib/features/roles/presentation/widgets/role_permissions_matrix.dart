import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/roles/presentation/models/permission_row_item.dart';
import 'package:hr_management_system/features/roles/presentation/widgets/header_cell.dart';
import 'package:hr_management_system/features/roles/presentation/widgets/permission_check_box.dart';

class RolePermissionsMatrix extends StatelessWidget {
  const RolePermissionsMatrix({
    super.key,
    required this.rows,
    required this.isEnabled,
    required this.areAllSelected,
    required this.onToggleAll,
    required this.onRowChanged,
  });

  final List<PermissionRowItem> rows;
  final bool isEnabled;
  final bool areAllSelected;
  final VoidCallback onToggleAll;
  final VoidCallback onRowChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'roles.permissions'.tr(),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(flex: 4, child: const SizedBox.shrink()),
            HeaderCell(label: 'common.delete'.tr()),
            HeaderCell(label: 'common.edit'.tr()),
            HeaderCell(label: 'common.add'.tr()),
            HeaderCell(label: 'common.view'.tr()),
          ],
        ),
        const Divider(),
        ...List.generate(rows.length, (index) {
          final row = rows[index];
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    row.titleKey.tr(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                PermCheckbox(
                  value: row.canDelete,
                  onChanged: !isEnabled
                      ? null
                      : (v) {
                          row.canDelete = v ?? false;
                          onRowChanged();
                        },
                ),
                PermCheckbox(
                  value: row.canEdit,
                  onChanged: !isEnabled
                      ? null
                      : (v) {
                          row.canEdit = v ?? false;
                          onRowChanged();
                        },
                ),
                PermCheckbox(
                  value: row.canAdd,
                  onChanged: !isEnabled
                      ? null
                      : (v) {
                          row.canAdd = v ?? false;
                          onRowChanged();
                        },
                ),
                PermCheckbox(
                  value: row.canView,
                  onChanged: !isEnabled
                      ? null
                      : (v) {
                          row.canView = v ?? false;
                          onRowChanged();
                        },
                ),
              ],
            ),
          );
        }),
        SizedBox(height: 16.h),
        OutlinedButton.icon(
          onPressed: !isEnabled ? null : onToggleAll,
          icon: Icon(
            areAllSelected ? Icons.check_box : Icons.check_box_outline_blank,
          ),
          label: Text('roles.all_permissions'.tr()),
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
        ),
      ],
    );
  }
}
