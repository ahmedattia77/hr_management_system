import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/core/errors/supabase_error_mapper.dart';
import 'package:hr_management_system/features/general_settings/data/datasources/settings_remote_datasource.dart';
import 'package:hr_management_system/features/general_settings/presentation/cubit/general_settings_status.dart';

import '../../data/model/general_settings_model.dart';
import '../../data/model/holiday_model.dart';

class GeneralSettingsCubit extends Cubit<GeneralSettingsState> {
  final GeneralSettingsRemoteDatasource _datasource;

  GeneralSettingsCubit(this._datasource) : super(const GeneralSettingsState());

  Future<void> loadAll() async {
    emit(
      state.copyWith(
        status: GeneralSettingsStatus.loading,
        clearError: true,
        clearSuccess: true,
      ),
    );
    try {
      final results = await Future.wait([
        _datasource.getGeneralSettings(),
        _datasource.getHolidays(type: state.activeHolidayFilter),
      ]);

      emit(
        state.copyWith(
          status: GeneralSettingsStatus.loaded,
          settings: results[0] as GeneralSettingsModel,
          holidays: results[1] as List<HolidayModel>,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.error,
          errorMessage: SupabaseErrorMapper.mapToTranslationKey(
            e,
            context: 'settings',
          ),
        ),
      );
    }
  }

  void toggleEditSettings(bool value) {
    emit(state.copyWith(isEditingSettings: value, clearError: true));
  }

  Future<void> saveGeneralSettings(GeneralSettingsModel updated) async {
    emit(
      state.copyWith(
        status: GeneralSettingsStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );
    try {
      final saved = await _datasource.updateGeneralSettings(updated);
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.success,
          settings: saved,
          isEditingSettings: false,
          successMessage: 'common.saved_success',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.error,
          errorMessage: SupabaseErrorMapper.mapToTranslationKey(
            e,
            context: 'settings',
          ),
        ),
      );
    }
  }

  Future<void> filterHolidays(HolidayType? type) async {
    emit(
      state.copyWith(
        status: GeneralSettingsStatus.loading,
        activeHolidayFilter: type,
        clearHolidayFilter: type == null,
        clearError: true,
      ),
    );
    try {
      final list = await _datasource.getHolidays(type: type);
      emit(
        state.copyWith(status: GeneralSettingsStatus.loaded, holidays: list),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.error,
          errorMessage: SupabaseErrorMapper.mapToTranslationKey(
            e,
            context: 'holiday',
          ),
        ),
      );
    }
  }

  Future<void> addHoliday(HolidayModel holiday) async {
    emit(
      state.copyWith(
        status: GeneralSettingsStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );
    try {
      await _datasource.addHoliday(holiday);
      final list = await _datasource.getHolidays(
        type: state.activeHolidayFilter,
      );
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.success,
          holidays: list,
          successMessage: 'common.added_success',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.error,
          errorMessage: SupabaseErrorMapper.mapToTranslationKey(
            e,
            context: 'holiday',
          ),
        ),
      );
    }
  }

  Future<void> updateHoliday(HolidayModel holiday) async {
    emit(
      state.copyWith(
        status: GeneralSettingsStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );
    try {
      await _datasource.updateHoliday(holiday);
      final list = await _datasource.getHolidays(
        type: state.activeHolidayFilter,
      );
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.success,
          holidays: list,
          successMessage: 'common.updated_success',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.error,
          errorMessage: SupabaseErrorMapper.mapToTranslationKey(
            e,
            context: 'holiday',
          ),
        ),
      );
    }
  }

  Future<void> deleteHoliday(String id) async {
    emit(
      state.copyWith(
        status: GeneralSettingsStatus.submitting,
        clearError: true,
        clearSuccess: true,
      ),
    );
    try {
      await _datasource.deleteHoliday(id);
      final list = await _datasource.getHolidays(
        type: state.activeHolidayFilter,
      );
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.success,
          holidays: list,
          successMessage: 'common.deleted_success',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: GeneralSettingsStatus.error,
          errorMessage: SupabaseErrorMapper.mapToTranslationKey(
            e,
            context: 'holiday',
          ),
        ),
      );
    }
  }
}
