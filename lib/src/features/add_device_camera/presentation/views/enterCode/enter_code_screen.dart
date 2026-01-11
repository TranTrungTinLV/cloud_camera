import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/data/datasources/device_sharing.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EnterCodeScreen extends StatefulWidget {
  const EnterCodeScreen({super.key});

  @override
  State<EnterCodeScreen> createState() => _EnterCodeScreenState();
}

class _EnterCodeScreenState extends State<EnterCodeScreen> {
  final TextEditingController _codeController = TextEditingController();

  Future<void> _handleCheckParseAndAccept() async {
    final code = _codeController.text.trim();

    final localizetion = S.of(context);
    debugPrint("code:::$code");

    if (code.isEmpty) return;

    try {
      // 1. Check link
      final valid = await DeviceShareServiceRemoteDataSource.checkLink(code);
      if (!valid) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizetion!.invalid_link)));
        return;
      }

      // 2. Parse link
      final info = await DeviceShareServiceRemoteDataSource.parseLink(code);
      debugPrint("🔎 Parse link: $info");
      // 3. Accept share
      final success = await DeviceShareServiceRemoteDataSource.acceptShare(code);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizetion!.device_received_success)));
        Navigator.pop(context, true); // pop về màn trước, trả kết quả
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizetion!.receive_share_failed)));
      }
    } catch (e) {
      debugPrint("❌ Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${localizetion!.mall_error_title}: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    return Scaffold(
      appBar: CustomAppBar(title: localization.enter_code_share),

      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 30.sp),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10.h,
          children: [
            CustomTextFormField(
              label: localization.enter_code,
              color: AppTheme.lightTextColor,
              controller: _codeController,
            ),
            CustomBottom(onPressed: _handleCheckParseAndAccept, title: localization.confirm, vertical: 0.0),
          ],
        ),
      ),
    );
  }
}
