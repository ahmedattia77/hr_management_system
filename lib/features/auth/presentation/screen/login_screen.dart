import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hr_management_system/core/theme/app_colors.dart';
import 'package:hr_management_system/core/theme/theme_cubit/theme_cubit.dart';
import 'package:hr_management_system/features/auth/presentation/widgets/login_footer.dart';
import 'package:hr_management_system/features/auth/presentation/widgets/login_form_section.dart';
import '../cubit/auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  Future<void> _toggleLanguage() async {
    final isArabic = context.locale.languageCode == 'ar';
    final nextLocale = isArabic ? const Locale('en') : const Locale('ar');
    await context.setLocale(nextLocale);
  }

  void _toggleTheme() {
    context.read<ThemeCubit>().toggleTheme();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message.tr())));
        } else if (state is AuthAuthenticated) {
          // BY DEFUALT ROUTING TO initial
          // becuase we use sreame for lesiting to authentication seasion
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                Expanded(
                  child: Text('auth.login'.tr(), textAlign: TextAlign.start),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: isLoading ? null : _toggleLanguage,
                      icon: Icon(
                        Icons.language,
                        size: 19.sp,
                        color: AppColors.wihte,
                      ),
                      label: Text(
                        isArabic ? 'EN' : 'عربي',
                        style: TextStyle(
                          color: AppColors.wihte,
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: isLoading ? null : _toggleTheme,
                      tooltip: isDark ? 'Light Mode' : 'Dark Mode',
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 21.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 16.h),
                  const LoginBrandHeader(),
                  LoginFormSection(
                    formKey: _formKey,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    obscurePassword: _obscurePassword,
                    isLoading: isLoading,
                    onTogglePassword: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    onSubmit: _submit,
                  ),
                  SizedBox(height: 40.h),
                  LoginFooter(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
