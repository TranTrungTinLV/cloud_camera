import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QRCodeDeviceScreen extends StatefulWidget {
  const QRCodeDeviceScreen({super.key});

  @override
  State<QRCodeDeviceScreen> createState() => _QRCodeDeviceScreenState();
}

class _QRCodeDeviceScreenState extends State<QRCodeDeviceScreen> {
  late String? title;
  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    title = args?['title'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title!, style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
      ),
      body: Center(child: Text('QR Code Device Screen')),
    );
  }
}
