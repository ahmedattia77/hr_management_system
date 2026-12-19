import 'package:hr_management_system/features/roles/data/models/role_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class RolesRemoteDataSource {
  Future<List<RoleModel>> getRoles();

  Future<RoleModel> createRole(RoleModel role);

  Future<RoleModel> updateRole(RoleModel role);

  Future<void> deleteRole(String roleId);
}

class RolesRemoteDataSourceImpl implements RolesRemoteDataSource {
  RolesRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  static const String _table = 'roles';

  @override
  Future<List<RoleModel>> getRoles() async {
    final response = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: true);

    return (response as List<dynamic>)
        .map((row) => RoleModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  @override
  Future<RoleModel> createRole(RoleModel role) async {
    final response = await _client
        .from(_table)
        .insert(role.toJson(includeId: false))
        .select()
        .single();

    return RoleModel.fromJson(Map<String, dynamic>.from(response));
  }

  @override
  Future<RoleModel> updateRole(RoleModel role) async {
    final response = await _client
        .from(_table)
        .update(role.toJson(includeId: false))
        .eq('id', role.id)
        .select()
        .single();

    return RoleModel.fromJson(Map<String, dynamic>.from(response));
  }

  // @override
  // Future<void> deleteRole(String roleId) async {
  //   await _client.from(_table).delete().eq('id', roleId);
  // }

  @override
  Future<void> deleteRole(String roleId) async {
    try {
      await _client.from(_table).delete().eq('id', roleId);
    } on PostgrestException catch (e) {
      final code = e.code ?? '';
      final details = '${e.message} ${e.details ?? ''} ${e.hint ?? ''}'
          .toLowerCase();

      if (code == '23503' || details.contains('foreign key')) {
        throw Exception('roles.role_in_use_error');
      }

      if (code == '42501' ||
          details.contains('system') ||
          details.contains('admin') ||
          details.contains('last')) {
        throw Exception('roles.cannot_delete_system_role');
      }

      throw Exception(e.message.isNotEmpty ? e.message : 'roles.delete_failed');
    }
  }
}
