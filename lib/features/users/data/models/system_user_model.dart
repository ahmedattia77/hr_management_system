class SystemUserModel {
  const SystemUserModel({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    required this.roleId,
    required this.isActive,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String username;
  final String email;
  final String roleId;
  final bool isActive;
  final DateTime? createdAt;

  factory SystemUserModel.fromJson(Map<String, dynamic> json) {
    final createdRaw = json['created_at']?.toString();
    return SystemUserModel(
      id: (json['id'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      roleId: (json['role_id'] ?? '').toString(),
      isActive: json['is_active'] == true,
      createdAt: createdRaw != null ? DateTime.tryParse(createdRaw) : null,
    );
  }
}
