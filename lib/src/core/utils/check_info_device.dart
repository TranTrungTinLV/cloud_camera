import 'dart:io';

import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:device_frame/device_frame.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';

Future<void> checkInfoDevice() async {
  try {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
    setItem(KeyStorage.infoDevice, androidInfo.model);
    debugPrint('Running on ${androidInfo.model}');
  } catch (e) {
    debugPrint('Error getting device info: $e');
    setItem(KeyStorage.infoDevice, 'Unknown Device');
  }
}

DeviceInfo mapModelToDevice(String? model) {
  if (model == null) return _defaultDevice();

  final modelLower = model.toLowerCase();

  // So sánh theo identifier hoặc name (gần giống)
  return Devices.all.firstWhere(
    (device) =>
        device.identifier.name.toLowerCase().contains(modelLower) || // ✅ fix ở đây
        device.name.toLowerCase().contains(modelLower),
    orElse: _defaultDevice,
  );
}

DeviceInfo _defaultDevice() => Platform.isAndroid ? Devices.android.samsungGalaxyA50 : Devices.ios.iPhone13;
