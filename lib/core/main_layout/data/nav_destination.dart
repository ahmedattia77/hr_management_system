import 'package:flutter/material.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';

class NavDestination {
  const NavDestination({
    required this.module,
    required this.labelKey,
    required this.icon,
    required this.activeIcon,
    required this.screen,
  });

  final AppModule module;
  final String labelKey;
  final IconData icon;
  final IconData activeIcon;
  final Widget screen;
}

List<NavDestination> buildAllowedNavItems(
  UserEntity user, {
  required Map<AppModule, Widget> screens,
}) {
  final hasAnySettingsAccess =
      user.hasAccessTo(AppModule.generalSettings) ||
      user.hasAccessTo(AppModule.holidays) ||
      user.hasAccessTo(AppModule.roles) ||
      user.hasAccessTo(AppModule.users);

  final settingsWidget =
      screens[AppModule.generalSettings] ?? screens[AppModule.roles];

  return <NavDestination>[
    if (user.hasAccessTo(AppModule.employees) &&
        screens.containsKey(AppModule.employees))
      NavDestination(
        module: AppModule.employees,
        labelKey: 'navigation.employees',
        icon: Icons.badge_outlined,
        activeIcon: Icons.badge,
        screen: screens[AppModule.employees]!,
      ),
    if (user.hasAccessTo(AppModule.attendance) &&
        screens.containsKey(AppModule.attendance))
      NavDestination(
        module: AppModule.attendance,
        labelKey: 'navigation.attendance',
        icon: Icons.access_time_outlined,
        activeIcon: Icons.access_time,
        screen: screens[AppModule.attendance]!,
      ),
    if (user.hasAccessTo(AppModule.payroll) &&
        screens.containsKey(AppModule.payroll))
      NavDestination(
        module: AppModule.payroll,
        labelKey: 'navigation.payroll',
        icon: Icons.payments_outlined,
        activeIcon: Icons.payments,
        screen: screens[AppModule.payroll]!,
      ),
    if (hasAnySettingsAccess && settingsWidget != null)
      NavDestination(
        module: AppModule.generalSettings,
        labelKey: 'navigation.settings',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        screen: settingsWidget,
      ),
  ];
}
