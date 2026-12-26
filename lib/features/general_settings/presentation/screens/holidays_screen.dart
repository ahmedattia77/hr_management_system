import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/module_permission_entity.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
import 'package:hr_management_system/features/general_settings/data/model/holiday_model.dart';
import 'package:hr_management_system/features/general_settings/presentation/cubit/general_settings_cubit.dart';
import 'package:hr_management_system/features/general_settings/presentation/cubit/general_settings_status.dart';

class HolidaysScreen extends StatelessWidget {
  const HolidaysScreen({super.key, required this.user});

  final UserEntity user;

  bool get _canAdd => user.hasAccessTo(
    AppModule.generalSettings,
    action: PermissionAction.create,
  );

  bool get _canEdit => user.hasAccessTo(
    AppModule.generalSettings,
    action: PermissionAction.update,
  );

  bool get _canDelete => user.hasAccessTo(
    AppModule.generalSettings,
    action: PermissionAction.delete,
  );

  Future<void> _openFormDialog(
    BuildContext context, {
    HolidayModel? existing,
  }) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    var selectedDate = existing?.holidayDate ?? DateTime.now();
    var selectedType = existing?.holidayType ?? HolidayType.official;
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<HolidayModel>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? 'holidays.add_title'.tr()
                : 'holidays.edit_title'.tr(),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'holidays.name'.tr(),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'validation.required'.tr()
                      : null,
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<HolidayType>(
                  value: selectedType,
                  decoration: InputDecoration(
                    labelText: 'holidays.type'.tr(),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: HolidayType.official,
                      child: Text('holidays.official'.tr()),
                    ),
                    DropdownMenuItem(
                      value: HolidayType.unofficial,
                      child: Text('holidays.unofficial'.tr()),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedType = val);
                  },
                ),
                SizedBox(height: 12.h),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('holidays.date'.tr()),
                  subtitle: Text(DateFormat('yyyy-MM-dd').format(selectedDate)),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('common.cancel'.tr()),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                Navigator.pop(
                  ctx,
                  HolidayModel(
                    id: existing?.id ?? '',
                    name: nameController.text.trim(),
                    holidayDate: selectedDate,
                    holidayType: selectedType,
                  ),
                );
              },
              child: Text('common.save'.tr()),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    if (result == null || !context.mounted) return;

    final cubit = context.read<GeneralSettingsCubit>();
    if (existing == null) {
      await cubit.addHoliday(result);
    } else {
      await cubit.updateHoliday(result);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HolidayModel holiday,
  ) async {
    if (!_canDelete) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('common.delete'.tr()),
        content: Text('holidays.confirm_delete'.tr(args: [holiday.name])),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('common.cancel'.tr()),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('common.delete'.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<GeneralSettingsCubit>().deleteHoliday(holiday.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GeneralSettingsCubit, GeneralSettingsState>(
      listener: (context, state) {
        if (state.status == GeneralSettingsStatus.success &&
            state.successMessage != null) {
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
        final filter = state.activeHolidayFilter;
        final isSubmitting = state.status == GeneralSettingsStatus.submitting;

        return Scaffold(
          appBar: AppBar(title: Text('navigation.holidays'.tr())),
          floatingActionButton: _canAdd
              ? FloatingActionButton(
                  onPressed: isSubmitting
                      ? null
                      : () => _openFormDialog(context),
                  child: const Icon(Icons.add),
                )
              : null,
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                child: Wrap(
                  spacing: 8.w,
                  children: [
                    ChoiceChip(
                      label: Text('common.all'.tr()),
                      selected: filter == null,
                      onSelected: (_) => context
                          .read<GeneralSettingsCubit>()
                          .filterHolidays(null),
                    ),
                    ChoiceChip(
                      label: Text('holidays.official'.tr()),
                      selected: filter == HolidayType.official,
                      onSelected: (_) => context
                          .read<GeneralSettingsCubit>()
                          .filterHolidays(HolidayType.official),
                    ),
                    ChoiceChip(
                      label: Text('holidays.unofficial'.tr()),
                      selected: filter == HolidayType.unofficial,
                      onSelected: (_) => context
                          .read<GeneralSettingsCubit>()
                          .filterHolidays(HolidayType.unofficial),
                    ),
                  ],
                ),
              ),
              Expanded(
                child:
                    state.status == GeneralSettingsStatus.loading &&
                        state.holidays.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : state.holidays.isEmpty
                    ? Center(child: Text('holidays.empty'.tr()))
                    : RefreshIndicator(
                        onRefresh: () =>
                            context.read<GeneralSettingsCubit>().loadAll(),
                        child: ListView.separated(
                          padding: EdgeInsets.all(16.w),
                          itemCount: state.holidays.length,
                          separatorBuilder: (_, __) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final h = state.holidays[index];
                            final typeLabel =
                                h.holidayType == HolidayType.official
                                ? 'holidays.official'.tr()
                                : 'holidays.unofficial'.tr();

                            return Card(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                side: BorderSide(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.outlineVariant,
                                ),
                              ),
                              child: ListTile(
                                title: Text(h.name),
                                subtitle: Text(
                                  '${DateFormat('yyyy-MM-dd').format(h.holidayDate)} • $typeLabel',
                                ),
                                trailing: (_canEdit || _canDelete)
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (_canEdit)
                                            IconButton(
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                              ),
                                              onPressed: isSubmitting
                                                  ? null
                                                  : () => _openFormDialog(
                                                      context,
                                                      existing: h,
                                                    ),
                                            ),
                                          if (_canDelete)
                                            IconButton(
                                              icon: Icon(
                                                Icons.delete_outline,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.error,
                                              ),
                                              onPressed: isSubmitting
                                                  ? null
                                                  : () => _confirmDelete(
                                                      context,
                                                      h,
                                                    ),
                                            ),
                                        ],
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
