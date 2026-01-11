import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_now.dart';

class PrivacyZoneModel {
  final bool isSupported;
  final bool isEnabled;

  PrivacyZoneModel({required this.isSupported, required this.isEnabled});

  factory PrivacyZoneModel.fromXml(String xml) {
    final support = xml.contains('<Support>true</Support>');
    final enabled = xml.contains('<Enable>true</Enable>');
    return PrivacyZoneModel(isSupported: support, isEnabled: enabled);
  }

  PrivacyZone toEntity() => PrivacyZone(isSupported: isSupported, isEnabled: isEnabled);
}
