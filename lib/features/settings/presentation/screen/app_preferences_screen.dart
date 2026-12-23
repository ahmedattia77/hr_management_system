import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/core/routing/app_routes.dart';
import 'package:hr_management_system/core/theme/theme_cubit/theme_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppPreferencesScreen extends StatefulWidget {
  const AppPreferencesScreen({super.key});

  @override
  State<AppPreferencesScreen> createState() => _AppPreferencesScreenState();
}

class _AppPreferencesScreenState extends State<AppPreferencesScreen> {
  bool _isSigningOut = false;

  Future<void> _toggleLanguage() async {
    final nextLocale = context.locale.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    await context.setLocale(nextLocale);
  }

  Future<void> _confirmAndSignOut() async {
    if (_isSigningOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('auth.logout'.tr()),
          content: Text('auth.logout_confirm'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text('common.cancel'.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text('auth.logout'.tr()),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    await _signOut();
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);

    try {
      final auth = Supabase.instance.client.auth;
      await auth.signOut();

      final isSignedOut =
          auth.currentSession == null && auth.currentUser == null;
      if (!isSignedOut) {
        throw StateError('Failed to clear Supabase session');
      }

      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.initial, (route) => false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSigningOut = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = context.locale.languageCode == 'ar';

    return PopScope(
      canPop: !_isSigningOut,
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: Text('settings.app_preferences'.tr()),
              centerTitle: true,
            ),
            body: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              children: [
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        enabled: !_isSigningOut,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        leading: CircleAvatar(
                          radius: 20.r,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          child: Icon(
                            Icons.language_outlined,
                            size: 20.sp,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          'settings.language'.tr(),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          isArabic ? 'العربية (AR)' : 'English (EN)',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: const Icon(Icons.swap_horiz_rounded),
                        onTap: _toggleLanguage,
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 14.w,
                        endIndent: 14.w,
                        color: theme.colorScheme.outlineVariant,
                      ),
                      BlocBuilder<ThemeCubit, ThemeMode>(
                        builder: (context, mode) {
                          final isDark = mode == ThemeMode.dark;
                          return SwitchListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 6.h,
                            ),
                            secondary: CircleAvatar(
                              radius: 20.r,
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              child: Icon(
                                isDark
                                    ? Icons.dark_mode_outlined
                                    : Icons.light_mode_outlined,
                                size: 20.sp,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            title: Text(
                              'settings.theme'.tr(),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              isDark
                                  ? 'settings.theme_dark'.tr()
                                  : 'settings.theme_light'.tr(),
                              style: theme.textTheme.bodySmall,
                            ),
                            value: isDark,
                            onChanged: _isSigningOut
                                ? null
                                : (_) =>
                                      context.read<ThemeCubit>().toggleTheme(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Divider(color: theme.colorScheme.outlineVariant),
                SizedBox(height: 16.h),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    side: BorderSide(
                      color: theme.colorScheme.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: ListTile(
                    enabled: !_isSigningOut,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    leading: CircleAvatar(
                      radius: 20.r,
                      backgroundColor: theme.colorScheme.error.withValues(
                        alpha: 0.14,
                      ),
                      child: Icon(
                        Icons.logout_rounded,
                        size: 20.sp,
                        color: theme.colorScheme.error,
                      ),
                    ),
                    title: Text(
                      'auth.logout'.tr(),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.error,
                      ),
                    ),
                    onTap: _isSigningOut ? null : _confirmAndSignOut,
                  ),
                ),
              ],
            ),
          ),
          if (_isSigningOut) ...[
            const ModalBarrier(dismissible: false, color: Colors.black45),
            Center(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 20.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      SizedBox(height: 12.h),
                      Text(
                        'auth.logging_out'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
