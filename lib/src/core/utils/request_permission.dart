import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

Future<bool> requestPermission({required Permission permission}) async {
  final status = await permission.status;
   if (!Platform.isAndroid) {
    return true; // iOS coi như đã được phép
  }

  if (status.isGranted) {
    return true;
  }

  final result = await permission.request();
  return result.isGranted;
}
