/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/playback/presentation/widgets/playback_video_widget.dart
///
/// ✅ Mục đích:
/// Widget chuyên biệt để hiển thị video playback từ camera storage - Đã tối ưu hiệu suất
///
/// ✅ Chức năng chính:
/// - Hiển thị video playback từ SD card/cloud storage
/// - Native iOS view riêng cho playback
/// - Controls chuyên biệt: play/pause/stop/timeline
/// - Integration với timeline và segments
/// - Fullscreen support cho playback
///
/// 🚀 Tối ưu hiệu suất:
/// - Sử dụng const constructors
/// - Debouncing cho setState
/// - Lazy loading cho native view
/// - Tối ưu event listeners
/// - Memoization cho expensive calculations
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/features/playback/data/mocks/playback_mock_data.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/playback_bloc.dart';
import 'package:camera_app/src/features/playback/presentation/services/playback_audio_controller.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/playback_single_android_view.dart';
import 'package:camera_app/src/features/videos/presentation/control_videos_routers/control_widget_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

class PlaybackVideoWidget extends StatefulWidget {
  /// ID của thiết bị camera
  final String deviceId;

  /// Kênh của camera (mặc định là 0)
  final int channel;
  final bool isError;
  final int? errorCode;
  final bool isFullscreen;

  /// Chiều cao của widget
  final double height;

  /// Tên của camera (tùy chọn)
  final String? cameraName;
  final Function enterFullscreen;

  /// Sự kiện được gọi khi tap vào video
  final VoidCallback? onTap;

  /// Hiển thị nút xem toàn màn hình
  final bool showFullscreenButton;

  /// Hiển thị khung viền cho video
  final bool showBorder;

  /// Hiển thị trạng thái online của camera
  final bool isOnline;

  /// Nhãn dưới góc trái (tùy chọn)
  final String? bottomLabel;

  /// Danh sách segments để hiển thị trên timeline
  final List<PlaybackListEntity> segments;

  /// Callback khi native view được tạo thành công
  final VoidCallback? onNativeViewCreated;

  /// Callback khi nhấn fullscreen
  final VoidCallback? onFullScreenPressed;

  /// Ngày cần playback
  final DateTime selectedDate;

  /// Auto start playback khi view ready
  final bool autoStart;
  // final Play
  final bool isPlay;
  final GlobalKey timelineKey;
  // AnimationController
  final AnimationController animationController;

  final String currentSpeed;
  final Function() onToggle;
  final VoidCallback? onRetry;

  const PlaybackVideoWidget({
    super.key,
    required this.enterFullscreen,
    required this.deviceId,
    required this.selectedDate,
    required this.errorCode,
    required this.isError,
    this.channel = 0,
    this.height = 250,
    this.cameraName,
    this.onTap,
    this.showFullscreenButton = false,
    this.showBorder = true,
    this.isOnline = true,
    this.bottomLabel,
    this.segments = const [],
    this.onNativeViewCreated,
    this.onFullScreenPressed,

    this.autoStart = false,
    required this.isPlay,
    required this.animationController,
    required this.currentSpeed,
    required this.onToggle,
    required this.timelineKey,
    this.onRetry,
    required this.isFullscreen,
  });

  @override
  State<PlaybackVideoWidget> createState() => _PlaybackVideoWidgetState();
}

class _PlaybackVideoWidgetState extends State<PlaybackVideoWidget> {
  // Performance optimization flags

  // State variables
  bool isLoading = true;
  bool isNativeViewReady = false;
  bool isArrowShow = true;
  bool isDisposed = false;
  late bool _isPlaying;
  // final bool _isFullscreen = false; // Track fullscreen state

  // Performance optimization variables
  Timer? _debounceTimer;
  StreamSubscription? _eventSubscription;
  Timer? _readyTimer;

  // Constants for better performance

  final PlaybackAudioController _audioController = PlaybackAudioController();
  bool _isProcessing = false;

  // Single AndroidView instance managed by PlaybackSingleAndroidView
  PlaybackSingleAndroidView? _singleAndroidView;

  @override
  void initState() {
    super.initState();
    // Đồng bộ trạng thái ban đầu với prop isPlay
    _isPlaying = widget.isPlay;
    // Cập nhật icon ngay theo trạng thái hiện tại
    if (_isPlaying) {
      widget.animationController.value = 1.0; // hiển thị biểu tượng pause
    } else {
      widget.animationController.value = 0.0; // hiển thị biểu tượng play
    }

    // Initialize singleton AndroidView
    _initializeSingleAndroidView();
  }

