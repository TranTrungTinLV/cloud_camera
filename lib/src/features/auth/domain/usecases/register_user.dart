import '../repositories/auth_repository.dart';

/// UseCase đăng ký người dùng mới
///
/// Lớp này xử lý logic nghiệp vụ cho việc đăng ký tài khoản mới
/// trong hệ thống.
class RegisterUser {
  final AuthRepository repository;

  /// Khởi tạo với repository để thao tác với nguồn dữ liệu
  RegisterUser(this.repository);
}
