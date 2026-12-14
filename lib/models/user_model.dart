class UserModel {
  final String id;
  final String name;
  final String role;
  final bool isHost;

  UserModel({
    required this.id,
    required this.name,
    required this.role,
    this.isHost = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'isHost': isHost,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    role: json['role'] as String? ?? 'Other',
    isHost: json['isHost'] as bool? ?? false,
  );
}
