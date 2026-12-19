import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/system_user_model.dart';

class SystemUserTile extends StatelessWidget {
  const SystemUserTile({
    super.key,
    required this.user,
    required this.roleName,
    required this.onEdit,
    required this.onDelete,
  });

  final SystemUserModel user;
  final String roleName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 10.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
      child: ListTile(
        title: Text(user.fullName),
        subtitle: Text('${user.email} • $roleName'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.circle,
              size: 10.r,
              color: user.isActive ? Colors.green : Colors.grey,
            ),
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'users.edit'.tr(),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'users.delete'.tr(),
            ),
          ],
        ),
      ),
    );
  }
}
