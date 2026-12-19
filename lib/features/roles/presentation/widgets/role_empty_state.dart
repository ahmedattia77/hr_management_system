import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RoleEmptyState extends StatelessWidget {
  const RoleEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.shield_outlined,
            size: 48.sp,
            color: theme.colorScheme.outline,
          ),
          SizedBox(height: 12.h),
          Text('roles.no_roles_found'.tr(), style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
