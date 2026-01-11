/// -------------------------------------------------------------------------
/// 📁 modify_device_password_screen.dart
///
/// ✅ Mục đích:
/// Màn hình cho phép người dùng đổi mật khẩu thiết bị.
///
/// ✅ Flow:
/// - Nhận title từ arguments.
/// - Nhập mật khẩu cũ, mật khẩu mới và xác nhận lại.
/// - Hiển thị ghi chú về yêu cầu độ dài & ký tự hợp lệ.
/// - Nút "Lưu" nằm dưới cùng.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_password/device_password_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ModifyDevicePasswordScreen extends StatefulWidget {
  const ModifyDevicePasswordScreen({super.key});

  @override
  State<ModifyDevicePasswordScreen> createState() => _ModifyDevicePasswordScreenState();
}

class _ModifyDevicePasswordScreenState extends State<ModifyDevicePasswordScreen> {
  final oldPassController = TextEditingController();
  final newPassController = TextEditingController();
  final confirmController = TextEditingController();
  String? title;
  String? deviceId;
  late TuyaCameraEntity devices;
  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args != null) {
      devices = args['device'] as TuyaCameraEntity;
      title = args['title'];
      deviceId = devices.devId;
      debugPrint('deviceIDddd $deviceId');
    }
  }

  @override
  void dispose() {
    oldPassController.dispose();
    newPassController.dispose();
    confirmController.dispose();
    // TODO: implement dispose
    super.dispose();
  }

  void _submit() {
    final oldPass = oldPassController.text.trim();
    final newPass = newPassController.text.trim();
    final confirm = confirmController.text.trim();

    if (newPass != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context)!.passwords_not_match)));
      return;
    }

    if (deviceId == null || deviceId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context)!.miss_devId)));
      return;
    }

    context.read<DevicePasswordBloc>().add(SubmitPasswordChange(deviceId!, oldPass, newPass));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;

    return BlocConsumer<DevicePasswordBloc, DevicePasswordState>(
      listener: (context, state) {
        if (state is PasswordSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context)!.password_changed_success)));
          Navigator.pop(context);
        } else if (state is PasswordFailure) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
            iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            scrollDirection: Axis.vertical,

            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  spacing: 20.sp,
                  children: [
                    SizedBox(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.h),
                      color: Theme.of(context).cardColor,
                      child: CustomTextFormField(
                        controller: oldPassController,
                        color: AppTheme.lightTextColor,
                        label: localizations.old_password,
                        isPassword: true,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.h),
                      color: Theme.of(context).cardColor,
                      child: CustomTextFormField(
                        controller: newPassController,
                        color: AppTheme.lightTextColor,
                        label: localizations.new_password,
                        isPassword: true,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.h),
                      color: Theme.of(context).cardColor,
                      child: CustomTextFormField(
                        controller: confirmController,
                        color: AppTheme.lightTextColor,
                        label: localizations.confirm_new_password,
                        isPassword: true,
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                      child: Column(
                        spacing: 14.sp,
                        children: [
                          Text(textAlign: TextAlign.justify, localizations.info_1),
                          Text(textAlign: TextAlign.justify, localizations.info_2),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 100.h), // 👈 đẩy nút xuống
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: CustomBottom(
                    onPressed: state is PasswordLoading ? null : () => _submit(),
                    title: localizations.save,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
