import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';

/// Widget hiển thị khi không có camera nào được chọn
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localization.mutiple_tracking_title)),
      body: Center(child: Text(localization.no_cameras_available)),
    );
  }
}
