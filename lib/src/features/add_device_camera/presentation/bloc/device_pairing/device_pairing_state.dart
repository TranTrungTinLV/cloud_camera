// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

import '../../../domain/entities/device_pairing_entity.dart';
import '../../../domain/entities/qr_pairing_config_entity.dart';

/// Các states cho Device Pairing
abstract class DevicePairingState extends Equatable {
  const DevicePairingState();

  @override
  List<Object?> get props => [];
}

/// State khởi tạo
class DevicePairingInitial extends DevicePairingState {
  const DevicePairingInitial();
}

/// State đang xử lý QR data
class ProcessingQrData extends DevicePairingState {
  const ProcessingQrData();
}

/// State đã xử lý xong QR data
class QrDataProcessed extends DevicePairingState {
  final QrPairingConfigEntity qrConfig;

  const QrDataProcessed({required this.qrConfig});

  @override
  List<Object?> get props => [qrConfig];
}

/// State lỗi xử lý QR data
class QrDataProcessError extends DevicePairingState {
  final String errorMessage;

  const QrDataProcessError({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}

/// State đang pairing
class DevicePairingInProgress extends DevicePairingState {
  final QrPairingConfigEntity qrConfig;
  final PairingStatus status;
  final String? statusMessage;

  const DevicePairingInProgress({required this.qrConfig, required this.status, this.statusMessage});

  @override
  List<Object?> get props => [qrConfig, status, statusMessage];
}

/// State pairing thành công
class DevicePairingSuccess extends DevicePairingState {
  final String deviceId;
  final String deviceName;
  final String? iconUrl;

  const DevicePairingSuccess({required this.deviceId, required this.deviceName, this.iconUrl});

  @override
  List<Object?> get props => [deviceId, deviceName, iconUrl];
}

/// State pairing thất bại
class DevicePairingFailure extends DevicePairingState {
  final String errorMessage;
  final QrPairingConfigEntity? qrConfig;

  const DevicePairingFailure({required this.errorMessage, this.qrConfig});

  @override
  List<Object?> get props => [errorMessage, qrConfig];
}
