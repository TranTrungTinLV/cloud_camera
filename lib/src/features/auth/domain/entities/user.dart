/// -------------------------------------------------------------------------
/// 📁 File: user.dart
///
/// ✅ Mục đích:
/// Entity đại diện cho một người dùng trong domain.
///
/// ✅ Thuộc tính:
/// - `id`: định danh duy nhất.
/// - `name`: tên người dùng.
/// - `email`: email tài khoản.
/// - `profilePicture`: ảnh đại diện (nếu có).
/// -------------------------------------------------------------------------
class User {
  final String id; //là uid trong tuya
  final String? name;
  final String email;
  final String? phone;
  final String? countryCode;
  final String? profilePicture;
  final String? sessionId; // là SID trong tuya
  final String? token;

  User({
    required this.id,
    this.phone,
    this.name,
    required this.email,
    this.profilePicture,
    this.countryCode,
    this.sessionId,
    this.token,
  });
  User copyWith({
    String? name,
    String? email,
    String? phone,
    String? countryCode,
    String? profilePicture,
    String? sessionId,
    String? token,
  }) {
    return User(
      id: id, // giữ nguyên ID
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      countryCode: countryCode ?? this.countryCode,
      profilePicture: profilePicture ?? this.profilePicture,
      sessionId: sessionId ?? this.sessionId,
      token: token ?? this.token,
    );
  }

  factory User.empty() {
    return User(
      id: '',
      name: null,
      email: '',
      phone: null,
      countryCode: null,
      profilePicture: null,
      sessionId: null,
      token: null,
    );
  }
}
