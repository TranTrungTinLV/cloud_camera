// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

/// Các events cho Device Pairing
abstract class DevicePairingEvent extends Equatable {
  const DevicePairingEvent();

  @override
  List<Object?> get props => [];
}

/// Event khởi tạo với QR data từ arguments
class ProcessQrDataEvent extends DevicePairingEvent {
  final String rawQrData;

  const ProcessQrDataEvent({required this.rawQrData});

  @override
  List<Object?> get props => [rawQrData];
}

/// Event bắt đầu quá trình pairing
class StartPairingEvent extends DevicePairingEvent {
  final int timeout;

  const StartPairingEvent({this.timeout = 120});

  @override
  List<Object?> get props => [timeout];
}

/// Event dừng quá trình pairing
class StopPairingEvent extends DevicePairingEvent {
  const StopPairingEvent();
}

/// Event timeout pairing
class PairingTimeoutEvent extends DevicePairingEvent {
  const PairingTimeoutEvent();
}
