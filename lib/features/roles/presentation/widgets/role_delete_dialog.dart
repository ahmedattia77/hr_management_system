import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

Future<bool> showRoleDeleteDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('common.confirm_delete_title'.tr()),
      content: Text('common.confirm_delete_message'.tr()),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text('common.cancel'.tr()),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text('common.confirm'.tr()),
        ),
      ],
    ),
  );

  return result ?? false;
}
