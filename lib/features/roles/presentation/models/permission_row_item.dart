class PermissionRowItem {
  PermissionRowItem({
    required this.moduleKey,
    required this.titleKey,
    this.canView = false,
    this.canAdd = false,
    this.canEdit = false,
    this.canDelete = false,
  });

  final String moduleKey;
  final String titleKey;
  bool canView;
  bool canAdd;
  bool canEdit;
  bool canDelete;

  bool get isFullAccess => canView && canAdd && canEdit && canDelete;

  void setAll(bool value) {
    canView = value;
    canAdd = value;
    canEdit = value;
    canDelete = value;
  }
}
