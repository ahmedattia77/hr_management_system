import '../../domain/entities/app_module.dart';
import '../../domain/entities/module_permission_entity.dart';

class ModulePermissionModel extends ModulePermissionEntity {
  const ModulePermissionModel({
    required super.module,
    super.canView,
    super.canCreate,
    super.canUpdate,
    super.canDelete,
  });

  factory ModulePermissionModel.fromJson(
    Map<String, dynamic> json, {
    AppModule? fallbackModule,
  }) {
    final resolvedModule =
        fallbackModule ?? AppModule.fromKey(json['module']?.toString() ?? '');
    if (resolvedModule == null) {
      throw ArgumentError('Unknown module in permission json: $json');
    }

    return ModulePermissionModel(
      module: resolvedModule,
      canView: (json['view'] ?? json['can_view']) as bool? ?? false,
      canCreate:
          (json['add'] ?? json['create'] ?? json['can_create']) as bool? ??
          false,
      canUpdate:
          (json['edit'] ?? json['update'] ?? json['can_update']) as bool? ??
          false,
      canDelete: (json['delete'] ?? json['can_delete']) as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'add': canCreate,
    'edit': canUpdate,
    'view': canView,
    'delete': canDelete,
  };
}
