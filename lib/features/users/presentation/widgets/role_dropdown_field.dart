import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/role_option_model.dart';

class RoleDropdownField extends StatelessWidget {
  const RoleDropdownField({
    super.key,
    required this.roles,
    required this.selectedRoleId,
    required this.isLoading,
    required this.onChanged,
    this.validator,
    this.onRetry,
  });

  final List<RoleOptionModel> roles;
  final String? selectedRoleId;
  final bool isLoading;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading && roles.isEmpty) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: 'users.roles'.tr(),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 18.r,
              height: 18.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12.w),
            Text('users.roles_hint'.tr()),
          ],
        ),
      );
    }

    return DropdownButtonFormField<String>(
      value: roles.any((r) => r.id == selectedRoleId) ? selectedRoleId : null,
      decoration: InputDecoration(
        labelText: 'users.roles'.tr(),
        hintText: 'users.roles_hint'.tr(),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
        suffixIcon: onRetry != null && roles.isEmpty
            ? IconButton(onPressed: onRetry, icon: const Icon(Icons.refresh))
            : null,
      ),
      items: roles
          .map(
            (role) => DropdownMenuItem<String>(
              value: role.id,
              child: Text(role.name),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: validator,
    );
  }
}
