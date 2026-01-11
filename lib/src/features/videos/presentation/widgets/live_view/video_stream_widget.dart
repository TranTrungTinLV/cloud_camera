/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/video_stream_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị luồng video từ camera, có thể dùng trong nhiều màn hình khác nhau
///
/// ✅ Chức năng chính:
/// - Hiển thị luồng video từ camera thông qua VideoBloc
/// - Hỗ trợ hiển thị tên camera, trạng thái kết nối
/// - Có thể tùy chỉnh kích thước, tỷ lệ khung hình
/// - Hỗ trợ tùy chọn nút xem toàn màn hình và xử lý sự kiện tap
///
/// ⚠️ Chú ý:
/// - Cần được đặt trong ngữ cảnh có BlocProvider<VideoBloc>
/// - Tự động xử lý hiển thị trạng thái loading và thông báo lỗi
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VideoStreamWidget extends StatefulWidget {
  /// ID của thiết bị camera
  final String deviceId;

  /// Kênh của camera (mặc định là 0)
  final int channel;

  // Mode
  final String? mode;

  /// Chiều cao của widget
  final double height;

  /// Tự động kết nối luồng video khi khởi tạo widget
  final bool autoStart;

  /// Tên của camera (tùy chọn)
  final String? cameraName;

  /// Sự kiện được gọi khi tap vào camera

  /// Hiển thị nút xem toàn màn hình

  /// Hiển thị khung viền cho camera
  final bool showBorder;

  /// Hiển thị trạng thái online của camera
  final bool isOnline;

  /// Nhãn dưới góc trái (tùy chọn)
  final String? bottomLabel;

  /// Kích thước của canvas - dùng trong chế độ toàn màn hình
  final Size? canvasSize;

  /// Có hiển thị các điều khiển hay không
  final bool showControls;

  final void Function()? onNativeViewCreated;

  final dynamic creationParams;

  /// Camera có phải là 4G không (để tăng timeout)
  final bool? is4GCamera;
  const VideoStreamWidget({
    super.key,
    required this.deviceId,
    required this.channel,
    this.height = 320,
    this.autoStart = false,
    this.cameraName,
    this.showBorder = true,
    this.isOnline = true,
    this.bottomLabel,
    this.canvasSize,
    this.mode,
    this.showControls = true,
    this.onNativeViewCreated,
    required this.creationParams,
    this.is4GCamera,
  });

  @override
  State<VideoStreamWidget> createState() => _VideoStreamWidgetState();
}

