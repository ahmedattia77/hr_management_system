import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ConfirmEmployeeActionDialog extends StatelessWidget {
  final String titleKey;
  final String messageKey;
  final String confirmKey;
  final bool isDestructive;

  const ConfirmEmployeeActionDialog({
    super.key,
    required this.titleKey,
    required this.messageKey,
    required this.confirmKey,
    this.isDestructive = false,
  });

  static Future<bool> showUpdateConfirmation(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmEmployeeActionDialog(
        titleKey: 'dialogs.confirm_update',
        messageKey: 'dialogs.confirm_update_message',
        confirmKey: 'common.confirm',
      ),
    );
    return result ?? false;
  }

  static Future<bool> showDeleteConfirmation(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmEmployeeActionDialog(
        titleKey: 'dialogs.confirm_delete',
        messageKey: 'dialogs.confirm_delete_message',
        confirmKey: 'common.delete',
        isDestructive: true,
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(titleKey.tr()),
      content: Text(messageKey.tr()),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('common.cancel'.tr()),
        ),
        FilledButton(
          style: isDestructive
              ? FilledButton.styleFrom(backgroundColor: colorScheme.error)
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmKey.tr()),
        ),
      ],
    );
  }
}
