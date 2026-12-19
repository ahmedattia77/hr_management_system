import 'package:easy_localization/easy_localization.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/role_option_model.dart';
import '../models/system_user_model.dart';

abstract class UsersRemoteDataSource {
  Future<List<RoleOptionModel>> getRoles();
  Future<List<SystemUserModel>> getUsers();
  Future<SystemUserModel> createAdminUser({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required String roleId,
  });
  Future<SystemUserModel> updateUser({
    required String userId,
    required String fullName,
    required String username,
    required String roleId,
    required bool isActive,
  });
  Future<void> deleteUser(String userId);
}

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  UsersRemoteDataSourceImpl({SupabaseClient? supabaseClient})
    : _client = supabaseClient ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<List<RoleOptionModel>> getRoles() async {
    final response = await _client
        .from('roles')
        .select('id, name, is_full_access')
        .order('name', ascending: true);

    return (response as List)
        .map((item) => RoleOptionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<SystemUserModel>> getUsers() async {
    final response = await _client
        .from('users')
        .select(
          'id, full_name, username, email, role_id, is_active, created_at',
        )
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => SystemUserModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SystemUserModel> createAdminUser({
    required String fullName,
    required String username,
    required String email,
    required String password,
    required String roleId,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'create-admin-user',
        body: {
          'full_name': fullName.trim(),
          'username': username.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          'role_id': roleId.trim(),
        },
      );

      final data = response.data;
      if (response.status >= 400 || data is! Map<String, dynamic>) {
        final message = data is Map<String, dynamic>
            ? (data['error'] ??
                      data['reason'] ??
                      'users.errors.create_failed'.tr())
                  .toString()
            : 'users.errors.create_failed'.tr();
        throw Exception(message);
      }

      final userJson = data['user'];
      if (userJson is! Map<String, dynamic>) {
        throw Exception('users.errors.invalid_user_payload'.tr());
      }

      return SystemUserModel.fromJson(userJson);
    } on FunctionException catch (e) {
      final details = e.details;
      final message = details is Map<String, dynamic>
          ? (details['error'] ??
                    details['reason'] ??
                    e.reasonPhrase ??
                    'users.errors.edge_function_error'.tr())
                .toString()
          : (e.reasonPhrase ?? 'users.errors.edge_function_error'.tr());
      throw Exception(message);
    }
  }

  @override
  Future<SystemUserModel> updateUser({
    required String userId,
    required String fullName,
    required String username,
    required String roleId,
    required bool isActive,
  }) async {
    final response = await _client
        .from('users')
        .update({
          'full_name': fullName.trim(),
          'username': username.trim(),
          'role_id': roleId.trim(),
          'is_active': isActive,
        })
        .eq('id', userId)
        .select(
          'id, full_name, username, email, role_id, is_active, created_at',
        )
        .single();

    return SystemUserModel.fromJson(response);
  }

  @override
  Future<void> deleteUser(String userId) async {
    await _client.from('users').delete().eq('id', userId);
  }
}
