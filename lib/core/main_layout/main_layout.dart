import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hr_management_system/core/main_layout/data/nav_destination.dart';
import 'package:hr_management_system/core/theme/app_colors.dart';
import 'package:hr_management_system/features/auth/domain/entities/app_module.dart';
import 'package:hr_management_system/features/auth/domain/entities/user_entity.dart';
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
  late List<NavDestination> _navItems = _initNavItems();

  @override
  void didUpdateWidget(covariant MainLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      _navItems = _initNavItems();
      if (_currentIndex >= _navItems.length) {
        _currentIndex = 0;
      }
    }
  }

  List<NavDestination> _initNavItems() {
    final screens = <AppModule, Widget>{
      for (final module in AppModule.values)
        module: _ModulePlaceholder(labelKey: 'navigation.${module.key}'),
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
                child: RolesScreen(),
              ),
            ),
          );
        },
      ),
    };

    return buildAllowedNavItems(widget.user, screens: screens);
  }

  @override
  Widget build(BuildContext context) {
    if (_navItems.isEmpty) {
      return Scaffold(body: Center(child: Text('auth.no_permissions'.tr())));
    }

    final safeIndex = _currentIndex.clamp(0, _navItems.length - 1);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: _navItems.map((e) => e.screen).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: isDark ? AppColors.textPrimary : Colors.white,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: isDark ? Colors.white60 : Colors.black54,
        items: _navItems
            .map(
              (item) => BottomNavigationBarItem(
                icon: Icon(item.icon),
                activeIcon: Icon(item.activeIcon),
                label: item.labelKey.tr(),
              ),
            )
            .toList(),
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
