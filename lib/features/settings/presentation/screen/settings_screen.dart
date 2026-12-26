import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/core/routing/app_routes.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.user,
    this.onRolesTap,
    this.onUsersTap,
    this.onGeneralSettingsTap,
    this.onHolidaysTap,
    this.onAppPreferencesTap,
  });

  final UserEntity user;
  final VoidCallback? onRolesTap;
  final VoidCallback? onUsersTap;
  final VoidCallback? onGeneralSettingsTap;
  final VoidCallback? onHolidaysTap;
  final VoidCallback? onAppPreferencesTap;

  @override
  Widget build(BuildContext context) {
    final canViewRoles = user.hasAccessTo(AppModule.roles);
    final canViewUsers = user.hasAccessTo(AppModule.users);
    final canViewGeneral = user.hasAccessTo(AppModule.generalSettings);

    final hasAdminSection = canViewRoles || canViewUsers;

    return Scaffold(
      appBar: AppBar(
        title: Text('navigation.settings'.tr()),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        children: [
          if (hasAdminSection) ...[
            _SectionHeader(title: 'settings.administration'.tr()),
            SizedBox(height: 8.h),
            if (canViewRoles) ...[
              _SettingsTile(
                icon: Icons.admin_panel_settings_outlined,
                title: 'navigation.roles'.tr(),
                subtitle: 'settings.roles_subtitle'.tr(),
                onTap: onRolesTap,
              ),
              SizedBox(height: 10.h),
            ],
            if (canViewUsers) ...[
              _SettingsTile(
                icon: Icons.manage_accounts_outlined,
                title: 'navigation.users'.tr(),
                subtitle: 'settings.users_subtitle'.tr(),
                onTap:
                    onUsersTap ??
                    () async {
                      Navigator.of(context).pushNamed(AppRoutes.users);
                    },
              ),
              SizedBox(height: 10.h),
            ],
            SizedBox(height: 6.h),
          ],
          if (canViewGeneral) ...[
            _SectionHeader(title: 'settings.general'.tr()),
            SizedBox(height: 8.h),
            _SettingsTile(
              icon: Icons.tune_outlined,
              title: 'navigation.general_settings'.tr(),
              subtitle: 'settings.general_subtitle'.tr(),
              onTap:
                  onGeneralSettingsTap ??
                  () async {
                    Navigator.of(context).pushNamed(AppRoutes.generalSettings);
                  },
            ),
            SizedBox(height: 10.h),
            _SettingsTile(
              icon: Icons.event_available_outlined,
              title: 'navigation.holidays'.tr(),
              subtitle: 'settings.holidays_subtitle'.tr(),
              onTap:
                  onHolidaysTap ??
                  () async {
                    Navigator.of(context).pushNamed(AppRoutes.holidays);
                  },
            ),
            SizedBox(height: 16.h),
          ],
          _SectionHeader(title: 'settings.app_preferences'.tr()),
          SizedBox(height: 8.h),
          _SettingsTile(
            icon: Icons.tune_rounded,
            title: 'settings.app_preferences'.tr(),
            subtitle: 'settings.app_preferences_subtitle'.tr(),
            onTap:
                onAppPreferencesTap ??
                () async {
                  Navigator.of(context).pushNamed(AppRoutes.appPreferences);
                },
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        leading: CircleAvatar(
          radius: 20.r,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            icon,
            size: 20.sp,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16.sp),
        onTap: onTap,
      ),
    );
  }
}
