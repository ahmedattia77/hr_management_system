import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/core/main_layout/main_layout.dart';
import 'package:hr_management_system/features/auth/data/repositories/auth_repository_impl.dart';
// import 'package:hr_management_system/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/screen/login_screen.dart';
import 'package:hr_management_system/features/auth/presentation/cubit/auth_cubit.dart'
    hide AuthState;

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _supabase = Supabase.instance.client;
  late final _authDataSource = AuthRemoteDataSourceImpl(_supabase);
  Future<UserEntity?>? _userFuture;
  String? _loadedUserId;

  Future<UserEntity?> _resolveUser(String userId) {
    if (_userFuture == null || _loadedUserId != userId) {
      _loadedUserId = userId;
      _userFuture = _authDataSource.getCurrentUser();
    }
    return _userFuture!;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? _supabase.auth.currentSession;

        if (snapshot.connectionState == ConnectionState.waiting &&
            session == null) {
          print('accessToken/${snapshot.data?.session?.accessToken} ');
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (session == null) {
          _userFuture = null;
          _loadedUserId = null;
          // return const LoginScreen();
          return BlocProvider(
            create: (_) => AuthCubit(AuthRepositoryImpl(_authDataSource)),
            child: const LoginScreen(),
          );
          // return const Scaffold(body: Center(child: Text('login')));
        }

        return FutureBuilder<UserEntity?>(
          future: _resolveUser(session.user.id),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final user = userSnapshot.data;
            if (userSnapshot.hasError || user == null) {
              print(
                'userError: ${userSnapshot.error}, userData: ${userSnapshot.data}',
              );
              return const LoginScreen();
            }

            return MainLayout(user: user);
          },
        );
      },
    );
  }
}