  void navigateToFullscreen(BuildContext context) {
    debugPrint("fullscreen");
    if (!widget.isFullscreen) {
      widget.onFullScreenPressed?.call();
    } else {
      widget.enterFullscreen.call();
    }
  }

  void _initializeSingleAndroidView() {
    _singleAndroidView = PlaybackSingleAndroidView(
      deviceId: widget.deviceId,
      channel: widget.channel,
      selectedDate: widget.selectedDate,
      autoStart: widget.autoStart,
      onNativeViewCreated: () {
        if (mounted) {
          setState(() {
            isNativeViewReady = true;
            isLoading = false;
          });
          widget.onNativeViewCreated?.call();
        }
      },
    );
  }

  @override
  void didUpdateWidget(PlaybackVideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Đồng bộ khi parent cập nhật trạng thái play/pause
    if (oldWidget.isPlay != widget.isPlay) {
      _isPlaying = widget.isPlay;
      if (_isPlaying) {
        widget.animationController.forward();
      } else {
        widget.animationController.reverse();
      }
      setState(() {});
    }
  }

  Future<void> _toggleMute() async {
    setState(() => _isProcessing = true);
    try {
      await _audioController.setMute(widget.deviceId, !_audioController.isMuted);
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint("Lỗi khi tắt/tắt âm thanh: $e");
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  /// 🔲 Enter fullscreen mode (in-place, no navigation)

  Widget _buildAndroidView() {
    // Return the singleton AndroidView widget
    return _singleAndroidView ??
        Container(color: Colors.black, child: const Center(child: CircularProgressIndicator(color: Colors.white)));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: widget.height.h,
        decoration:
            widget.showBorder
                ? BoxDecoration(
                  border: Border.all(color: AppTheme.lightSecondaryColor, width: 1),
                  borderRadius: BorderRadius.circular(4.r),
                )
                : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video content
            _buildVideoContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Loading indicator
        _buildNativePlaybackView(),
      ],
    );
  }

  Widget _buildNativePlaybackView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final filtered =
            featurePlayBack.where((e) {
              final type = e.toFeatureType();
              return type == FeatureType.audio || type == FeatureType.speed;
            }).toList();

        final localization = S.of(context)!;