class _VideoStreamWidgetState extends State<VideoStreamWidget> with WidgetsBindingObserver {
  // ✅ Cache creation params để tránh tạo mới mỗi lần build
  late Map<String, dynamic> _cachedCreationParams;
  Timer? _metricsDebouncer;
  Orientation? _lastOrientation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cachedCreationParams = Map<String, dynamic>.from(widget.creationParams ?? {});
    _cachedCreationParams['devId'] = widget.deviceId;
    _cachedCreationParams['channel'] = widget.channel;
    _cachedCreationParams['showLogo'] = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryAutoStartStream();
    });
  }

  @override
  void dispose() {
    _metricsDebouncer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    // ✅ Debounce để tránh rebuild liên tục
    _metricsDebouncer?.cancel();
    _metricsDebouncer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        final currentOrientation = MediaQuery.of(context).orientation;
        // Chỉ rebuild nếu orientation thực sự thay đổi
        if (_lastOrientation != currentOrientation) {
          _lastOrientation = currentOrientation;
          setState(() {});
        }
      }
    });
  }

  @override
  void didUpdateWidget(VideoStreamWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the key changed, it means we need to force recreate the platform view
    if (oldWidget.key != widget.key) {
      debugPrint('🔄 [VideoStreamWidget] Key changed, forcing platform view recreation');
      // Update cached params to ensure native view gets new configuration
      _cachedCreationParams = Map<String, dynamic>.from(widget.creationParams ?? {});
      _cachedCreationParams['devId'] = widget.deviceId;
      _cachedCreationParams['channel'] = widget.channel;
      _cachedCreationParams['forceRecreate'] = true; // Signal to native side
    }
  }

  BoxDecoration? _buildBorder() {
    return widget.showBorder
        ? BoxDecoration(
          border: Border.all(color: AppTheme.lightSecondaryColor, width: 1),
          borderRadius: BorderRadius.circular(4.r),
        )
        : null;
  }

  void _tryAutoStartStream() {
    if (!mounted || !widget.autoStart) return;
    final bloc = context.read<VideoControlsBloc>();
    if (!bloc.isClosed) {
      // ✅ Kiểm tra nếu stream đã active nhưng UI chưa hiển thị
      if (bloc.state.hasActiveStream) {
        return;
      }
      bloc.add(OpenVideoStreamEvent(widget.deviceId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return BlocConsumer<VideoControlsBloc, VideoControlsState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        if (state.streamError != null) {
          return Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: AppTheme.getTextError(context), size: 40.sp),
                  SizedBox(height: 12.h),
                  Text(
                    mapErrorToDisplayMessage(context, state.streamError!)!,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium!.copyWith(fontSize: 16.sp, color: AppTheme.getTextError(context)),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () {
                      context.read<VideoControlsBloc>().add(OpenVideoStreamEvent(widget.deviceId));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.getPrimaryColor(context)),
                    child: Text(
                      localizations!.try_again,
                      style: Theme.of(
                        context,
                      ).textTheme.displayMedium!.copyWith(fontSize: 16.sp, color: AppTheme.getTextColor(context)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        // ✅ Loại bỏ nested BlocBuilder<PrivacyZoneBloc> không cần thiết
        return Container(
          height: widget.height.h,
          decoration: _buildBorder(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildNativeVideoView(ValueKey(widget.deviceId), state, localizations, widget.is4GCamera ?? false),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNativeVideoView(Key videoViewKey, VideoControlsState state, S? localizations, bool is4G) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final orientation = MediaQuery.of(context).orientation;
        final isLandscape = orientation == Orientation.landscape;

        // ✅ Update cached params thay vì tạo mới
        _cachedCreationParams['width'] = constraints.maxWidth.toInt();
        _cachedCreationParams['height'] = constraints.maxHeight.toInt();
        _cachedCreationParams['isLandscape'] = isLandscape;
        _cachedCreationParams['orientation'] = orientation.toString();

        debugPrint('🎥 Building native view: $_cachedCreationParams');

        return Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.black,
          child: Stack(
            children: [
              Platform.isAndroid
                  ? AndroidView(
                    
                    viewType: 'tuya_camera_view',
                    creationParams: _cachedCreationParams,
                    creationParamsCodec: const StandardMessageCodec(),
                    clipBehavior: Clip.hardEdge,
                    onPlatformViewCreated: (int id) {
                      debugPrint('🎥 Platform View created for ${widget.deviceId} (orientation: $orientation)');
                      widget.onNativeViewCreated?.call();
                      // Delay to ensure native view is ready
                      // 🚀 Camera 4G cần thời gian chờ lâu hơn để thiết lập kết nối
                      final delayDuration =
                          (widget.is4GCamera == true)
                              ? const Duration(milliseconds: 6000) // 6 giây cho 4G - tăng để tránh timeout
                              : const Duration(milliseconds: 500); // 0.5 giây cho WiFi
                      debugPrint(
                        '📡 ${widget.is4GCamera == true ? "4G" : "WiFi"} camera - waiting ${delayDuration.inMilliseconds}ms before starting stream',
                      );
                      Future.delayed(delayDuration, () {
                        if (mounted) {
                          // Native view tự động handle orientation changes
                          _tryAutoStartStream();
                        }
                      });
                    },
                  )
                  : UiKitView(
                    // key: videoViewKey,
                    viewType: 'tuya_camera_view',
                    creationParams: _cachedCreationParams,
                    creationParamsCodec: const StandardMessageCodec(),
                    onPlatformViewCreated: (int id) {
                      debugPrint('🎥 iOS Platform View created for ${widget.deviceId}');
                      widget.onNativeViewCreated?.call();
                      final delayDuration =
                          Platform.isIOS
                              ? const Duration(milliseconds: 3000)
                              : (widget.is4GCamera == true)
                              ? const Duration(milliseconds: 6000)
                              : const Duration(milliseconds: 1000);

                      Future.delayed(delayDuration, () {
                        if (mounted) {
                          _tryAutoStartStream();
                        }
                      });
                    },
                  ),

              // Loading overlay
              if ((!state.hasActiveStream))
                Container(
                  color: Colors.black.withOpacity(0.5),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [CircularProgressIndicator(strokeWidth: 2)],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
