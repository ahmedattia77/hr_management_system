import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/features/employees/data/model/employee_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../cubit/employee_form_cubit.dart';
import '../cubit/employee_form_state.dart';
import '../widgets/confirm_employee_save_dialog.dart';
import '../widgets/employee_personal_section.dart';
import '../widgets/employee_work_section.dart';

class _DepartmentOption {
  final String id;
  final String name;

  const _DepartmentOption({required this.id, required this.name});
}

class EmployeeFormPage extends StatefulWidget {
  final EmployeeModel? employee;
  final EmployeeFormMode initialMode;
  final DateTime companyStartDate;
  final bool canEdit;

  EmployeeFormPage({
    super.key,
    this.employee,
    EmployeeFormMode? initialMode,
    DateTime? companyStartDate,
    this.canEdit = true,
  }) : initialMode =
           initialMode ??
           (employee == null ? EmployeeFormMode.add : EmployeeFormMode.view),
       companyStartDate = companyStartDate ?? DateTime(2008, 1, 1);

  @override
  State<EmployeeFormPage> createState() => _EmployeeFormPageState();
}

class _EmployeeFormPageState extends State<EmployeeFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _nationalIdController;
  late final TextEditingController _nationalityController;
  late final TextEditingController _salaryController;

  late String _gender;
  DateTime? _birthDate;
  DateTime? _contractDate;
  late String _checkInTime;
  late String _checkOutTime;

  String? _selectedDepartmentId;
  String? _selectedDepartmentName;
  List<_DepartmentOption> _departments = const [];
  bool _loadingDepartments = true;
  String? _departmentsError;
  BuildContext? _formCubitContext;

  @override
  void initState() {
    super.initState();
    final e = widget.employee;
    _fullNameController = TextEditingController(text: e?.fullName ?? '');
    _addressController = TextEditingController(text: e?.address ?? '');
    _phoneController = TextEditingController(text: e?.phone ?? '');
    _nationalIdController = TextEditingController(text: e?.nationalId ?? '');
    _nationalityController = TextEditingController(text: e?.nationality ?? '');
    _salaryController = TextEditingController(
      text: e != null ? e.salary.toString() : '',
    );

    _gender = e?.gender ?? 'male';
    _birthDate = e?.birthDate;
    _contractDate = e?.contractDate ?? widget.companyStartDate;
    _checkInTime = e?.checkInTime ?? '09:00';
    _checkOutTime = e?.checkOutTime ?? '17:00';

    _selectedDepartmentId = (e?.departmentId.isNotEmpty ?? false)
        ? e!.departmentId
        : null;
    _selectedDepartmentName = e?.departmentName;

    _loadDepartments();
  }

  Future<void> _loadDepartments() async {
    setState(() {
      _loadingDepartments = true;
      _departmentsError = null;
    });

    try {
      final rows = await Supabase.instance.client
          .from('departments')
          .select('id, name')
          .eq('is_active', true)
          .order('name');

      final items = (rows as List)
          .map(
            (row) => _DepartmentOption(
              id: row['id'].toString(),
              name: row['name']?.toString() ?? '',
            ),
          )
          .toList();

      if (!mounted) return;
      setState(() {
        _departments = items;
        if (_selectedDepartmentId != null &&
            !items.any((d) => d.id == _selectedDepartmentId)) {
          _selectedDepartmentId = null;
        }
        _loadingDepartments = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _departmentsError = e.toString();
        _loadingDepartments = false;
      });
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _nationalIdController.dispose();
    _nationalityController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  EmployeeModel _buildDraft() {
    return EmployeeModel(
      id: widget.employee?.id,
      fullName: _fullNameController.text,
      departmentId:
          _selectedDepartmentId ?? widget.employee?.departmentId ?? '',
      departmentName:
          _selectedDepartmentName ?? widget.employee?.departmentName,
      address: _addressController.text,
      phone: _phoneController.text,
      birthDate: _birthDate ?? DateTime.now(),
      gender: _gender,
      nationalId: _nationalIdController.text,
      nationality: _nationalityController.text,
      contractDate: _contractDate ?? widget.companyStartDate,
      salary: double.tryParse(_salaryController.text.trim()) ?? 0,
      checkInTime: _checkInTime,
      checkOutTime: _checkOutTime,
    );
  }

  Future<void> _onSavePressed(
    BuildContext context,
    EmployeeFormState state,
  ) async {
    final isValid = _formKey.currentState?.validate() ?? false;
    final draft = _buildDraft();
    final cubit = context.read<EmployeeFormCubit>();

    if (!isValid ||
        _birthDate == null ||
        _contractDate == null ||
        draft.departmentId.isEmpty) {
      await cubit.submit(draft);
      return;
    }

    if (state.mode == EmployeeFormMode.edit && state.hasChanges) {
      final confirmed =
          await ConfirmEmployeeActionDialog.showUpdateConfirmation(context);
      if (!confirmed || !context.mounted) return;
    }

    await cubit.submit(draft);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EmployeeFormCubit(
        initialEmployee: widget.employee,
        initialMode: widget.initialMode,
        companyStartDate: widget.companyStartDate,
      ),
      child: BlocConsumer<EmployeeFormCubit, EmployeeFormState>(
        listener: (context, state) {
          if (state.status == EmployeeFormStatus.error &&
              state.errorKey != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorKey!.tr())));
          } else if (state.status == EmployeeFormStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('employees.saved_successfully'.tr())),
            );
            Navigator.of(context).pop(state.savedEmployee);
          }
        },
        builder: (context, state) {
          _formCubitContext = context;
          final isSubmitting = state.status == EmployeeFormStatus.submitting;
          final readOnly = state.isReadOnly || isSubmitting;

          return Scaffold(
            appBar: AppBar(
              title: Text(
                state.mode == EmployeeFormMode.add
                    ? 'employees.add_title'.tr()
                    : state.mode == EmployeeFormMode.edit
                    ? 'employees.edit_title'.tr()
                    : 'employees.view_title'.tr(),
              ),
              actions: [
                if (state.mode == EmployeeFormMode.view && widget.canEdit)
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () =>
                        context.read<EmployeeFormCubit>().switchToEdit(),
                  ),
              ],
            ),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  EmployeePersonalSection(
                    fullNameController: _fullNameController,
                    addressController: _addressController,
                    phoneController: _phoneController,
                    nationalIdController: _nationalIdController,
                    nationalityController: _nationalityController,
                    gender: _gender,
                    birthDate: _birthDate,
                    readOnly: readOnly,
                    onGenderChanged: (v) => setState(() => _gender = v),
                    onBirthDateChanged: (d) => setState(() => _birthDate = d),
                    onAnyChanged: () => context
                        .read<EmployeeFormCubit>()
                        .markDirty(_buildDraft()),
                  ),
                  const SizedBox(height: 24),
                  if (_loadingDepartments)
                    const LinearProgressIndicator()
                  else if (_departmentsError != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'departments.load_error'.tr(),
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _loadDepartments,
                          child: Text('common.retry'.tr()),
                        ),
                      ],
                    )
                  else
                    DropdownButtonFormField<String>(
                      value: _selectedDepartmentId,
                      decoration: InputDecoration(
                        labelText: 'employees.department'.tr(),
                        border: const OutlineInputBorder(),
                      ),
                      items: _departments
                          .map(
                            (dept) => DropdownMenuItem<String>(
                              value: dept.id,
                              child: Text(dept.name),
                            ),
                          )
                          .toList(),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'validation.required'.tr()
                          : null,
                      onChanged: readOnly
                          ? null
                          : (value) {
                              final selected = _departments
                                  .where((d) => d.id == value)
                                  .firstOrNull;
                              setState(() {
                                _selectedDepartmentId = value;
                                _selectedDepartmentName = selected?.name;
                              });
                              _formCubitContext
                                  ?.read<EmployeeFormCubit>()
                                  .markDirty(_buildDraft());
                            },
                    ),
                  const SizedBox(height: 24),
                  EmployeeWorkSection(
                    salaryController: _salaryController,
                    contractDate: _contractDate,
                    companyStartDate: widget.companyStartDate,
                    checkInTime: _checkInTime,
                    checkOutTime: _checkOutTime,
                    readOnly: readOnly,
                    onContractDateChanged: (d) =>
                        setState(() => _contractDate = d),
                    onCheckInChanged: (t) => setState(() => _checkInTime = t),
                    onCheckOutChanged: (t) => setState(() => _checkOutTime = t),
                    onAnyChanged: () => context
                        .read<EmployeeFormCubit>()
                        .markDirty(_buildDraft()),
                  ),
                  const SizedBox(height: 28),
                  if (!state.isReadOnly && widget.canEdit)
                    FilledButton(
                      onPressed: isSubmitting
                          ? null
                          : () => _onSavePressed(context, state),
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              state.mode == EmployeeFormMode.add
                                  ? 'common.save'.tr()
                                  : 'common.update'.tr(),
                            ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
