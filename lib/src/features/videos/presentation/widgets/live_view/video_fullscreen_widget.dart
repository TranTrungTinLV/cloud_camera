import 'dart:async';
import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/utils/request_permission.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/fullscreen_controls_container_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/quality_selector_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';

class FullScreenVideoPage extends StatefulWidget {
  final String deviceId;
  final int channel;
  final String cameraName;
  final dynamic creationParams;
  const FullScreenVideoPage({
    super.key,
    required this.deviceId,
    required this.channel,
    required this.cameraName,
    required this.creationParams,
  });

  @override
  State<FullScreenVideoPage> createState() => _FullScreenVideoPageState();
}

class _FullScreenVideoPageState extends State<FullScreenVideoPage> with RouteAware, TickerProviderStateMixin {
  bool _showControls = true;
  bool _isPlaying = true;
  bool _isMuted = false;
  bool _isRecording = false;
  bool _isMicOn = false;
  int? _zeroClock;
  int? _currentTick; // in seconds
  late final EventChannel _playbackEventChannel;
  String? _device;
  // Video controls bloc để quản lý stream - sử dụng chung với màn hình chính
  VideoControlsBloc? _videoControlsBloc;
  // Resolution overlay
  late final AnimationController _resolutionOverlayAnimationController;
  late final Animation<double> _resolutionOverlayAnimation;
  bool _showResolutionOverlay = false;

