# HR Management System (Flutter + Supabase)

Mobile HR management application built with Flutter and Supabase, featuring role-based access control and scoped state management.
## Database Schema (ERD)
<img width="566" height="511" alt="supabase-schema-knnzcylygnumbrecugvt (1)" src="https://github.com/user-attachments/assets/849d2870-b364-48ea-946d-a2535efa4eb6" />

## Database Functions & RLS Security

### Supabase Functions (`public` schema)
- **`get_attendance_employee_options`** (`SECURITY DEFINER`): Returns `(id, full_name, department_name)` via a `LEFT JOIN` between `employees` and `departments` so attendance users can resolve employee names/departments safely without exposing the full `employees` table.
- **`has_permission`** (`SECURITY DEFINER`): Checks whether the authenticated user has a specific module/action permission.
- **`has_role_permission`** (`SECURITY DEFINER`): Evaluates role-level module/action permissions for RLS policies (`USING` / `WITH CHECK`).
- **`is_holiday_date`** (`SECURITY DEFINER`): Checks whether a given date is an official/configured holiday.
- **`prevent_attendance_on_holiday`** (`TRIGGER`, `SECURITY DEFINER`): Blocks inserting/recording attendance entries on holiday dates at the database layer.
- **`resolve_login_email`** (`SECURITY DEFINER`): Resolves a login identifier (e.g., username/code) to an email during sign-in without exposing user records publicly.
- **`set_updated_at`** (`TRIGGER`, `SECURITY INVOKER`): Automatically updates `updated_at` timestamps on row modifications.
- **`get_payroll_report_page`** (`SECURITY DEFINER`): Calculates and returns paginated monthly payroll reports (base salary using a 30-day standard, attendance/absent days, overtime/deduction hours and amounts, and net salary) with built-in authentication and RBAC checks (is_full_access or permissions.payroll.view) to prevent unauthorized access.

### Row-Level Security (RLS) by Role & Permissions
- Access is enforced per **Role** and **Module + Action** (`view`, `create`, `update`, `delete`) inside PostgreSQL policies rather than relying only on Flutter UI guards.
- **`UPDATE` policies** verify both existing rows (`USING`) and resulting rows (`WITH CHECK`) so unauthorized edits or scope changes are rejected.
- **Least-privilege lookups:** Users with only `attendance` permissions do not get broad `SELECT` access to `employees`; they read only the minimal lookup projection returned by `get_attendance_employee_options`.



## Demo Video (attendance)

https://github.com/user-attachments/assets/6c9fe1b1-c348-4cb0-9297-438f7cf9cc47

## Demo Video (payroll report)

https://github.com/user-attachments/assets/dbb7e011-c699-42df-b438-fa502ec0799f



<!-- Or use a clickable thumbnail for YouTube / Google Drive -->
<!-- [![Watch the Demo](assets/demo_thumbnail.png)](YOUR_VIDEO_LINK) -->

## Implemented Features

- **Authentication & Routing:** Login flow, `AuthGate` session checks, and `AppRouter` (`MaterialPageRoute`).
- **Roles:** Dynamic role loading (`RoleOptionModel`, `RoleDropdownField`) for role-based access control.
- **Users Management (CRUD):** Listing in `UsersScreen` (`SystemUserTile`), creation via `AddAdminUserScreen` and Supabase Edge Function (`create-admin-user`), editing via `EditUserDialog`, and deletion flows.
- **Employees Management:** Employee CRUD, department linking (`departments(id, name)`), search/filtering, and `EmployeesCubit` / `EmployeesState` with cached lookup options (`EmployeeLookupOption`).
- **Attendance Management:** Date-range filtering, search by employee name & department, CRUD via `AttendanceScreen` / `AttendanceFormScreen` / `AttendanceTableSection` with `FloatingActionButton`, Excel import/export (`AttendanceExcelService`, `AttendanceImportSummaryDialog`), and RLS-safe lookup via `get_attendance_employee_options` RPC.
- **Leaves Management:** Leave request workflows, status tracking, and permission-gated actions.
- **General Settings:** System/app configuration and preferences synced with backend state.
- **Localization & Themeing Dark and night & Responsive UI:** Arabic/English via `easy_localization`, light/dark theme support, and responsive layout via `flutter_screenutil`.

## Architecture & File Structure

Feature-first layout with per-screen `BlocProvider` injection and `Cubit` using `sealed` states (`CreateAdminUserState`):

```text
lib/
├── core/
│   ├── routing/
│   │   ├── app_routes.dart
│   │   ├── app_router.dart
│   │   └── auth_gate.dart
│   └── theme/
└── features/
    ├── attendance/
    │   ├── data/
    │   │__ presentation    
    │   │       
    │   └── presentation/
    │       ├── cubit/
    │       │   ├── attendance_cubit.dart
    │       │   └── attendance_state.dart
    │       ├── screens/
    │       │   ├── attendance_form_screen.dart
    │       │   └── attendance_screen.dart
    │       └── widgets/
    │           ├── attendance_actions_bar.dart
    │           ├── attendance_excel_service.dart
    │           ├── attendance_filter_bar.dart
    │           ├── attendance_import_summary_dialog.dart
    │           └── attendance_table_section.dart
    ├── auth/
    ├── employees/
    │   ├── data/
    │   │   ├── datasources/
    │   │   │   └── employees_remote_datasource.dart
    │   │   └── model/
    │   │       └── employee_model.dart
    │   └── presentation/
    │       └── cubit/
    │           ├── employees_cubit.dart
    │           └── employees_state.dart
    ├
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
    ├── settings/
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
