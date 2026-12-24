import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EmployeeWorkSection extends StatelessWidget {
  final TextEditingController salaryController;
  final DateTime? contractDate;
  final DateTime companyStartDate;
  final String checkInTime;
  final String checkOutTime;
  final bool readOnly;
  final ValueChanged<DateTime> onContractDateChanged;
  final ValueChanged<String> onCheckInChanged;
  final ValueChanged<String> onCheckOutChanged;
  final VoidCallback onAnyChanged;

  const EmployeeWorkSection({
    super.key,
    required this.salaryController,
    required this.contractDate,
    required this.companyStartDate,
    required this.checkInTime,
    required this.checkOutTime,
    required this.readOnly,
    required this.onContractDateChanged,
    required this.onCheckInChanged,
    required this.onCheckOutChanged,
    required this.onAnyChanged,
  });

  Future<void> _pickTime(
    BuildContext context,
    String current,
    ValueChanged<String> onSelected,
  ) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: parts.length == 2 ? (int.tryParse(parts[0]) ?? 9) : 9,
      minute: parts.length == 2 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      final h = picked.hour.toString().padLeft(2, '0');
      final m = picked.minute.toString().padLeft(2, '0');
      onSelected('$h:$m');
      onAnyChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'employees.work_info'.tr(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: readOnly
              ? null
              : () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: contractDate ?? now,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(now.year + 2),
                  );
                  if (picked != null) {
                    onContractDateChanged(picked);
                    onAnyChanged();
                  }
                },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'employees.contract_date'.tr(),
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.event),
            ),
            child: Text(
              contractDate == null
                  ? '-'
                  : '${contractDate!.year}-${contractDate!.month.toString().padLeft(2, '0')}-${contractDate!.day.toString().padLeft(2, '0')}',
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: salaryController,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          decoration: InputDecoration(
            labelText: 'employees.salary'.tr(),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onAnyChanged(),
          validator: (v) {
            final parsed = double.tryParse((v ?? '').trim());
            if (parsed == null || parsed <= 0) {
              return 'validation.salary_invalid'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: readOnly
                    ? null
                    : () => _pickTime(context, checkInTime, onCheckInChanged),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'employees.check_in'.tr(),
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.access_time),
                  ),
                  child: Text(checkInTime),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: readOnly
                    ? null
                    : () => _pickTime(context, checkOutTime, onCheckOutChanged),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'employees.check_out'.tr(),
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.access_time),
                  ),
                  child: Text(checkOutTime),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
