import 'package:easy_localization/easy_localization.dart';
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
  final allItems = <NavDestination>[
    NavDestination(
      module: AppModule.employees,
      labelKey: 'navigation.employees'.tr(),
      icon: Icons.badge_outlined,
      activeIcon: Icons.badge,
      screen: screens[AppModule.employees] ?? const SizedBox.shrink(),
    ),
    NavDestination(
      module: AppModule.attendance,
      labelKey: 'navigation.attendance'.tr(),
      icon: Icons.access_time_outlined,
      activeIcon: Icons.access_time,
      screen: screens[AppModule.attendance] ?? const SizedBox.shrink(),
    ),
    NavDestination(
      module: AppModule.holidays,
      labelKey: 'navigation.holidays'.tr(),
      icon: Icons.event_available_outlined,
      activeIcon: Icons.event_available,
      screen: screens[AppModule.holidays] ?? const SizedBox.shrink(),
    ),
    NavDestination(
      module: AppModule.payroll,
      labelKey: 'navigation.payroll'.tr(),
      icon: Icons.payments_outlined,
      activeIcon: Icons.payments,
      screen: screens[AppModule.payroll] ?? const SizedBox.shrink(),
    ),
    NavDestination(
      module: AppModule.users,
      labelKey: 'navigation.users'.trim(),
      icon: Icons.manage_accounts_outlined,
      activeIcon: Icons.manage_accounts,
      screen: screens[AppModule.users] ?? const SizedBox.shrink(),
    ),
    NavDestination(
      module: AppModule.roles,
      labelKey: 'navigation.roles'.tr(),
      icon: Icons.admin_panel_settings_outlined,
      activeIcon: Icons.admin_panel_settings,
      screen: screens[AppModule.roles] ?? const SizedBox.shrink(),
    ),
    NavDestination(
      module: AppModule.generalSettings,
      labelKey: 'navigation.general_settings'.tr(),
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      screen: screens[AppModule.generalSettings] ?? const SizedBox.shrink(),
    ),
  ];

  return allItems
      .where(
        (item) =>
            user.hasAccessTo(item.module) && screens.containsKey(item.module),
      )
      .toList();
}
