import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EmployeePersonalSection extends StatelessWidget {
  final TextEditingController fullNameController;
  final TextEditingController addressController;
  final TextEditingController phoneController;
  final TextEditingController nationalIdController;
  final TextEditingController nationalityController;
  final String gender;
  final DateTime? birthDate;
  final bool readOnly;
  final ValueChanged<String> onGenderChanged;
  final ValueChanged<DateTime> onBirthDateChanged;
  final VoidCallback onAnyChanged;

  const EmployeePersonalSection({
    super.key,
    required this.fullNameController,
    required this.addressController,
    required this.phoneController,
    required this.nationalIdController,
    required this.nationalityController,
    required this.gender,
    required this.birthDate,
    required this.readOnly,
    required this.onGenderChanged,
    required this.onBirthDateChanged,
    required this.onAnyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'employees.personal_info'.tr(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: fullNameController,
          readOnly: readOnly,
          decoration: InputDecoration(
            labelText: 'employees.full_name'.tr(),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onAnyChanged(),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (text.isEmpty) return 'validation.required'.tr();
            if (text.length < 3) return 'validation.full_name_min'.tr();
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: addressController,
          readOnly: readOnly,
          decoration: InputDecoration(
            labelText: 'employees.address'.tr(),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onAnyChanged(),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'validation.required'.tr()
              : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: phoneController,
          readOnly: readOnly,
          keyboardType: TextInputType.phone,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'employees.phone'.tr(),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onAnyChanged(),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (!RegExp(r'^\d{10,15}$').hasMatch(text)) {
              return 'validation.phone_invalid'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: nationalIdController,
          readOnly: readOnly,
          keyboardType: TextInputType.number,
          maxLength: 14,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'employees.national_id'.tr(),
            border: const OutlineInputBorder(),
            counterText: '',
          ),
          onChanged: (_) => onAnyChanged(),
          validator: (v) {
            final text = v?.trim() ?? '';
            if (!RegExp(r'^\d{14}$').hasMatch(text)) {
              return 'validation.national_id_length'.tr();
            }
            return null;
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: nationalityController,
          readOnly: readOnly,
          decoration: InputDecoration(
            labelText: 'employees.nationality'.tr(),
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) => onAnyChanged(),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'validation.required'.tr()
              : null,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: gender,
          decoration: InputDecoration(
            labelText: 'employees.gender'.tr(),
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'male', child: Text('employees.male'.tr())),
            DropdownMenuItem(
              value: 'female',
              child: Text('employees.female'.tr()),
            ),
          ],
          onChanged: readOnly
              ? null
              : (val) {
                  if (val != null) {
                    onGenderChanged(val);
                    onAnyChanged();
                  }
                },
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: readOnly
              ? null
              : () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate:
                        birthDate ??
                        DateTime(now.year - 25, now.month, now.day),
                    firstDate: DateTime(1950),
                    lastDate: now,
                  );
                  if (picked != null) {
                    onBirthDateChanged(picked);
                    onAnyChanged();
                  }
                },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'employees.birth_date'.tr(),
              border: const OutlineInputBorder(),
              suffixIcon: const Icon(Icons.calendar_today),
            ),
            child: Text(
              birthDate == null
                  ? '-'
                  : '${birthDate!.year}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}',
            ),
          ),
        ),
      ],
    );
  }
}
