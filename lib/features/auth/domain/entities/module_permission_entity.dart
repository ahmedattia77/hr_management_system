import 'app_module.dart';

enum PermissionAction { view, create, update, delete }

class ModulePermissionEntity {
  final AppModule module;
  final bool canView;
  final bool canCreate;
  final bool canUpdate;
  final bool canDelete;

  const ModulePermissionEntity({
    required this.module,
    this.canView = false,
    this.canCreate = false,
    this.canUpdate = false,
    this.canDelete = false,
  });

  const ModulePermissionEntity.all(this.module)
    : canView = true,
      canCreate = true,
      canUpdate = true,
      canDelete = true;

  const ModulePermissionEntity.none(this.module)
    : canView = false,
      canCreate = false,
      canUpdate = false,
      canDelete = false;

  bool allows(PermissionAction action) {
    return switch (action) {
      PermissionAction.view => canView,
      PermissionAction.create => canCreate,
      PermissionAction.update => canUpdate,
      PermissionAction.delete => canDelete,
    };
  }

  ModulePermissionEntity copyWith({
    bool? canView,
    bool? canCreate,
    bool? canUpdate,
    bool? canDelete,
  }) {
    return ModulePermissionEntity(
      module: module,
      canView: canView ?? this.canView,
      canCreate: canCreate ?? this.canCreate,
      canUpdate: canUpdate ?? this.canUpdate,
      canDelete: canDelete ?? this.canDelete,
    );
  }
}
