import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});

  Future<UserModel?> getCurrentUser();

  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      final authUser = response.user;
      if (authUser == null) {
        throw Exception('auth.invalid_credentials');
      }

      return await _fetchUserWithRole(authUser.id);
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('invalid login credentials')) {
        throw Exception('auth.invalid_credentials');
      }
      throw Exception(e.message);
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final authUser = _client.auth.currentUser;
    if (authUser == null) return null;
    return await _fetchUserWithRole(authUser.id);
  }

  Future<UserModel> _fetchUserWithRole(String userId) async {
    final data = await _client
        .from('users')
        .select('id, email, full_name, is_active, roles(*)')
        .eq('id', userId)
        .single();

    final user = UserModel.fromJson(data);
    if (!user.isActive) {
      await _client.auth.signOut();
      throw Exception('auth.account_disabled');
    }
    return user;
  }

  @override
  Future<void> logout() async {
    await _client.auth.signOut();
  }
}
