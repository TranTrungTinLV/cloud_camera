import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HumanFilterTrackingScreen extends StatefulWidget {
  const HumanFilterTrackingScreen({super.key});

  @override
  State<HumanFilterTrackingScreen> createState() => _HumanFilterTrackingScreenState();
}

class _HumanFilterTrackingScreenState extends State<HumanFilterTrackingScreen> {
  String? title;
  TuyaCameraModel? _device;
  late TuyaCameraBloc _tuyaCameraBloc;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tuyaCameraBloc = sl<TuyaCameraBloc>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      title = args?['title'] ?? '';
      if (args != null) {
        _device = args['device'] as TuyaCameraModel?;
      }
      _tuyaCameraBloc.add(GetDeviceByIdEvent(_device?.devId ?? ''));
      debugPrint("ket qua device tra ve $_device");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title!, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightPrimaryColor),
      ),
      body: Column(
        spacing: 14.h,
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 9.w),
            margin: EdgeInsets.only(left: 20.w, right: 20.w, top: 30.h, bottom: 16.h),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(9.r), color: Color(0xffD9D9D9)),
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.r), color: Colors.white),
              padding: EdgeInsetsGeometry.all(8.sp),
              height: 80.h,
              child: SizedBox(width: 60.w, child: Image.asset('assets/images/camera-dome/camera-dome-0.png')),
            ),
          ),
        Container()


        ],
      ),
    );
  }
}
