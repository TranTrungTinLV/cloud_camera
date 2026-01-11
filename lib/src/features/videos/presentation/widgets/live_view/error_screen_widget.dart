import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';

/// Widget hiển thị màn hình lỗi khi không tìm thấy thông tin thiết bị
class ErrorScreenWidget extends StatelessWidget {
  final VoidCallback? onBackPressed;

  const ErrorScreenWidget({super.key, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.of(context)!.mall_error_title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.of(context)!.device_not_found),
            ElevatedButton(onPressed: onBackPressed ?? () => Navigator.pop(context), child: Text(S.of(context)!.back)),
          ],
        ),
      ),
    );
  }
}
