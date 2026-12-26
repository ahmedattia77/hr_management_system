import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/general_settings_model.dart';
import '../model/holiday_model.dart';

class GeneralSettingsRemoteDatasource {
  final SupabaseClient _client;

  GeneralSettingsRemoteDatasource(this._client);

  Future<GeneralSettingsModel> getGeneralSettings() async {
    final response = await _client
        .from('general_settings')
        .select()
        .eq('id', 1)
        .single();

    return GeneralSettingsModel.fromJson(response);
  }

  Future<GeneralSettingsModel> updateGeneralSettings(
    GeneralSettingsModel settings,
  ) async {
    final userId = _client.auth.currentUser?.id;

    final response = await _client
        .from('general_settings')
        .update(settings.toUpdateJson(updatedBy: userId))
        .eq('id', 1)
        .select()
        .single();

    return GeneralSettingsModel.fromJson(response);
  }

  Future<List<HolidayModel>> getHolidays({HolidayType? type}) async {
    var query = _client.from('official_holidays').select();

    if (type != null) {
      query = query.eq('holiday_type', type.value);
    }

    final List<dynamic> data = await query.order(
      'holiday_date',
      ascending: true,
    );

    return data
        .map((row) => HolidayModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<HolidayModel> addHoliday(HolidayModel holiday) async {
    final response = await _client
        .from('official_holidays')
        .insert(holiday.toInsertJson())
        .select()
        .single();

    return HolidayModel.fromJson(response);
  }

  Future<HolidayModel> updateHoliday(HolidayModel holiday) async {
    final response = await _client
        .from('official_holidays')
        .update(holiday.toUpdateJson())
        .eq('id', holiday.id)
        .select()
        .single();

    return HolidayModel.fromJson(response);
  }

  Future<void> deleteHoliday(String id) async {
    await _client.from('official_holidays').delete().eq('id', id);
  }
}
