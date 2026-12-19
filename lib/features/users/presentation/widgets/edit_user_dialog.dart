import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/role_option_model.dart';
import '../../data/models/system_user_model.dart';
import 'role_dropdown_field.dart';

class EditUserResult {
  const EditUserResult({
    required this.fullName,
    required this.username,
    required this.roleId,
    required this.isActive,
  });

  final String fullName;
  final String username;
  final String roleId;
  final bool isActive;
}

class EditUserDialog extends StatefulWidget {
  const EditUserDialog({super.key, required this.user, required this.roles});

  final SystemUserModel user;
  final List<RoleOptionModel> roles;

  @override
  State<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<EditUserDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late String _roleId;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName);
    _usernameController = TextEditingController(text: widget.user.username);
    _roleId = widget.user.roleId;
    _isActive = widget.user.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('users.edit_user'.tr()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'users.full_name'.tr()),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _usernameController,
              decoration: InputDecoration(labelText: 'users.username'.tr()),
            ),
            SizedBox(height: 12.h),
            RoleDropdownField(
              roles: widget.roles,
              selectedRoleId: _roleId,
              isLoading: false,
              onChanged: (v) => setState(() => _roleId = v ?? _roleId),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('users.active'.tr()),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('common.cancel'.tr()),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            EditUserResult(
              fullName: _nameController.text,
              username: _usernameController.text,
              roleId: _roleId,
              isActive: _isActive,
            ),
          ),
          child: Text('users.save'.tr()),
        ),
      ],
    );
  }
}
