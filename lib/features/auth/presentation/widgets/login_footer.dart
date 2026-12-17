import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(
          thickness: 0.8,
          color: colorScheme.outline.withValues(alpha: 0.5),
        ),
        SizedBox(height: 12.h),
        Text(
          'auth.powered_by'.tr(),
          style: TextStyle(
            fontSize: 11.5.sp,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
        SizedBox(height: 6.h),
        Opacity(
          opacity: isDark ? 0.9 : 1.0,
          child: Image.asset(
            'assets/images/login_image.png',
            height: 32.h,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}

class LoginBrandHeader extends StatelessWidget {
  const LoginBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/login_image.png',
          height: 200.h,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
        SizedBox(height: 18.h),
      ],
    );
  }
}
