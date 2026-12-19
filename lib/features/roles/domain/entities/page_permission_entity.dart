class PagePermissionEntity {
  const PagePermissionEntity({
    this.canView = false,
    this.canAdd = false,
    this.canEdit = false,
    this.canDelete = false,
  });

  final bool canView;
  final bool canAdd;
  final bool canEdit;
  final bool canDelete;

  bool get isAllSelected => canView && canAdd && canEdit && canDelete;

  bool get hasAnyPermission => canView || canAdd || canEdit || canDelete;

  PagePermissionEntity copyWith({
    bool? canView,
    bool? canAdd,
    bool? canEdit,
    bool? canDelete,
  }) {
    return PagePermissionEntity(
      canView: canView ?? this.canView,
      canAdd: canAdd ?? this.canAdd,
      canEdit: canEdit ?? this.canEdit,
      canDelete: canDelete ?? this.canDelete,
    );
  }

  PagePermissionEntity toggleAll(bool value) {
    return PagePermissionEntity(
      canView: value,
      canAdd: value,
      canEdit: value,
      canDelete: value,
    );
  }
}
