import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/module_permission_entity.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
import 'package:hr_management_system/features/general_settings/data/model/general_settings_model.dart';
import 'package:hr_management_system/features/general_settings/presentation/cubit/general_settings_cubit.dart';
import 'package:hr_management_system/features/general_settings/presentation/cubit/general_settings_status.dart';

class GeneralSettingsScreen extends StatefulWidget {
  const GeneralSettingsScreen({super.key, required this.user});

  final UserEntity user;

  @override
  State<GeneralSettingsScreen> createState() => _GeneralSettingsScreenState();
}

class _GeneralSettingsScreenState extends State<GeneralSettingsScreen> {
  static const _days = [
    'saturday',
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
  ];

  final _formKey = GlobalKey<FormState>();
  final _overtimeController = TextEditingController();
  final _deductionController = TextEditingController();

  String _day1 = 'friday';
  String? _day2 = 'saturday';
  bool _syncedFromState = false;

  bool get _canEdit => widget.user.hasAccessTo(
    AppModule.generalSettings,
    action: PermissionAction.update,
  );

  @override
  void dispose() {
    _overtimeController.dispose();
    _deductionController.dispose();
    super.dispose();
  }

  void _syncControllers(GeneralSettingsModel settings) {
    _overtimeController.text = settings.overtimeRateHours.toString();
    _deductionController.text = settings.deductionRateHours.toString();
    _day1 = settings.weeklyHoliday1;
    _day2 = settings.weeklyHoliday2;
    _syncedFromState = true;
  }

  Future<void> _onSave(
    BuildContext context,
    GeneralSettingsModel current,
  ) async {
    if (!_canEdit) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final overtime = double.parse(_overtimeController.text.trim());
    final deduction = double.parse(_deductionController.text.trim());

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('common.confirm'.tr()),
        content: Text('common.confirm_update_message'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('common.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('common.save'.tr()),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final updated = current.copyWith(
      overtimeRateHours: overtime,
      deductionRateHours: deduction,
      weeklyHoliday1: _day1,
      weeklyHoliday2: _day2 == _day1 ? null : _day2,
      clearHoliday2: _day2 == null || _day2 == _day1,
    );

    await context.read<GeneralSettingsCubit>().saveGeneralSettings(updated);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GeneralSettingsCubit, GeneralSettingsState>(
      listener: (context, state) {
        if (state.settings != null && !_syncedFromState) {
          _syncControllers(state.settings!);
        }
        if (state.status == GeneralSettingsStatus.success &&
            state.successMessage != null) {
          if (state.settings != null) _syncControllers(state.settings!);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.successMessage!.tr())));
        }
        if (state.status == GeneralSettingsStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!.tr())));
        }
      },
      builder: (context, state) {
        final settings = state.settings;
        final isLoading =
            state.status == GeneralSettingsStatus.loading && settings == null;
        final isSubmitting = state.status == GeneralSettingsStatus.submitting;
        final isEditing = _canEdit && state.isEditingSettings;

        return Scaffold(
          appBar: AppBar(
            title: Text('navigation.general_settings'.tr()),
            actions: [
              if (_canEdit && settings != null && !isEditing)
                IconButton(
                  tooltip: 'common.edit'.tr(),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {
                    _syncControllers(settings);
                    context.read<GeneralSettingsCubit>().toggleEditSettings(
                      true,
                    );
                  },
                ),
            ],
          ),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : settings == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        (state.errorMessage ?? 'errors.unexpected_error').tr(),
                      ),
                      SizedBox(height: 12.h),
                      FilledButton(
                        onPressed: () =>
                            context.read<GeneralSettingsCubit>().loadAll(),
                        child: Text('common.retry'.tr()),
                      ),
                    ],
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: EdgeInsets.all(16.w),
                    children: [
                      TextFormField(
                        controller: _overtimeController,
                        enabled: isEditing && !isSubmitting,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'settings.overtime_rate'.tr(),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) {
                            return 'validation.invalid_number'.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      TextFormField(
                        controller: _deductionController,
                        enabled: isEditing && !isSubmitting,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'settings.deduction_rate'.tr(),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) {
                            return 'validation.invalid_number'.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20.h),
                      DropdownButtonFormField<String>(
                        value: _day1,
                        decoration: InputDecoration(
                          labelText: 'settings.weekly_holiday_1'.tr(),
                          border: const OutlineInputBorder(),
                        ),
                        items: _days
                            .map(
                              (d) => DropdownMenuItem(
                                value: d,
                                child: Text('days.$d'.tr()),
                              ),
                            )
                            .toList(),
                        onChanged: (!isEditing || isSubmitting)
                            ? null
                            : (val) => setState(() => _day1 = val ?? 'friday'),
                      ),
                      SizedBox(height: 14.h),
                      DropdownButtonFormField<String?>(
                        value: _day2,
                        decoration: InputDecoration(
                          labelText: 'settings.weekly_holiday_2'.tr(),
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text('common.none'.tr()),
                          ),
                          ..._days.map(
                            (d) => DropdownMenuItem<String?>(
                              value: d,
                              child: Text('days.$d'.tr()),
                            ),
                          ),
                        ],
                        onChanged: (!isEditing || isSubmitting)
                            ? null
                            : (val) => setState(() => _day2 = val),
                      ),
                      SizedBox(height: 24.h),
                      if (isEditing)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isSubmitting
                                    ? null
                                    : () {
                                        _syncControllers(settings);
                                        context
                                            .read<GeneralSettingsCubit>()
                                            .toggleEditSettings(false);
                                      },
                                child: Text('common.cancel'.tr()),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: FilledButton(
                                onPressed: isSubmitting
                                    ? null
                                    : () => _onSave(context, settings),
                                child: isSubmitting
                                    ? SizedBox(
                                        width: 18.w,
                                        height: 18.w,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text('common.save'.tr()),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
