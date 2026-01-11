import 'package:equatable/equatable.dart';

class MultiCameraViewItem extends Equatable {
  final String deviceId;
  final int lensIndex;
  final String lensName;
  final int? lensType;

  const MultiCameraViewItem({
    required this.deviceId,
    required this.lensIndex,
    required this.lensName,
    this.lensType,
  });

  @override
  List<Object?> get props => [deviceId, lensIndex, lensName, lensType];
}
