import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/roles/domain/entities/role_entity.dart';

class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.role,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final RoleEntity role;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        onTap: onTap, // فتح تفاصيل/تعديل الصلاحيات عند الضغط على الكارت
        leading: CircleAvatar(
          radius: 20.r,
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(
            Icons.verified_user_outlined,
            size: 20.sp,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
        title: Text(
          role.name,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'common.edit'.tr(),
              icon: Icon(Icons.edit_outlined, size: 20.sp),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'common.delete'.tr(),
              icon: Icon(
                Icons.delete_outline,
                size: 20.sp,
                color: theme.colorScheme.error,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
