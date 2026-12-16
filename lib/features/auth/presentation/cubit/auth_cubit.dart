import 'package:flutter/material.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/app_module.dart';
import '../../domain/entities/module_permission_entity.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(AuthInitial());

  final AuthRepository _repository;

  UserEntity? get currentUser {
    final current = state;
    return current is AuthAuthenticated ? current.user : null;
  }

  bool canAccess(
    AppModule module, [
    PermissionAction action = PermissionAction.view,
  ]) {
    return currentUser?.hasAccessTo(module, action: action) ?? false;
  }

  Future<void> checkSession() async {
    emit(AuthLoading());
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthFailure(_cleanError(e)));
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      final user = await _repository.login(email: email, password: password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthFailure(_cleanError(e)));
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(AuthUnauthenticated());
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
