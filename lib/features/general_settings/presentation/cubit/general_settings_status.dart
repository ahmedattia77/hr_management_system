import '../../data/model/general_settings_model.dart';
import '../../data/model/holiday_model.dart';

enum GeneralSettingsStatus {
  initial,
  loading,
  loaded,
  submitting,
  success,
  error,
}

class GeneralSettingsState {
  final GeneralSettingsStatus status;
  final GeneralSettingsModel? settings;
  final List<HolidayModel> holidays;
  final HolidayType? activeHolidayFilter;
  final bool isEditingSettings;
  final String? errorMessage;
  final String? successMessage;

  const GeneralSettingsState({
    this.status = GeneralSettingsStatus.initial,
    this.settings,
    this.holidays = const [],
    this.activeHolidayFilter,
    this.isEditingSettings = false,
    this.errorMessage,
    this.successMessage,
  });

  GeneralSettingsState copyWith({
    GeneralSettingsStatus? status,
    GeneralSettingsModel? settings,
    List<HolidayModel>? holidays,
    HolidayType? activeHolidayFilter,
    bool clearHolidayFilter = false,
    bool? isEditingSettings,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return GeneralSettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      holidays: holidays ?? this.holidays,
      activeHolidayFilter: clearHolidayFilter
          ? null
          : (activeHolidayFilter ?? this.activeHolidayFilter),
      isEditingSettings: isEditingSettings ?? this.isEditingSettings,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
    );
  }
}
