import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// UseCase hoàn tất quá trình đăng ký người dùng mới
///
/// Lớp này xử lý logic nghiệp vụ cho việc hoàn tất đăng ký tài khoản mới
/// trong hệ thống bằng cách kết hợp tất cả thông tin đã thu thập được
class CompleteRegistration {
  final AuthRepository repository;

  /// Khởi tạo với repository để thao tác với nguồn dữ liệu
  CompleteRegistration(this.repository);

  /// Gọi repository để hoàn tất quá trình đăng ký với đầy đủ thông tin
  ///
  /// [email] - Email đã đăng ký
  /// [otp] - Mã OTP đã xác thực
  /// [name] - Tên người dùng
  /// [password] - Mật khẩu tài khoản
  Future<User> call({required String email, required String otp, required String countryCode, required String password}) {
    return repository.completeRegistration(email: email, otp: otp, countryCode: countryCode, password: password);
  }
}
