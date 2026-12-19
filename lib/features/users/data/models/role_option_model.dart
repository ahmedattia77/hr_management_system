class RoleOptionModel {
  const RoleOptionModel({
    required this.id,
    required this.name,
    required this.isFullAccess,
  });

  final String id;
  final String name;
  final bool isFullAccess;

  factory RoleOptionModel.fromJson(Map<String, dynamic> json) {
    return RoleOptionModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      isFullAccess: json['is_full_access'] == true,
    );
  }
}
