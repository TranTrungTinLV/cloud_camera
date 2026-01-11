import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:camera_app/src/app.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ShareService {
  static final ShareService _instance = ShareService._internal();
  factory ShareService() => _instance;
  ShareService._internal();

  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  static const MethodChannel _channel = MethodChannel('device_share_link_channel');

  bool _isHandling = false;

  void initDeepLinks() {
    _appLinks = AppLinks();

    // 1. Xử lý link khi App đang chạy (Background/Foreground)
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleShareLink(uri);
    });

    // 2. Xử lý link khi App bị đóng hoàn toàn (Cold Start)
    _checkInitialLink();
  }

  Future<void> _checkInitialLink() async {
    final uri = await _appLinks.getInitialLink();
    if (uri != null) _handleShareLink(uri);
  }

  void _handleShareLink(Uri uri) async {
    // Chấp nhận cả link từ host (Universal Link) và scheme (Deep Link)
    bool isShareHost = uri.host == 'app-share-sg.ismartlife.me';
    bool isCustomScheme = uri.scheme == 'foursgencameraiot';

    // Tuya có thể gửi code qua tham số 'code' hoặc 'shareId' tùy phiên bản
    String? invitationCode = uri.queryParameters['code'] ?? uri.queryParameters['shareId'];

    if ((isShareHost || isCustomScheme) && invitationCode != null && invitationCode.isNotEmpty) {
      if (_isHandling) return;
      _isHandling = true;

      debugPrint('🔔 [ShareService] Bắt được link: ${uri.toString()}');
      debugPrint('🔔 [ShareService] Mã mời: $invitationCode');

      try {
        // 1. Lấy thông tin thiết bị từ Native (để hiện tên lên popup)
        final deviceInfo = await _getShareCodeInfo(invitationCode);

        // 2. Hiển thị popup xác nhận cho người dùng
        await _showAcceptSharePopup(invitationCode, deviceInfo);
      } catch (e) {
        debugPrint('❌ [ShareService] Lỗi xử lý link chia sẻ: $e');
      } finally {
        _isHandling = false;
      }
    }
  }

  Future<Map<String, dynamic>?> _getShareCodeInfo(String code) async {
    try {
      final result = await _channel.invokeMethod('getShareCodeInfo', {'code': code});
      return Map<String, dynamic>.from(result);
    } catch (e) {
      debugPrint('❌ [ShareService] Lỗi lấy thông tin mã chia sẻ: $e');
      return null;
    }
  }

  Future<void> _showAcceptSharePopup(String code, Map<String, dynamic>? deviceInfo) async {
    final context = navigatorKey.currentContext;
    if (context == null) return;

    String deviceName = deviceInfo?['resName'] ?? deviceInfo?['nickName'] ?? 'Thiết bị mới';

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          title: Text('Nhận chia sẻ thiết bị', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bạn nhận được lời mời chia sẻ thiết bị:'),
              SizedBox(height: 12.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  deviceName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.getPrimaryColor(context),
                    fontSize: 18.sp,
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              const Text('Bạn có đồng ý nhận quyền truy cập vào thiết bị này không?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Để sau', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.getPrimaryColor(context),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
              ),
              onPressed: () {
                Navigator.pop(context);
                _confirmTuyaShare(code);
              },
              child: const Text('Xác nhận', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmTuyaShare(String code) async {
    try {
      final success = await _channel.invokeMethod('acceptShare', {'code': code});
      if (success == true) {
        debugPrint('✅ [ShareService] Chấp nhận chia sẻ thành công');
        _showSuccessToast('Đã chấp nhận chia sẻ thiết bị thành công!');
      }
    } catch (e) {
      debugPrint('❌ [ShareService] Lỗi khi chấp nhận chia sẻ: $e');
      _showErrorToast('Không thể chấp nhận chia sẻ. Vui lòng kiểm tra lại liên kết hoặc thử lại sau.');
    }
  }

  void _showSuccessToast(String message) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.green));
  }

  void _showErrorToast(String message) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
