// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

/// Entity đại diện cho cấu hình QR code pairing
class QrPairingConfigEntity extends Equatable {
  final String? qrCodeData;
  final String? ssid;
  final String? password;
  final String? token;

  final String? base64Image;

  const QrPairingConfigEntity({this.qrCodeData, this.ssid, this.password, this.token, this.base64Image});

  bool get isValid {
    // Nếu là pairing QR code chỉ cần token
    return (token?.isNotEmpty == true) || (ssid?.isNotEmpty == true && password?.isNotEmpty == true);
  }

  QrPairingConfigEntity copyWith({
    String? qrCodeData,
    String? ssid,
    String? password,
    String? token,
    String? base64Image,
  }) {
    return QrPairingConfigEntity(
      qrCodeData: qrCodeData ?? this.qrCodeData,

      ssid: ssid ?? this.ssid,
      password: password ?? this.password,
      token: token ?? this.token,
      base64Image: base64Image ?? this.base64Image,
    );
  }

  @override
  List<Object?> get props => [qrCodeData, ssid, password, token, base64Image];
}
