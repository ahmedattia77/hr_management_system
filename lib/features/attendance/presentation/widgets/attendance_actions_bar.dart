import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendanceActionsBar extends StatelessWidget {
  const AttendanceActionsBar({
    super.key,
    required this.canCreate,
    required this.canExport,
    required this.isBusy,
    required this.onAdd,
    required this.onImportExcel,
    required this.onExportExcel,
  });

  final bool canCreate;
  final bool canExport;
  final bool isBusy;
  final VoidCallback onAdd;
  final VoidCallback onImportExcel;
  final VoidCallback onExportExcel;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        if (canCreate)
          if (canCreate)
            OutlinedButton.icon(
              onPressed: isBusy ? null : onImportExcel,
              icon: const Icon(Icons.file_upload_outlined),
              label: Text('attendance.import_excel'.tr()),
            ),
        if (canExport)
          OutlinedButton.icon(
            onPressed: isBusy ? null : onExportExcel,
            icon: const Icon(Icons.file_download_outlined),
            label: Text('attendance.export_excel'.tr()),
          ),
      ],
    );
  }
}