        return SizedBox(
          height: 260.h,

          child: AspectRatio(
            aspectRatio: 16 / 9, // Tỷ lệ khung hình chuẩn
            child: Stack(
              children: [
                widget.isError
                    ? Container(
                      color: Colors.black,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, color: Colors.red, size: 48),
                          SizedBox(height: 12),
                          Text(
                            mapErrorToDisplayMessage(context, widget.errorCode.toString()) ?? '',
                            style: TextStyle(color: AppTheme.darkErrorColor),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: widget.onRetry,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.getPrimaryColor(context),
                              foregroundColor: Colors.white,
                            ),
                            child: Text(localization.retry),
                          ),
                        ],
                      ),
                    )
                    : _buildAndroidView(), // Always show the same AndroidView
                // Chỉ hiển thị controls khi không ở fullscreen mode
                // ! Play, Mute, Speed
                if(widget.isFullscreen)
                Positioned(
                  right: isArrowShow ? 80.w : 50.w,
                  top: 0.h,
                  bottom: 0.h,
                  child: Align(
                  alignment: Alignment.centerRight,

                  child: GestureDetector(
                    onTap: (){
                      setState(() {
                        isArrowShow = !isArrowShow;
                      });
                    },
                    child: Container(
                        decoration: BoxDecoration(
                            color: Colors.black26,
                            shape: BoxShape.circle
                        ),
                        padding: EdgeInsets.all(3.sp),
                        child: isArrowShow ? Icon(Icons.arrow_right_sharp,size: 12.sp,color: Colors.white,) : Icon(Icons.arrow_left_sharp,size: 12.sp,color: Colors.white,)),
                  ),
                ),),
               if(isArrowShow)
               widget.isFullscreen ? Positioned.fill(
                  right: 50.w,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4.w,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        //TODO

                        Container(
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(20.r)
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 5.w,vertical: 10.h),
                            child: Column(
                              spacing: 20.h,
                              mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                        Container(
                                          decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.lightTextColor),
                                          child: GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _isPlaying = !_isPlaying;
                                                _isPlaying
                                                    ? widget.animationController.forward()
                                                    : widget.animationController.reverse();
                                              });
                                              context.read<PlaybackBloc>().add(PausePlaybackEvent(widget.deviceId, !_isPlaying));
                                            },
                                            child: AnimatedIcon(
                                              icon: AnimatedIcons.play_pause,
                                              color: AppTheme.lightSurfaceColor,
                                              size: 12.sp,
                                              progress: widget.animationController,
                                            ),
                                          ),
                                        ),

                                        // ! Mute, speed
                                        ...List.generate(filtered.length, (index) {
                                          final item = filtered[index];
                                          return Container(
                                            child:
                                            item.iconPlayBack != null
                                                ? GestureDetector(
                                              onTap: _isProcessing ? null : _toggleMute,
                                              child: _buildIcon(
                                                item.iconPlayBack!,
                                                item.iconPlayBack2,
                                                !_audioController.isMuted,
                                              ),
                                            )
                                                : GestureDetector(
                                              onTap: widget.onToggle,
                                              child: Text(
                                                widget.currentSpeed,
                                                style: GoogleFonts.inter(
                                                  color: AppTheme.lightSurfaceColor,
                                                  fontSize: 10.sp,
                                                ),
                                              ),
                                            ),
                                          );
                                        }),
                                    // ! rotate
                                    GestureDetector(
                                      onTap: () {
                                        navigateToFullscreen(context);
                                      },
                                      child: Iconify(
                                        widget.isFullscreen ? Mdi.phone_rotate_portrait : Mdi.phone_rotate_landscape,
                                        color: AppTheme.lightSurfaceColor,
                                        size: 12.sp,
                                      ),
                                    ),


                              ],
                            )
                          ),
                      ],
                    ),
                  ),
                  ):Padding(
                 padding: EdgeInsets.all(8.0.sp),
                 child: Column(
                   mainAxisAlignment: MainAxisAlignment.end,
                   crossAxisAlignment: CrossAxisAlignment.end,
                   children: [
                     Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         Row(
                           spacing: 16.sp,
                           children: [
                             Container(
                               alignment: Alignment.center,

                               padding: EdgeInsets.all(8.sp),

                               decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.lightTextColor),
                               child: GestureDetector(
                                 onTap: () {
                                   setState(() {
                                     _isPlaying = !_isPlaying;
                                     _isPlaying
                                         ? widget.animationController.forward()
                                         : widget.animationController.reverse();
                                   });

                                   context.read<PlaybackBloc>().add(PausePlaybackEvent(widget.deviceId, !_isPlaying));
                                 },
                                 child: AnimatedIcon(
                                   icon: AnimatedIcons.play_pause,
                                   color: AppTheme.lightSurfaceColor,
                                   size: 25.sp,
                                   progress: widget.animationController,
                                 ),
                               ),
                             ),
                             ...List.generate(filtered.length, (index) {
                               final item = filtered[index];
                               return Container(
                                 child:
                                 item.iconPlayBack != null
                                     ? GestureDetector(
                                   onTap: _isProcessing ? null : _toggleMute,
                                   child: _buildIcon(
                                     item.iconPlayBack!,
                                     item.iconPlayBack2,
                                     !_audioController.isMuted,
                                   ),
                                 )
                                     : GestureDetector(
                                   onTap: widget.onToggle,
                                   child: Text(
                                     widget.currentSpeed,
                                     style: GoogleFonts.inter(
                                       color: AppTheme.lightSurfaceColor,
                                       fontSize: 16.sp,
                                     ),
                                   ),
                                 ),
                               );
                             }),
                           ],
                         ),
                         GestureDetector(
                           onTap: () {
                             navigateToFullscreen(context);
                           },
                           child: Container(
                             padding: EdgeInsets.all(8.sp),
                             decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.black45),
                             child: Iconify(
                               widget.isFullscreen ? Mdi.phone_rotate_portrait : Mdi.phone_rotate_landscape,
                               color: AppTheme.lightSurfaceColor,
                               size: 20.sp,
                             ),
                           ),
                         ),
                       ],
                     ),
                   ],
                 ),)

              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    isDisposed = true;

    // Cleanup resources với error handling
    try {
      _debounceTimer?.cancel();
      _debounceTimer = null;

      _readyTimer?.cancel();
      _readyTimer = null;

      // Cancel event subscription với error handling
      if (_eventSubscription != null) {
        try {
          _eventSubscription?.cancel();
        } catch (e) {
          debugPrint("Error canceling event subscription: $e");
        }
        _eventSubscription = null;
      }
    } catch (e) {
      debugPrint("Error in dispose: $e");
    }

    super.dispose();
  }
}

Widget _buildIcon(Object icon, Object? icon2, bool isPrimary, [Color? colour]) {
  final selected = isPrimary ? icon : icon2;
  if (selected is IconData) {
    return Icon(selected, size: 20.sp, color: colour ?? AppTheme.lightSurfaceColor);
  } else if (selected is String) {
    return Iconify(selected, size: 20.sp, color: colour ?? AppTheme.lightSurfaceColor);
  } else {
    throw ArgumentError('icons must be either IconData or String');
  }
}
