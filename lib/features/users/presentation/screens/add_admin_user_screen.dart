import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/models/role_option_model.dart';
import '../cubit/create_admin_user_cubit.dart';
import '../cubit/create_admin_user_state.dart';
import '../widgets/role_dropdown_field.dart';

class AddAdminUserScreen extends StatefulWidget {
  const AddAdminUserScreen({super.key});

  @override
  State<AddAdminUserScreen> createState() => _AddAdminUserScreenState();
}

class _AddAdminUserScreenState extends State<AddAdminUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _selectedRoleId;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  List<RoleOptionModel> _extractRoles(CreateAdminUserState state) {
    return switch (state) {
      CreateAdminUserInitial() => const [],
      CreateAdminUserLoadingRoles() => const [],
      CreateAdminUserRolesLoaded(:final roles) => roles,
      CreateAdminUserSubmitting(:final roles) => roles,
      CreateAdminUserSuccess(:final roles) => roles,
      CreateAdminUserActionSuccess(:final roles) => roles,
      CreateAdminUserError(:final roles) => roles,
    };
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final roleId = _selectedRoleId;
    if (roleId == null || roleId.isEmpty) return;

    context.read<CreateAdminUserCubit>().submit(
      fullName: _fullNameController.text,
      username: _usernameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      roleId: roleId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('users.add_admin_title'.tr())),
      body: BlocConsumer<CreateAdminUserCubit, CreateAdminUserState>(
        listener: (context, state) {
          if (state is CreateAdminUserSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('users.messages.created_success'.tr())),
            );
            Navigator.of(context).pop(state.user);
          } else if (state is CreateAdminUserError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final roles = _extractRoles(state);
          final isLoadingRoles = state is CreateAdminUserLoadingRoles;
          final isSubmitting = state is CreateAdminUserSubmitting;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _fullNameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'users.full_name'.tr(),
                          hintText: 'users.full_name_hint'.tr(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'users.errors.required_field'.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      TextFormField(
                        controller: _usernameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'users.username'.tr(),
                          hintText: 'users.username_hint'.tr(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'users.errors.required_field'.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'users.email'.tr(),
                          hintText: 'users.email_hint'.tr(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) {
                            return 'users.errors.required_field'.tr();
                          }
                          if (!trimmed.contains('@') ||
                              !trimmed.contains('.')) {
                            return 'users.errors.invalid_email'.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            isSubmitting ? null : _onSubmit(),
                        decoration: InputDecoration(
                          labelText: 'users.password'.tr(),
                          hintText: 'users.password_hint'.tr(),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                        ),
                        validator: (value) {
                          final text = value ?? '';
                          if (text.isEmpty) {
                            return 'users.errors.required_field'.tr();
                          }
                          if (text.length < 6) {
                            return 'users.errors.password_min_length'.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),
                      RoleDropdownField(
                        roles: roles,
                        selectedRoleId: _selectedRoleId,
                        isLoading: isLoadingRoles,
                        onChanged: (value) {
                          setState(() => _selectedRoleId = value);
                        },
                        onRetry: () {
                          context.read<CreateAdminUserCubit>().loadRoles();
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'users.errors.required_field'.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 22.h),
                      SizedBox(
                        height: 48.h,
                        child: FilledButton(
                          onPressed: isSubmitting ? null : _onSubmit,
                          child: isSubmitting
                              ? SizedBox(
                                  width: 22.r,
                                  height: 22.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : Text('users.save'.tr()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