  @override
  void initState() {
    super.initState();
    // Không tạo VideoControlsBloc mới, sẽ lấy từ context trong build method
    _device = widget.deviceId;
    _playbackEventChannel = const EventChannel('tuya_playback_event');
    _playbackEventChannel.receiveBroadcastStream().listen(_onPlaybackEvent);

    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startHideControlsTimer();

    // Setup resolution overlay animation
    _resolutionOverlayAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _resolutionOverlayAnimation = CurvedAnimation(
      parent: _resolutionOverlayAnimationController,
      curve: Curves.easeOutCubic,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndRestoreStream();
      _applyFullscreenRendering();
    });
  }

  /// Apply Tuya video rendering for fullscreen using DecPostProcess API
  Future<void> _applyFullscreenRendering() async {
    try {
      final size = MediaQuery.of(context).size;
      const channel = MethodChannel('tuya_audio_talk_control');

      await channel.invokeMethod('applyVideoScaling', {
        'devId': widget.deviceId,
        'containerWidth': size.width.toInt(),
        'containerHeight': size.height.toInt(),
        'videoWidth': 1920,
        'videoHeight': 1080,
        'rotation': 0,
        'mirror': 0,
      });
      debugPrint('✅ Applied fullscreen rendering: ${size.width.toInt()}x${size.height.toInt()}');
    } catch (e) {
      debugPrint('⚠️ Failed to apply fullscreen rendering: $e');
    }
  }


  @override
  void didUpdateWidget(FullScreenVideoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Khôi phục stream nếu cần thiết khi widget được cập nhật
    _checkAndRestoreStream();
  }

  // Route awareness methods
  @override
  void didPopNext() {
    // Được gọi khi quay lại màn hình này từ một màn hình khác
    debugPrint('Quay lại fullscreen view - kiểm tra stream');
    _checkAndRestoreStream();
  }

  void _onPlaybackEvent(dynamic event) {
    final eventType = event['event'];
    if (eventType == 'onPlaybackTick') {
      setState(() {
        _zeroClock = event['zeroClock'];
        _currentTick = event['timestamp'];
      });
    }
  }

  bool _hasInitializedQuality = false;

  void _checkAndRestoreStream() {
    if (_videoControlsBloc != null &&
        !_videoControlsBloc!.isClosed &&
        !_videoControlsBloc!.state.hasActiveStream &&
        !_videoControlsBloc!.state.isStreamLoading) {
      debugPrint('Khôi phục stream cho fullscreen device: ${widget.deviceId}');
      _videoControlsBloc!.add(OpenVideoStreamEvent(widget.deviceId));
      // Cũng initialize unified controls để đảm bảo các controls hoạt động
      _videoControlsBloc!.add(InitializeUnifiedControlsEvent(widget.deviceId));
    }

    // 🔧 FIX: Fetch video quality MỘT LẦN để có giá trị ban đầu chính xác cho resolution picker
    if (!_hasInitializedQuality && _videoControlsBloc != null && !_videoControlsBloc!.isClosed) {
      _videoControlsBloc!.add(FetchVideoQualityEvent(widget.deviceId));
      _hasInitializedQuality = true;
    }
  }

  @override
  void dispose() {
    // Khôi phục chế độ orientation mặc định khi thoát màn hình
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    // Khôi phục hiển thị UI hệ thống
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);
    _hideControlsTimer?.cancel();
    _resolutionOverlayAnimationController.dispose();
    super.dispose();
  }

  Timer? _hideControlsTimer;

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
      if (_showControls) {
        _startHideControlsTimer();
      }
    });
  }

  void _onMicToggle() async {
    if (Platform.isAndroid) {
      final granted = await requestPermission(permission: Permission.microphone);
      if (!granted) {
        debugPrint("❌ Microphone permission denied");
        return;
      }
    }
    setState(() {
      _isMicOn = !_isMicOn;
      _startHideControlsTimer();
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      // Implement actual play/pause functionality here
      if (_isPlaying) {
        // Resume video
      } else {
        // Pause video
      }
      _startHideControlsTimer();
    });
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      // Implement actual mute functionality here
      _startHideControlsTimer();
    });
  }

  void _captureScreenshot() {
    if (_videoControlsBloc != null && !_videoControlsBloc!.isClosed) {
      _videoControlsBloc!.add(TakeScreenshotEvent(widget.deviceId, widget.channel, false));
    }
    _startHideControlsTimer();
  }

  void _captureVideo() {
    if (_videoControlsBloc != null && !_videoControlsBloc!.isClosed) {
      final currentState = _videoControlsBloc!.state;
      final isCurrentlyRecording = currentState.isRecording;
      _videoControlsBloc!.add(ToggleRecordingEvent(widget.deviceId, !isCurrentlyRecording));

      setState(() {
        _isRecording = !isCurrentlyRecording;
      });
    }
    _startHideControlsTimer();
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);
    return MultiBlocProvider(
      providers: [
        // Không cần tạo VideoControlsBloc mới, sẽ sử dụng từ context
        BlocProvider<PtzControlsBloc>(
          create:
              (_) =>
                  sl<PtzControlsBloc>()
                    ..add(InitializePtzControlsEvent(deviceId: widget.deviceId, channel: widget.channel)),
        ),
        BlocProvider<PTZPresetBloc>(
          create: (_) => sl<PTZPresetBloc>(param1: widget.deviceId, param2: widget.channel)..add(LoadPresetListEvent()),
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GestureDetector(
          onTap: _toggleControls,
          child: SizedBox(
            // Đảm bảo Container bọc Stack có kích thước xác định
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: Stack(
              fit: StackFit.expand, // Đảm bảo Stack sử dụng toàn bộ không gian có sẵn
              children: [
                // Video toàn màn hình với logic tự động khôi phục stream
                BlocBuilder<VideoControlsBloc, VideoControlsState>(
                  builder: (context, state) {
                    // Lưu reference đến VideoControlsBloc từ context để sử dụng trong các method khác
                    _videoControlsBloc ??= context.read<VideoControlsBloc>();

                    // Tự động khôi phục stream nếu không có active stream
                    if (!state.hasActiveStream && !state.isStreamLoading && !_videoControlsBloc!.isClosed) {
                      Future.delayed(const Duration(milliseconds: 100), () {
                        if (mounted && !_videoControlsBloc!.isClosed) {
                          final currentState = _videoControlsBloc!.state;
                          if (!currentState.hasActiveStream && !currentState.isStreamLoading) {
                            // debugPrint('Tự động khôi phục stream trong fullscreen build');
                            _videoControlsBloc!.add(OpenVideoStreamEvent(widget.deviceId));
                          }
                        }
                      });
                    }

                    return state.hasActiveStream
                        ? _buildNativePlaybackView()
                        : Center(child: Text(localization?.connecting ?? "", style: TextStyle(color: Colors.white)));
                  },
                ),
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: _toggleControls,
                    child: Container(color: Colors.transparent),
                  ),
                ),
                // Hiện các controls khi _showControls = true
                if (_showControls) ...[
                  // Thông tin camera (phía trên bên trái)
                  // Positioned(top: 20.h, left: 20.w, child: CameraName(cameraName: widget.cameraName, isOnline: true)),

                  // Nút đóng (phía trên bên phải)
                  Positioned(
                    top: 20.h,
                    right: 20.w,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                        child: Icon(Icons.close, color: Colors.white, size: 30),
                      ),
                    ),
                  ),

                  // Thanh điều khiển ở dưới
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      ignoring: !_showControls, // 👈 chỉ nhận pointer khi controls đang hiển thị
                      child: FullscreenControlsContainerWidget(
                        isPlaying: _isPlaying,
                        isMuted: _isMuted,
                        isRecording: _isRecording,
                        isMicOn: _isMicOn,
                        onMicToggle: _onMicToggle,
                        onPlayPauseToggle: _togglePlayPause,
                        onMuteToggle: _toggleMute,
                        onScreenshot: _captureScreenshot,
                        onVideoRecord: _captureVideo,
                        onExitFullscreen: () => Navigator.of(context).pop(),
                        startHideControlsTimer: _startHideControlsTimer,
                        deviceId: widget.deviceId,
                        channel: widget.channel,
                        onShowResolutionSelector: _showResolutionSelector,
                      ),
                    ),
                  ),
                ],

                // Resolution Selector Overlay - 🔧 FIX: Wrap trong BlocBuilder để rebuild khi state thay đổi
                if (_showResolutionOverlay)
                  BlocBuilder<VideoControlsBloc, VideoControlsState>(
                    builder: (context, state) {
                      return ResolutionSelectorOverlayWidget(
                        overlayAnimation: _resolutionOverlayAnimation,
                        hideOverlay: _hideResolutionSelector,
                        videoQuality: state.videoQuality,
                        initialIsHD: state.videoQuality >= 4,
                        onQualityChanged: (newQuality) {
                          _videoControlsBloc!.add(SetVideoQualityEvent(widget.deviceId, newQuality));
                        },
                        supportedQualities: state.supportedQualities,
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNativePlaybackView() {
    // ✅ OPTIMIZED: Cả Android và iOS đều wrap với GestureDetector
    // iOS native view đã có pinch/pan/double-tap gesture xử lý zoom
    // GestureDetector này chỉ để toggle controls
    return Stack(
      children: [
        Platform.isAndroid
            // ✅ FIX: Wrap in RepaintBoundary + clipBehavior for smoother layout transitions
            ? RepaintBoundary(
                child: AndroidView(
                  viewType: 'tuya_camera_view',
                  creationParams: widget.creationParams,
                  creationParamsCodec: const StandardMessageCodec(),
                  clipBehavior: Clip.hardEdge,
                  onPlatformViewCreated: (id) {},
                ),
              )
            : UiKitView(
              key: const ValueKey('global_video_view'),
              viewType: 'tuya_camera_view',
              creationParams: widget.creationParams,
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: (id) {},
            ),
        // ✅ Gesture overlay để toggle controls (không ảnh hưởng native gestures)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _toggleControls,
            child: Container(color: Colors.transparent),
          ),
        ),
      ],
    );
  }

  // Resolution overlay helpers
  void _showResolutionSelector() {
    if (_videoControlsBloc != null && !_videoControlsBloc!.isClosed) {
      _videoControlsBloc!.add(FetchVideoQualityEvent(widget.deviceId));
    }
    setState(() {
      _showResolutionOverlay = true;
    });
    _resolutionOverlayAnimationController.forward();
  }

  void _hideResolutionSelector() {
    _resolutionOverlayAnimationController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _showResolutionOverlay = false;
        });
      }
    });
  }

  void _changeVideoQuality(bool isHD) {
    final newQuality = isHD ? 4 : 2;
    if (_videoControlsBloc != null && !_videoControlsBloc!.isClosed) {
      _videoControlsBloc!.add(SetVideoQualityEvent(widget.deviceId, newQuality));
    }
  }
}
