import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract final class ScreenUtilConfig {
  static const Size designSize = Size(375, 812);

  static Widget init({required Widget child}) {
    return ScreenUtilInit(
      designSize: designSize,
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) => child,
    );
  }
}
