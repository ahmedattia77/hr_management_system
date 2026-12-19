# HR Management System (Flutter + Supabase)

Mobile HR management application built with Flutter and Supabase, featuring role-based access control and scoped state management.

## Demo Video

<!-- Drag & drop your .mp4 on GitHub editor and paste the generated link here -->
<!-- <video src="" controls width="320"></video> -->
https://github.com/user-attachments/assets/f1294256-540b-476e-9e65-238d55e4febb

<!-- Or use a clickable thumbnail for YouTube / Google Drive -->
<!-- [![Watch the Demo](assets/demo_thum


bnail.png)](YOUR_VIDEO_LINK) -->

## Implemented Features

- **Authentication & Routing:** Login flow, `AuthGate` session checks, and `AppRouter` (`MaterialPageRoute`).
- **Roles:** Dynamic role loading (`RoleOptionModel`, `RoleDropdownField`) for role-based access control.
- **Users Management (CRUD):** Listing in `UsersScreen` (`SystemUserTile`), creation via `AddAdminUserScreen` and Supabase Edge Function (`create-admin-user`), editing via `EditUserDialog`, and deletion flows.
- **Localization & Themeing  Dark and night & Responsive UI:** Arabic/English via `easy_localization` and responsive layout via `flutter_screenutil`.

## Architecture & File Structure

Feature-first layout with per-screen `BlocProvider` injection and `Cubit` using `sealed` states (`CreateAdminUserState`):

```text
lib/
├── core/
│   └── routing&
│       ├── app_routes.dart
│       ├── app_router.dart
│       └── auth_gate.dart
└── features/
    └──lib/
├── core/
│   ├── routing/
│   │   ├── app_routes.dart
│   │   ├── app_router.dart
│   │   └── auth_gate.dart
│   └── theme/
└── features/
    ├── auth/
    ├── roles/
    │   ├── data/
    │   │   ├── datasources/
    │   │   ├── models/
    │   │   └── repository/
    │   ├── domain/
    │   │   ├── entities/
    │   │   └── repositories/
    │   └── presentation/
    │       └── cubit/
    └── users/
        ├── data/
        │   ├── datasources/
        │   │   └── users_remote_datasource.dart
        │   └── models/
        │       ├── role_option_model.dart
        │       └── system_user_model.dart
        └── presentation/
            ├── cubit/
            │   ├── create_admin_user_cubit.dart
            │   └── create_admin_user_state.dart
            ├── screens/
            │   ├── add_admin_user_screen.dart
            │   └── users_screen.dart
            └── widgets/
                ├── edit_user_dialog.dart
                ├── role_dropdown_field.dart
                └── system_user_tile.dart
