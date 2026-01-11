import 'package:camera_app/src/app.dart';
import 'package:camera_app/src/config/bloc_observer.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/features/tuya_camera/services/share_link_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

void main() async {
  Bloc.observer = MyBlocObserver();
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies(); // gọi khởi tạo dependencies
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  // 🔗 Khởi tạo listener Deep Link cho việc chia sẻ thiết bị
  ShareService().initDeepLinks();

  // Đảm bảo status bar luôn hiển thị (không bị che)
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  // Cấu hình style cho status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // Màu nền status bar
      statusBarIconBrightness: Brightness.dark, // Icon màu tối (cho nền sáng)
      statusBarBrightness: Brightness.light, // iOS: nội dung status bar
      systemNavigationBarColor: Colors.transparent, // Navigation bar
    ),
  );

  runApp(MyApp());
}
