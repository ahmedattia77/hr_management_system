import 'package:flutter/material.dart';
import 'app_routes.dart';
import 'package:easy_localization/easy_localization.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'auth.login'),
          settings,
        );

      case AppRoutes.home:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.home'),
          settings,
        );

      case AppRoutes.employees:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.employees'),
          settings,
        );

      case AppRoutes.roles:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.roles'),
          settings,
        );

      case AppRoutes.users:
        return _buildRoute(
          const _PlaceholderScreen(titleKey: 'navigation.users'),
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
