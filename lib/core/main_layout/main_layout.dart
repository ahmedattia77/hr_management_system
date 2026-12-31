import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/core/main_layout/data/nav_destination.dart';
import 'package:hr_management_system/core/theme/app_colors.dart';
import 'package:hr_management_system/features/attendance/data/datasources/attendance_remote_datasource.dart';
import 'package:hr_management_system/features/attendance/presentation/cubit/attendance_cubit.dart';
import 'package:hr_management_system/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
import 'package:hr_management_system/features/employees/presentation/cubit/employees_cubit.dart';
import 'package:hr_management_system/features/employees/presentation/screens/employees_list_page.dart';
import 'package:hr_management_system/features/general_settings/data/datasources/settings_remote_datasource.dart';
import 'package:hr_management_system/features/general_settings/presentation/cubit/general_settings_cubit.dart';
import 'package:hr_management_system/features/general_settings/presentation/screens/general_settings_screen.dart';
import 'package:hr_management_system/features/general_settings/presentation/screens/holidays_screen.dart';
import 'package:hr_management_system/features/payroll_report/data/repo/payroll_repository_impl.dart';
import 'package:hr_management_system/features/payroll_report/presentation/cubit/payroll_cubit.dart';
import 'package:hr_management_system/features/payroll_report/presentation/screens/payroll_screen.dart';
import 'package:hr_management_system/features/roles/data/datasources/roles_remote_data_source.dart';
import 'package:hr_management_system/features/roles/data/repository/roles_repository_impl.dart';
import 'package:hr_management_system/features/roles/presentation/cubit/roles_cubit.dart';
import 'package:hr_management_system/features/roles/presentation/screen/roles_screen.dart';
import 'package:hr_management_system/features/settings/presentation/screen/settings_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key, required this.user});

  final UserEntity user;

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  late List<NavDestination> _destinations;

  @override
  void initState() {
    super.initState();
    _destinations = _buildDestinations();
    _currentIndex = _firstAllowedIndex();
  }

  @override
  void didUpdateWidget(covariant MainLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _destinations = _buildDestinations();
      if (_currentIndex >= _destinations.length ||
          !_destinations[_currentIndex].isAllowed) {
        _currentIndex = _firstAllowedIndex();
      }
    }
  }

  int _firstAllowedIndex() {
    final idx = _destinations.indexWhere((d) => d.isAllowed);
    return idx == -1 ? 0 : idx;
  }

  List<NavDestination> _buildDestinations() {
    final screens = <AppModule, Widget>{
      AppModule.employees: BlocProvider(
        create: (_) => EmployeesCubit()..loadEmployees(),
        child: EmployeesListPage(user: widget.user),
      ),

      // AppModule.attendance: BlocProvider<AttendanceCubit>(
      //   create: (_) => AttendanceCubit(
      //     AttendanceRemoteDataSource(Supabase.instance.client),
      //   )..loadAttendance(),
      //   child: AttendanceScreen(
      //     employees: [],
      //     user: widget.user),
      // ),
      AppModule.attendance: MultiBlocProvider(
        providers: [
          BlocProvider<AttendanceCubit>(
            create: (_) => AttendanceCubit(
              AttendanceRemoteDataSource(Supabase.instance.client),
            )..loadAttendance(),
          ),
          BlocProvider<EmployeesCubit>(
            create: (_) => EmployeesCubit()..loadAttendanceEmployeeOptions(),
          ),
        ],
        child: AttendanceScreen(employees: const [], user: widget.user),
      ),

      AppModule.payroll: BlocProvider<PayrollCubit>(
        create: (_) =>
            PayrollCubit(PayrollRepositoryImpl(Supabase.instance.client)),
        child: const PayrollScreen(),
      ),

      AppModule.generalSettings: SettingsScreen(
        user: widget.user,
        onRolesTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => RolesCubit(
                  RolesRepositoryImpl(
                    RolesRemoteDataSourceImpl(Supabase.instance.client),
                  ),
                )..loadRoles(),
                child: const RolesScreen(),
              ),
            ),
          );
        },
        onGeneralSettingsTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => GeneralSettingsCubit(
                  GeneralSettingsRemoteDatasource(Supabase.instance.client),
                )..loadAll(),
                child: GeneralSettingsScreen(user: widget.user),
              ),
            ),
          );
        },
        onHolidaysTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => GeneralSettingsCubit(
                  GeneralSettingsRemoteDatasource(Supabase.instance.client),
                )..loadAll(),
                child: HolidaysScreen(user: widget.user),
              ),
            ),
          );
        },
      ),
    };

    return buildNavDestinations(widget.user, screens: screens);
  }

  void _onTap(int index) {
    final destination = _destinations[index];
    final isSettings = destination.module == AppModule.generalSettings;
    if (!isSettings && !destination.isAllowed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('auth.no_module_permission'.tr())),
        );
      return;
    }
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final hasAnyAccess = _destinations.any((d) => d.isAllowed);
    if (!hasAnyAccess) {
      return Scaffold(body: Center(child: Text('auth.no_permissions'.tr())));
    }

    final safeIndex = _currentIndex.clamp(0, _destinations.length - 1);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: _destinations
            .map(
              (d) => d.isAllowed
                  ? d.screen
                  : _LockedModuleScreen(labelKey: d.labelKey),
            )
            .toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? AppColors.textPrimary : Colors.white,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: isDark ? Colors.white60 : Colors.black54,
        items: _destinations.map((d) {
          final baseIcon = Icon(d.icon);
          final baseActive = Icon(d.activeIcon);

          return BottomNavigationBarItem(
            icon: d.isAllowed ? baseIcon : _LockedNavIcon(child: baseIcon),
            activeIcon: d.isAllowed
                ? baseActive
                : _LockedNavIcon(child: baseActive),
            label: d.labelKey.tr(),
          );
        }).toList(),
      ),
    );
  }
}

class _LockedNavIcon extends StatelessWidget {
  const _LockedNavIcon({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Opacity(opacity: 0.45, child: child),
        Positioned(
          right: -6,
          top: -4,
          child: Icon(
            Icons.lock,
            size: 12,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ],
    );
  }
}

class _LockedModuleScreen extends StatelessWidget {
  const _LockedModuleScreen({required this.labelKey});

  final String labelKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, size: 48),
          const SizedBox(height: 12),
          Text(labelKey.tr(), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('auth.no_module_permission'.tr()),
        ],
      ),
    );
  }
}

class _ModulePlaceholder extends StatelessWidget {
  const _ModulePlaceholder({required this.labelKey});

  final String labelKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        labelKey.tr(),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    );
  }
}
