// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import '../../domain/entities/qr_pairing_config_entity.dart';

/// Model cho QR pairing config, xử lý JSON conversion
class QrPairingConfigModel extends QrPairingConfigEntity {
  const QrPairingConfigModel({super.qrCodeData, super.ssid, super.password, super.token, super.base64Image});

  /// Tạo model từ entity
  factory QrPairingConfigModel.fromEntity(QrPairingConfigEntity entity) {
    return QrPairingConfigModel(
      qrCodeData: entity.qrCodeData,
      ssid: entity.ssid,
      password: entity.password,
      token: entity.token,
      base64Image: entity.base64Image,
      // url: entity.url,
    );
  }

  /// Tạo model từ JSON string
  factory QrPairingConfigModel.fromJsonString(String jsonString) {
    try {
      final Map<String, dynamic> json = jsonDecode(jsonString);
      return QrPairingConfigModel(
        qrCodeData: jsonString,
        ssid: json['s']?.toString(),
        password: json['p']?.toString(),
        token: json['t']?.toString(),
        // url: json['url'] ?? 0,
      );
    } catch (e) {
      // Nếu không parse được JSON, trả về config với raw data
      return QrPairingConfigModel(qrCodeData: jsonString);
    }
  }

  /// Tạo model từ raw data (có thể là JSON, base64, hoặc plain text)
  factory QrPairingConfigModel.fromRawData(String rawData) {
    try {
      // Kiểm tra xem có phải JSON string không
      if (rawData.startsWith('{') && rawData.endsWith('}')) {
        return QrPairingConfigModel.fromJsonString(rawData);
      } else {
        // Thử decode base64
        try {
          base64Decode(rawData);
          // Nếu decode thành công, coi như base64 image
          return const QrPairingConfigModel(base64Image: null);
        } catch (e) {
          // Không phải base64, coi như plain text
          return QrPairingConfigModel(qrCodeData: rawData);
        }
      }
    } catch (e) {
      // Fallback: sử dụng raw data
      return QrPairingConfigModel(qrCodeData: rawData);
    }
  }

  /// Tạo model từ Map
  factory QrPairingConfigModel.fromMap(Map<String, dynamic> map) {
    return QrPairingConfigModel(
      qrCodeData: map['qrCodeData']?.toString(),
      ssid: map['ssid']?.toString(),
      password: map['password']?.toString(),
      token: map['token']?.toString(),
      // url: map['url'] ?? 0,
      base64Image: map['base64Image']?.toString(),
    );
  }

  /// Chuyển đổi model thành Map
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'qrCodeData': qrCodeData,
      'ssid': ssid,
      'password': password,
      'token': token,
      'base64Image': base64Image,
      // 'url': url,
    };
  }

  /// Chuyển đổi model thành JSON
  String toJson() => json.encode(toMap());

  /// Copy với các giá trị mới
  @override
  QrPairingConfigModel copyWith({
    String? qrCodeData,
    String? ssid,
    String? url,
    String? password,
    String? token,
    String? base64Image,
  }) {
    return QrPairingConfigModel(
      qrCodeData: qrCodeData ?? this.qrCodeData,
      ssid: ssid ?? this.ssid,
      password: password ?? this.password,
      token: token ?? this.token,
      // url: url ?? this.url,
      base64Image: base64Image ?? this.base64Image,
    );
  }
}
