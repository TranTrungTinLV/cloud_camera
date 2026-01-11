/// Entity cho người dùng được chia sẻ thiết bị
class SharedUserEntity {
  final String? email;
  final String? name;
  final DateTime? createdAt;
  final List<String>? permissions;

  SharedUserEntity({this.email, this.name, this.createdAt, this.permissions});

  SharedUserEntity copyWith({String? email, String? name, DateTime? createdAt, List<String>? permissions}) {
    return SharedUserEntity(
      email: email ?? this.email,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      permissions: permissions ?? this.permissions,
    );
  }
}
