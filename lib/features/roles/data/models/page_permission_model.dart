import 'package:hr_management_system/features/roles/domain/entities/page_permission_entity.dart';

class PagePermissionModel extends PagePermissionEntity {
  const PagePermissionModel({
    super.canView,
    super.canAdd,
    super.canEdit,
    super.canDelete,
  });

  factory PagePermissionModel.fromJson(Map<String, dynamic> json) {
    return PagePermissionModel(
      canView: _parseBool(json['view'] ?? json['can_view']),
      canAdd: _parseBool(json['add'] ?? json['can_add']),
      canEdit: _parseBool(json['edit'] ?? json['can_edit']),
      canDelete: _parseBool(json['delete'] ?? json['can_delete']),
    );
  }

  factory PagePermissionModel.fromEntity(PagePermissionEntity entity) {
    return PagePermissionModel(
      canView: entity.canView,
      canAdd: entity.canAdd,
      canEdit: entity.canEdit,
      canDelete: entity.canDelete,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'view': canView,
      'add': canAdd,
      'edit': canEdit,
      'delete': canDelete,
    };
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }
}
