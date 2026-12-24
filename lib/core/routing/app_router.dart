import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/core/routing/auth_gate.dart';
import 'package:hr_management_system/features/employees/presentation/cubit/employee_form_cubit.dart';
import 'package:hr_management_system/features/employees/presentation/screens/employees_list_page.dart';
import 'package:hr_management_system/features/settings/presentation/screen/app_preferences_screen.dart';
import 'package:hr_management_system/features/users/data/datasources/users_remote_datasource.dart';
import 'package:hr_management_system/features/users/presentation/cubit/create_admin_user_cubit.dart';
import 'package:hr_management_system/features/users/presentation/screens/add_admin_user_screen.dart';
import 'package:hr_management_system/features/users/presentation/screens/users_screen.dart';
import 'app_routes.dart';
import 'package:easy_localization/easy_localization.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.initial:
        return _buildRoute(const AuthGate(), settings);

      case AppRoutes.employees:
        return _buildRoute(EmployeesListPage(), settings);

      case AppRoutes.users:
        return MaterialPageRoute<dynamic>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => CreateAdminUserCubit(
              remoteDataSource: UsersRemoteDataSourceImpl(),
            )..loadInitialData(),
            child: const UsersScreen(),
          ),
        );

      case AppRoutes.appPreferences:
        return _buildRoute(const AppPreferencesScreen(), settings);

      case AppRoutes.addAdminUser:
        return MaterialPageRoute<dynamic>(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (_) => CreateAdminUserCubit(
              remoteDataSource: UsersRemoteDataSourceImpl(),
            )..loadRoles(),
            child: const AddAdminUserScreen(),
          ),
        );

      case AppRoutes.roles:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.roles'),
          settings,
        );

      case AppRoutes.generalSettings:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.general_settings'),
          settings,
        );

      case AppRoutes.holidays:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.holidays'),
          settings,
        );

      case AppRoutes.attendance:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.attendance'),
          settings,
        );

      case AppRoutes.payroll:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.payroll'),
          settings,
        );

      default:
        return _buildRoute(const _NotFoundScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _buildRoute(
    Widget page,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(builder: (_) => page, settings: settings);
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.titleKey});

  final String titleKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(titleKey.tr())));
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Route not found')));
  }
}
