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
    this.isAllowed = true,
  });

  final AppModule module;
  final String labelKey;
  final IconData icon;
  final IconData activeIcon;
  final Widget screen;
  final bool isAllowed;
}

List<NavDestination> buildNavDestinations(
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
    if (screens.containsKey(AppModule.employees))
      NavDestination(
        module: AppModule.employees,
        labelKey: 'navigation.employees',
        icon: Icons.badge_outlined,
        activeIcon: Icons.badge,
        screen: screens[AppModule.employees]!,
        isAllowed: user.hasAccessTo(AppModule.employees),
      ),
    if (screens.containsKey(AppModule.attendance))
      NavDestination(
        module: AppModule.attendance,
        labelKey: 'navigation.attendance',
        icon: Icons.access_time_outlined,
        activeIcon: Icons.access_time,
        screen: screens[AppModule.attendance]!,
        isAllowed: user.hasAccessTo(AppModule.attendance),
      ),
    if (screens.containsKey(AppModule.payroll))
      NavDestination(
        module: AppModule.payroll,
        labelKey: 'navigation.payroll',
        icon: Icons.payments_outlined,
        activeIcon: Icons.payments,
        screen: screens[AppModule.payroll]!,
        isAllowed: user.hasAccessTo(AppModule.payroll),
      ),
    if (settingsWidget != null)
      NavDestination(
        module: AppModule.generalSettings,
        labelKey: 'navigation.settings',
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        screen: settingsWidget,
        isAllowed: hasAnySettingsAccess,
      ),
  ];
}

List<NavDestination> buildAllowedNavItems(
  UserEntity user, {
  required Map<AppModule, Widget> screens,
}) {
  return buildNavDestinations(
    user,
    screens: screens,
  ).where((item) => item.isAllowed).toList();
}
