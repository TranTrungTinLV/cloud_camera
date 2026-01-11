import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/data/datasources/device_sharing.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

class SharingPermissionScreen extends StatelessWidget {
  const SharingPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SharingPermissionScreenContent();
  }
}

class _SharingPermissionScreenContent extends StatefulWidget {
  const _SharingPermissionScreenContent();

  @override
  State<_SharingPermissionScreenContent> createState() => _SharingPermissionScreenContentState();
}

class _SharingPermissionScreenContentState extends State<_SharingPermissionScreenContent> {
  static const MethodChannel _channel = MethodChannel('device_share_link_channel');

  TuyaCameraModel? _device;
  final GlobalKey _qrKey = GlobalKey();
  int? remainingCount;

  List<Map<String, dynamic>> _receivers = [];
  bool _loadingReceivers = false;

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler(_onNativeCall);
  }

  List<Map<String, dynamic>> receivers = [];
  List<Map<String, dynamic>> sharerDevice = [];
  bool loadingSharerInfo = false;
  bool loadingReceivers = false;

  // 🔒 Cờ để ngăn gọi nhiều lần
  bool _hasInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ Chỉ gọi 1 lần duy nhất
    if (_hasInitialized) {
      debugPrint("⏭️ [didChangeDependencies] Already initialized, skipping...");
      return;
    }

    debugPrint("🔄 [didChangeDependencies] CALLED at ${DateTime.now().toIso8601String()}");
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _device = args?['device'] as TuyaCameraModel?;

    if (_device != null) {
      _hasInitialized = true;
      debugPrint("🔄 [didChangeDependencies] Calling _fetchSharerInfo");
      _fetchSharerInfo();
      // Nếu hỗ trợ → tiếp tục
      debugPrint("🔄 [didChangeDependencies] Calling _fetchCountSharing");
      _fetchCountSharing();
      debugPrint("🔄 [didChangeDependencies] Calling _loadReceiversViaApi");
      _loadReceiversViaApi();
      debugPrint("🔄 [didChangeDependencies] Calling _checkSupportShare");
      _checkSupportShare(S.of(context)!);
    }
  }

  Future<void> _checkSupportShare(S localization) async {
    if (_device == null) return;
    final supported = await DeviceShareServiceRemoteDataSource.isSupportDeviceShare(resId: _device!.devId, resType: 1);

    if (!supported) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(localization.device_not_support_sharing), backgroundColor: Colors.red));
      }
      return;
    }
  }

  Future<void> _loadReceiversViaApi() async {
    debugPrint("📞 [_loadReceiversViaApi] CALLED at ${DateTime.now().toIso8601String()}");
    if (_device == null) return;
    setState(() {
      _loadingReceivers = true;
    });
    try {
      debugPrint("📞 [_loadReceiversViaApi] Calling DeviceShareServiceRemoteDataSource.getReceivers");
      final res = await DeviceShareServiceRemoteDataSource.getReceivers(
        _device!.devId, // resId
      );
      setState(() => receivers = res);
      debugPrint("📥 [_loadReceiversViaApi] Receivers loaded: ${res.length} items");
    } catch (e) {
      debugPrint('❌ Error load receivers: $e');

      // Kiểm tra loại lỗi và xử lý phù hợp
      if (e.toString().contains('restricted') || e.toString().contains('illegal operations')) {
        debugPrint('🚫 Account restricted - showing empty state');
        // Hiển thị thông báo lỗi cho user nếu cần
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(S.of(context)!.account_restricted),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
      }

      setState(() {
        receivers = [];
      });
    } finally {
      setState(() {
        _loadingReceivers = false;
      });
    }
  }

  Future<void> _loadReceiversViaNative() async {
    if (_device == null) return;
    setState(() {
      _loadingReceivers = true;
    });
    try {
      final dynamic result = await _channel.invokeMethod('getReceivers', {
        'resId': _device!.devId,
        'resType': Platform.isIOS ? 'device' : 1,
      });
      if (result is List) {
        final list = result.map((e) => Map<String, dynamic>.from(e as Map<dynamic, dynamic>)).toList();
        setState(() {
          _receivers = list;
        });
      } else {
        setState(() {
          _receivers = [];
        });
      }
    } catch (e) {
      debugPrint('Native getReceivers error: $e');
      setState(() {
        _receivers = [];
      });
    } finally {
      setState(() {
        _loadingReceivers = false;
      });
    }
  }

  Future<void> _onNativeCall(MethodCall call) async {
    if (!mounted) return;

    switch (call.method) {
      default:
        // no-op
        break;
    }
  }

  Future<void> _fetchCountSharing() async {
    if (_device == null) {
      debugPrint("❌ [_fetchCountSharing] Device is null, cannot fetch share count");
      return;
    }

    try {
      final count = await DeviceShareServiceRemoteDataSource.querySharedCount(
        _device!.devId,
        1, // hoặc 2 nếu là group
      );
      setState(() {
        remainingCount = count;
      });
      debugPrint("📊 [_fetchCountSharing] Remaining share count: $count");
    } catch (e) {
      debugPrint("❌ Failed to fetch share count: $e");
      setState(() {
        remainingCount = null;
      });
    }
  }

  Future<void> _renameSharer(int memberId, String name, S localization) async {
    debugPrint("Đổi tên sharer với memberId: $memberId");
    try {
      final success = await DeviceShareServiceRemoteDataSource.renameReceivedShareNickName(
        memberId: memberId,
        name: name,
      );
      if (success) {
        debugPrint("✅ Đổi tên sharer $memberId thành công");
        _showSnackBar(localization.name_change_success);
      } else {
        _showSnackBar(localization.name_change_failed, isError: true);
      }
    } catch (e) {
      debugPrint("❌ Lỗi khi đổi tên sharer $memberId: $e");
      _showSnackBar("${localization.name_change_error} $e", isError: true);
    }
  }

  Future<void> _fetchSharerInfo() async {
    debugPrint("📞 [_fetchSharerInfo] CALLED at ${DateTime.now().toIso8601String()}");
    if (_device == null) return;

    setState(() => loadingSharerInfo = true);
    try {
      debugPrint("📞 [_fetchSharerInfo] Calling DeviceShareServiceRemoteDataSource.getShareReceivedUserList");
      final sharedUsers = await DeviceShareServiceRemoteDataSource.getShareReceivedUserList();
      // final List<Map<String, dynamic>> results = [];

      // for (final user in sharedUsers) {
      //   final memberId = user['memberId'] as int;
      //   final detail = await DeviceShareServiceRemoteDataSource.getSharerInfoDetail(memberId);

      //   // 👉 check nếu detail có chứa devId trùng với device hiện tại
      //   final devices = (detail['devices'] as List?) ?? [];
      //   final matched = devices.any((d) => d['devId'] == _device!.devId);

      //   if (matched) {
      //     results.add({"memberId": memberId, ...detail});
      //   }
      // }

      debugPrint("📥 [_fetchSharerInfo] Received ${sharedUsers.length} shared users");
      setState(() {
        sharerDevice = sharedUsers;
      });
    } catch (e, st) {
      debugPrint("❌ [_fetchSharerInfo] error: $e\n$st");
    } finally {
      setState(() => loadingSharerInfo = false);
    }
  }

  Future<Map<String, dynamic>?> _createShareInfo({
    required String resId,
    required String resType,
    required int spaceId,
    required String shareType,
    required int shareCount,
  }) async {
    try {
      final dynamic result = await _channel.invokeMethod('createShareInfo', {
        'resId': resId,
        'resType': resType,
        'spaceId': spaceId,
        'shareType': shareType,
        'shareCount': shareCount,
      });
      if (result is Map) {
        return Map<String, dynamic>.from(result);
      }
    } catch (e) {
      debugPrint('Error creating share info: $e');
    }
    return null;
  }

  Future<void> _onShareTypeSelected(String shareType, S localization) async {
    if (_device == null) return;

    final result = await _createShareInfo(
      resId: _device!.devId,
      resType: 'device',
      spaceId: _device!.homeId ?? 0,
      shareType: shareType,
      shareCount: 1,
    );

    if (result == null) {
      debugPrint("result sharing $result");
      _showSnackBar(localization.share_link_error, isError: true);
      return;
    }
    final shareUrl = result['shortUrl'] ?? result['code'] ?? '';
    final content = result['content'] ?? shareUrl;
    final code = result['code'] ?? '';

    if (shareType == 'qr') {
      _showQrDialog(shareUrl, content, code, localization);
    } else {
      _showShareLinkDialog(link: shareUrl, content: content, localization: localization);
    }
  }

  Future<void> saveQrToGallery(String link, S localization) async {
    try {
      showSnackBar(localization.creating_qr_image);
      final boundary = _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        showSnackBar(localization.qr_creation_error, isError: true);
        return;
      }
      final ui.Image image = await boundary.toImage(pixelRatio: 5.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        showSnackBar(localization.image_data_error, isError: true);
        return;
      }
      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final String path = await writeTempFile(pngBytes);
      final bool? saved = await GallerySaver.saveImage(path, albumName: 'YourAppName');
      if (saved == true) {
        showSnackBar('✅ ${localization.qr_image_saved}');
      } else {
        showSnackBar(localization.qr_save_error, isError: true);
      }
    } catch (e) {
      showSnackBar('${localization.name_change_error} $e', isError: true);
    }
  }

  Future<String> writeTempFile(Uint8List bytes) async {
    final tempDir = await getTemporaryDirectory();
    final safeName = (_device?.name ?? 'device').replaceAll(RegExp(r'[^\w\s-]'), '');
    final timestamp = DateTime.now().toIso8601String().substring(0, 19).replaceAll(':', '-');
    final fileName = 'QR_${safeName}_$timestamp.png';
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  void _showQrDialog(String link, String content, String code, S localization) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: AppTheme.getBackgroundColor(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            padding: EdgeInsets.all(16.sp),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  localization.qr_share_code,
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20.h),
                RepaintBoundary(
                  key: _qrKey,
                  child: QrImageView(
                    data: code,
                    version: QrVersions.auto,
                    size: MediaQuery.of(context).size.width * 0.6,
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.link, size: 16.sp, color: Colors.grey[600]),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          link,
                          style: TextStyle(fontSize: 12.sp, color: Colors.grey[700]),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: code));
                          _showSnackBar('Copied to clipboard');
                        },
                        child: Container(
                          padding: EdgeInsets.all(6.sp),
                          decoration: BoxDecoration(
                            color: AppTheme.getPrimaryColor(context),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Icon(Icons.copy, size: 16.sp, color: AppTheme.getTextColor(context)),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    saveQrToGallery(link, localization);
                  },
                  child: Text(localization.download),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showShareLinkDialog({required String link, required String content, required S localization}) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: AppTheme.getBackgroundColor(context),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            title: Row(
              children: [
                Icon(Icons.link, color: const Color(0xFFFF6B35)),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    localization.share_link_title,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.getTextColor(context),
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localization.content, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
                SizedBox(height: 8.h),
                Text(content, style: TextStyle(fontSize: 13.sp)),
                SizedBox(height: 12.h),
                Text(localization.link, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(link, style: TextStyle(fontSize: 12.sp), overflow: TextOverflow.ellipsis)),
                      SizedBox(width: 8.w),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: link));
                          _showSnackBar(localization.copy_link_to_clipboard);
                        },
                        child: Container(
                          padding: EdgeInsets.all(6.sp),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Icon(Icons.copy, size: 16.sp, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  localization.close,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(fontSize: 16.sp, color: AppTheme.getPrimaryColor(context)),
                ),
              ),
            ],
          ),
    );
  }

  void showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 20.sp),
            SizedBox(width: 8.w),
            Expanded(child: Text(message, style: TextStyle(fontSize: 14.sp, color: Colors.white))),
          ],
        ),
        backgroundColor: isError ? Colors.red[600] : const Color(0xFFFF6B35),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isShare = _device?.isShare;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final localization = S.of(context)!;
    return Scaffold(
      appBar: CustomAppBar(title: localization.device_sharing),
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: SafeArea(
        child: isTablet ? _buildTabletLayout(localization, isShare) : _buildMobileLayout(localization, isShare),
      ),
    );
  }

  // !Mobile
  Widget _buildMobileLayout(S localization, bool? isShare) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // !=======================================================================================================================================================================================================================================
          Container(
            decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(10.r)),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(16.sp),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 80.w,
                        height: 80.w,
                        // decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8.r)),
                        child: Image.network(
                          _device?.iconUrl ?? 'https://via.placeholder.com/60',
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) =>
                                  Icon(Icons.camera_alt_outlined, size: 30.sp, color: Colors.grey[400]),
                        ),
                      ),
                      SizedBox(width: 20.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _device?.name ?? 'Smart Camera',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),

                            Text(
                              "${localization.product_code}: ${_device?.productId?.toUpperCase() ?? 'Smart Camera'}",
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w400,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                            ...sharerDevice.map((sharerDevice) {
                              debugPrint("sharerDevice in avatar:::::: $sharerDevice");
                              return (sharerDevice['userName']) != ''
                                  ? Text(
                                    "From: ${(sharerDevice['userName'] as String?)?.split('@').first ?? 'No Name'}",
                                    style: TextStyle(fontSize: 14.sp),
                                  )
                                  : SizedBox.shrink();
                            }),
                          ],
                        ),
                      ),

                      // ! Rename
                      if (isShare == true && receivers.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            final controller = TextEditingController(); // 👈 controller cho TextField

                            showDialog(
                              context: context,
                              builder:
                                  (_) => Dialog(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(localization.edit_sharer_name),
                                          SizedBox(height: 12.h),
                                          TextField(
                                            controller: controller,
                                            decoration: InputDecoration(
                                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                                              hintText: localization.enter_new_name,
                                              hintStyle: TextStyle(fontSize: 14.sp, color: Colors.grey[400]),
                                            ),
                                          ),
                                          SizedBox(height: 16.h),
                                          Row(
                                            children: [
                                              const Spacer(),
                                              TextButton(
                                                onPressed: () => Navigator.pop(context),
                                                child: Text(
                                                  localization.cancel,
                                                  style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              TextButton(
                                                onPressed: () {
                                                  final uid = receivers.first['uid']?.toString() ?? "0";
                                                  final newName = controller.text.trim();
                                                  if (newName.isNotEmpty) {
                                                    _renameSharer(int.tryParse(uid) ?? 0, newName, localization);
                                                  }
                                                  Navigator.pop(context);
                                                },
                                                child: Text(
                                                  localization.change_name,
                                                  style: TextStyle(fontSize: 14.sp, color: const Color(0xFFFF6B35)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                            );
                          },
                          child: Container(
                            margin: EdgeInsets.only(left: 4.w),
                            child: CircleAvatar(radius: 16.w, child: Icon(Icons.edit, size: 16.sp)),
                          ),
                        ),
                    ],
                  ),
                ),

                GestureDetector(
                  onTap: () {
                    _onShareTypeSelected('qr', localization);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: AppTheme.getBackgroundColor(context), width: 2.w)),
                    ),
                    padding: EdgeInsetsGeometry.symmetric(vertical: 10.h),
                    child: Row(
                      spacing: 7.w,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Iconify(Uil.qrcode_scan, color: AppTheme.lightPrimaryColor),
                        Text(
                          localization.share_by_qr,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.lightPrimaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 8.h),

                // Chia sẻ bằng liên kết
                GestureDetector(
                  onTap: () => _onShareTypeSelected('copy', localization),
                  child: Container(
                    color: AppTheme.getBackgroundColor(context),
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    child: Row(
                      children: [
                        Container(
                          width: 40.w,
                          height: 40.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B35).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(Icons.link, color: const Color(0xFFFF6B35), size: 24.sp),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            localization.share_by_link,
                            style: TextStyle(fontSize: 16.sp, color: const Color(0xFFFF6B35)),
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, size: 16.sp, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // !=========================================================================================================================================================================================================================================================================================================

          // Divider
          Container(height: 1.h, margin: EdgeInsets.symmetric(horizontal: 16.w), color: Colors.grey[200]),

          // Divider
          Container(height: 1.h, margin: EdgeInsets.symmetric(horizontal: 16.w), color: Colors.grey[200]),
          if (isShare != true)
            Container(
              margin: EdgeInsets.symmetric(vertical: 15.h),
              child: Text(
                remainingCount != -1
                    ? "${localization.remaining_shares} ( ${receivers.length}/20 )"
                    : "${localization.shared_count} ${receivers.length}",
                style: GoogleFonts.inter(fontSize: 14.sp, color: AppTheme.getTextColor(context)),
              ),
            ),
          if (isShare != true)
            Expanded(
              child: SizedBox(
                width: double.infinity,

                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        // height: MediaQuery.of(context).size.height * 0.4,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              if (loadingReceivers)
                                const CircularProgressIndicator()
                              else if (receivers.isEmpty)
                                Text(localization.no_one_shared)
                              else
                                ...receivers.map((user) {
                                  return Container(
                                    color: Theme.of(context).cardColor,
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundImage:
                                            (user['iconUrl'] != null && (user['iconUrl'] as String).isNotEmpty)
                                                ? NetworkImage(user['iconUrl'])
                                                : null,
                                        child:
                                            (user['iconUrl'] == null || (user['iconUrl'] as String).isEmpty)
                                                ? Icon(Icons.person)
                                                : null,
                                      ),
                                      title: Text(
                                        " ${user['nickName'] ?? user['userName'] ?? localization.no_name}",
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelMedium?.copyWith(fontSize: 15.sp, fontWeight: FontWeight.w500),
                                      ),
                                      // subtitle: Text(
                                      //   "${localization.mode} ${user['shareMode']}",
                                      //   style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      //     fontSize: 13.sp,
                                      //     fontWeight: FontWeight.w500,
                                      //     color: AppTheme.getSecondaryTextColor(context),
                                      //   ),
                                      // ),
                                      trailing:
                                          isShare == true
                                              ? null
                                              : Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  GestureDetector(
                                                    onTap: () async {
                                                      try {
                                                        //đang dùng
                                                        debugPrint("Removing user: ${user['uid']}");
                                                        debugPrint("_device!.devId: ${_device!.devId}");
                                                        debugPrint("memberId: ${user['memberId']}");
                                                        final success =
                                                            await DeviceShareServiceRemoteDataSource.removeReceiver(
                                                              memberId: user['memberId'] as int,
                                                              resId: _device!.devId.toString(),
                                                              resType: 1, // device
                                                            );
                                                        if (success) {
                                                          showSnackBar(localization.remove_user_success);
                                                          _loadReceiversViaApi(); // reload lại danh sách
                                                        } else {
                                                          showSnackBar(localization.remove_failed);
                                                        }
                                                      } catch (e) {
                                                        debugPrint("Lỗi xoá: $e");

                                                        showSnackBar(localization.remove_failed);
                                                      }
                                                    },
                                                    child: Icon(Icons.delete, color: Colors.red.shade500),
                                                  ),
                                                ],
                                              ),
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildDeviceInfoSection() {
    return Container(
      padding: EdgeInsets.all(16.sp),
      child: Row(
        children: [
          Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8.r)),
            child: Image.network(
              _device?.iconUrl ?? 'https://via.placeholder.com/60',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(Icons.camera_alt_outlined, size: 30.sp),
            ),
          ),
          SizedBox(width: 20.w),
          Expanded(
            child: Column(
              children: [
                Text(
                  _device?.name ?? 'Smart Camera',
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                ),
                Text(
                  _device?.productId ?? 'abc',
                  style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 20.sp),
            SizedBox(width: 8.w),
            Expanded(child: Text(message, style: TextStyle(fontSize: 14.sp, color: Colors.white))),
          ],
        ),
        backgroundColor: isError ? Colors.red[600] : const Color(0xFFFF6B35),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget buildShareOptions(S localization) {
    return Column(
      children: [
        ListTile(
          leading: Icon(Icons.link, color: const Color(0xFFFF6B35)),
          title: Text(localization.share_by_link),
          onTap: () => _onShareTypeSelected('copy', localization),
        ),
        ListTile(
          leading: Icon(Icons.qr_code, color: const Color(0xFFFF6B35)),
          title: Text(localization.share_by_qr),
          onTap: () => _onShareTypeSelected('qr', localization),
        ),
      ],
    );
  }

  Widget _buildTabletLayout(S localization, bool? isShare) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side - Device Info & Share Options
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Column(
              children: [
                buildDeviceInfoSection(),
                SizedBox(height: 16.h),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  padding: EdgeInsets.all(16.sp),
                  decoration: BoxDecoration(
                    color: AppTheme.getBackgroundColor(context),
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localization.sharing_options,
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.getTextColor(context),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      buildShareOptions(localization),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Right side - Shared Users List
        Expanded(
          flex: 6,
          child: Container(
            margin: EdgeInsets.all(16.sp),
            padding: EdgeInsets.all(16.sp),
            decoration: BoxDecoration(
              color: AppTheme.getBackgroundColor(context),
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.tablet_layout_title,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    if (isShare != true)
                      Text(
                        remainingCount != -1
                            ? "${localization.remaining_shares} ( ${receivers.length}/$remainingCount)"
                            : "Tổng sổ người đã chia sẻ: ${receivers.length}",
                        style: GoogleFonts.inter(fontSize: 14.sp, color: AppTheme.lightTextFieldColor),
                      ),
                  ],
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child:
                      loadingReceivers
                          ? const Center(child: CircularProgressIndicator())
                          : receivers.isEmpty
                          ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.people_outline, size: 64.sp, color: Colors.grey[400]),
                                SizedBox(height: 16.h),
                                Text(
                                  localization.no_one_shared,
                                  style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          )
                          : ListView.separated(
                            itemCount: receivers.length,
                            separatorBuilder: (context, index) => Divider(height: 1.h),
                            itemBuilder: (context, index) {
                              final user = receivers[index];
                              return ListTile(
                                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                leading: CircleAvatar(
                                  radius: 24.r,
                                  backgroundImage:
                                      (user['iconUrl'] != null && (user['iconUrl'] as String).isNotEmpty)
                                          ? NetworkImage(user['iconUrl'])
                                          : null,
                                  child:
                                      (user['iconUrl'] == null || (user['iconUrl'] as String).isEmpty)
                                          ? Icon(Icons.person, size: 24.sp)
                                          : null,
                                ),
                                title: Text(
                                  user['nickName'] ?? user['userName'] ?? localization.no_name,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.getTextColor(context),
                                  ),
                                ),
                                subtitle: Text(
                                  "${localization.mode} ${user['shareMode']}",
                                  style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                                ),
                                trailing:
                                    isShare != null
                                        ? null
                                        : IconButton(
                                          icon: Icon(
                                            Icons.delete_outline,
                                            color: AppTheme.lightErrorColor,
                                            size: 24.sp,
                                          ),
                                          onPressed: () async {
                                            debugPrint("user['uid']::: ${user['uid']}");
                                            try {
                                              final success = await DeviceShareServiceRemoteDataSource.removeReceiver(
                                                memberId: int.parse((user['uid'])),
                                                resId: _device!.devId,
                                                resType: 1,
                                              );
                                              if (success) {
                                                showSnackBar(localization.remove_user_success);
                                                _loadReceiversViaApi();
                                              } else {
                                                showSnackBar(localization.remove_failed);
                                              }
                                            } catch (e) {
                                              showSnackBar(localization.remove_failed);
                                            }
                                          },
                                        ),
                              );
                            },
                          ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
