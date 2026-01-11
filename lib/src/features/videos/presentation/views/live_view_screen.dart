/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/views/view_video_screen.dart
///
/// ✅ Mục đích:
/// Màn hình xem video trực tiếp (Live View).
///
/// ✅ Chức năng chính:
/// - Hiển thị danh sách chức năng điều khiển camera.
/// - Cho phép chọn chức năng tương ứng để thao tác.
/// - Tích hợp các preset PTZ để điều khiển nhanh.
/// - Tích hợp tuya_camera feature để lấy thông tin chi tiết thiết bị.
///
/// ⚠️ Chú ý:
/// Dữ liệu thiết bị được truyền qua `arguments`, đảm bảo đã có deviceEntity trước khi render.
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/main.dart';
import 'package:camera_app/src/app.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/core/utils/request_permission.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/detail_warning_scr.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_bloc.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_state.dart';
import 'package:camera_app/src/features/cam_private_mode/presentation/bloc/sleep_schedule_bloc.dart';
import 'package:camera_app/src/features/cloud_storage/cloud_storage.dart';
import 'package:camera_app/src/features/cloud_storage/di/cloud_storage_injection.dart';
import 'package:camera_app/src/features/home/data/datasources/device_remote_data_source.dart';
import 'package:camera_app/src/features/multi_tracking/data/datasources/multi_camera_native_data_source.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/video_split_info.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/playback_bloc.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/advanced_audio_video_controls.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/data/mock/feature_video_live_view_mock.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/get_video_bitrate_usecase.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/control_videos_routers/control_widget_routes.dart';
import 'package:camera_app/src/features/videos/presentation/services/live_pip_manager.dart';
import 'package:camera_app/src/features/videos/presentation/services/pip_controller_service.dart';
import 'package:camera_app/src/features/videos/presentation/services/screenshot_overlay_service.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/ptz/ptz_joystick_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/ptz/ptz_overlay_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/features_section_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/main_control_bar_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/multi_lens_video_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/status_cards_section_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/video_section_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/video_stream_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/quality_selector_screen.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/appBar/appBar.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:permission_handler/permission_handler.dart';

enum _LiveSubview { home, warnings }

class ViewVideoScreen extends StatefulWidget {
  const ViewVideoScreen({super.key});

  @override
  State<ViewVideoScreen> createState() => _ViewVideoScreenState();
}

class _ViewVideoScreenState extends State<ViewVideoScreen>
    with TickerProviderStateMixin, RouteAware, WidgetsBindingObserver {
  // UI State variables
  bool showFeatureWidget = false;
  bool hideFeatureGrid = false;
  bool _isHumanTrackingLoading = false;
  bool _isHumanoidFilter = false;
  bool _isCruiseSwitch = false;
  bool _isWrdBasic = false;
  bool _isWireless = false;
  bool _isBasicFlip = false;
  bool _isPrivateModeLoading = false;
  bool _isHeadLightLoading = false;
  bool _isAlarmLoading = false;
  bool _showPTZOverlay = false;
  bool _showResolutionOverlay = false;
  bool _isTransitioning = false; // 🔥 Hide video during fullscreen transition
  bool shouldPiP = false;
  double _currentBitRate = 0.0;
  double? wirelessElectricity = 0.0;
  OverlayEntry? _popupOverlayEntry;
  Widget? activeFeatureWidget;
  String? _favoriteThumbnailPath;
  Timer? _bitrateTimer;
  Timer? _dpTimer;
  final _LiveSubview _subview = _LiveSubview.home;
  // WiFi Signal Strength
  String? _wifiSignalStrength;
  bool _isWifiSignalLoading = false;
  bool _isReturningFromPlayback = false;
  // Animation controllers
  late AnimationController _overlayAnimationController;
  late Animation<double> _overlayAnimation;
  late AnimationController _resolutionOverlayAnimationController;
  late Animation<double> _resolutionOverlayAnimation;
  final _videoKey = GlobalKey();
  double _videoHeight = 320.h;
  // Device related variables
  TuyaCameraEntity? _device;
  String? _currentDpCode;
  // Blocs
  late VideoControlsBloc _videoControlsBloc;
  late AudioVisualAlarmBloc _audioVisualAlarmBloc;
  PTZPresetBloc? _ptzPresetBloc;
  late TuyaCameraBloc _tuyaCameraBloc;
  late PtzControlsBloc _ptzControlsBloc;
  TuyaCameraEntity? _tuyaDeviceDetail;

  final bool _isForeground = true;
  // Initialization flag
  bool _isInitialized = false;
  int? homeId;
  // 🔥 Native System PiP state
  bool _isInSystemPipMode = false;

  // 📹 Multi-lens camera support
  VideoSegmentationModel? _videoSegmentationModel;
  bool _isSegmentationModelLoading = true; // 🔥 FIX: Start as true, set false after fetch
  int _selectedLensIndex = 0;
  MultiLensLayoutMode _multiLensLayoutMode = MultiLensLayoutMode.pip;

  // 🎬 Auto-hide controls
  bool _showLiveControls = true;
  Timer? _hideControlsTimer;
  static const _controlsHideDelay = Duration(seconds: 3);

  // 🔲 Fullscreen mode (in-place, no navigation)
  bool _isFullscreen = false;
  bool _showFullscreenPTZ = false; // PTZ joystick in fullscreen

  final TextEditingController _favoriteNameController = TextEditingController();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeBlocs();
    _startBitratePolling();
    _overlayAnimationController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _overlayAnimation = CurvedAnimation(parent: _overlayAnimationController, curve: Curves.easeInOut);

    _resolutionOverlayAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _resolutionOverlayAnimation = CurvedAnimation(
      parent: _resolutionOverlayAnimationController,
      curve: Curves.easeInOut,
    );

    // 🔥 Setup Native System PiP
    _setupNativePipMode();
    // _loadPowerData(); // 🔧 Moved to initializeDeviceBlocs
    // ✅ Single callback for initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _measureVideoHeight();
        _checkAndRestoreStreamAfterInit();
        // 🎬 Start auto-hide timer for controls
        _startHideControlsTimer();
      }
    });
  }

  void _startBitratePolling() {
    _bitrateTimer?.cancel(); // tránh duplicated timer

    // ✅ Polling mỗi 3 giây thay vì 1 giây (giảm overhead, tránh rebuild liên tục)
    _bitrateTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await _getVideoBitRate();
    });
  }

  Future<void> _getVideoBitRate() async {
    try {
      final deviceId = (_tuyaDeviceDetail ?? _device)?.devId ?? "";
      if (deviceId.isEmpty) {
        debugPrint('⚠️ Device ID is empty, skipping bitrate fetch');
        return;
      }

      // ✅ Sử dụng UseCase thay vì gọi trực tiếp MethodChannel
      final getVideoBitrateUseCase = sl<GetVideoBitrateUseCase>();
      final bitRate = await getVideoBitrateUseCase(deviceId);

      if (mounted) {
        // ✅ CHỈ setState nếu bitrate thay đổi > 5 Kbps (tránh rebuild không cần thiết)
        if ((bitRate - _currentBitRate).abs() > 5.0) {
          setState(() {
            _currentBitRate = bitRate;
          });
        }
      }
    } catch (e) {
      debugPrint('❌ Error getting bitrate: $e');
    }
  }

  void _loadPowerData() {
    _dpTimer?.cancel();

    final dev = _tuyaDeviceDetail ?? _device;
    if (dev == null) return;

    // 🛡️ CHỈ poll nếu thiết bị THỰC SỰ có DP 145 trong dps
    // Sử dụng hasActualBatteryDp thay vì isLowPowerDevice để tránh false positive
    if (!dev.hasActualBatteryDp) {
      return;
    }

    _dpTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _getDpValue("145");
    });
  }

  void _getDpValue(String dpCode) {
    _currentDpCode = dpCode;
    context.read<TuyaCameraBloc>().add(
      GetDpJsonValueEvent(devId: (_tuyaDeviceDetail ?? _device)!.devId, dpCode: dpCode),
    );
  }

  double _parseDouble(dynamic v) {
    final s = v.toString().trim();
    final d = double.tryParse(s);
    if (d != null) return d;
    // đôi khi firmware trả "60%"
    final cleaned = s.replaceAll('%', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  int _parseInt(dynamic v) {
    final s = v.toString().trim();
    final i = int.tryParse(s);
    if (i != null) return i;
    if (s.toLowerCase() == 'ac') return 1;
    if (s.toLowerCase() == 'battery' || s.toLowerCase() == 'pin') return 0;
    return 0;
  }

  /// 🎬 Start auto-hide timer for live controls
  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(_controlsHideDelay, () {
      if (mounted && _showLiveControls) {
        setState(() {
          _showLiveControls = false;
        });
      }
    });
  }

  /// 🎬 Toggle controls visibility on tap
  void _toggleLiveControls() {
    if (!mounted) return;
    debugPrint('🎬 [LiveView] Toggle controls: $_showLiveControls -> ${!_showLiveControls}');
    setState(() {
      _showLiveControls = !_showLiveControls;
    });
    if (_showLiveControls) {
      _startHideControlsTimer();
    }
  }

  /// 🔲 Enter fullscreen mode (in-place, no navigation)
  void _enterFullscreen() {
    debugPrint('🔲 [LiveView] Entering fullscreen mode');

    // 🔥 OPTIMIZED: Hide video during transition to prevent resize jitter
    setState(() => _isTransitioning = true);

    // Set landscape orientation
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Wait for orientation to complete, then show video
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isFullscreen = true;
          _isTransitioning = false; // Show video after transition
        });
        _startHideControlsTimer();
        // ✅ Native MATCH_PARENT layout handles resize automatically - no API call needed
      }
    });
  }

  /// 🔲 Exit fullscreen mode
  void _exitFullscreen() {
    debugPrint('🔲 [LiveView] Exiting fullscreen mode');

    // 🔥 OPTIMIZED: Hide video during transition to prevent resize jitter
    setState(() => _isTransitioning = true);

    // Set portrait orientation
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);

    // Wait for orientation to complete, then show video
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isFullscreen = false;
          _isTransitioning = false; // Show video after transition
        });
        // ✅ Native MATCH_PARENT layout handles resize automatically - no API call needed
      }
    });
  }

  /// 🔥 Setup Native System PiP with PipControllerService
  Future<void> _setupNativePipMode() async {
    try {
      await PipControllerService.instance.initialize();

      final isSupported = await PipControllerService.instance.isPiPSupported();
      if (!isSupported) {
        debugPrint('⚠️ [LiveView] Device does not support PiP');
        return;
      }

      // Register callback for PiP mode changes
      PipControllerService.instance.onPipModeChanged = (bool isInPipMode) {
        if (mounted) {
          setState(() {
            _isInSystemPipMode = isInPipMode;
          });
          debugPrint(
            isInPipMode
                ? '📺 [LiveView] Entered System PiP - hiding UI'
                : '📱 [LiveView] Exited System PiP - showing UI',
          );
        }
      };

      // Enable PiP for this screen
      await PipControllerService.instance.enablePiP();
      debugPrint('✅ [LiveView] Native System PiP enabled');
    } catch (e) {
      debugPrint('❌ [LiveView] Error setting up native PiP: $e');
    }
  }

  void _measureVideoHeight() {
    final context = _videoKey.currentContext;
    if (context == null) return;

    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.hasSize) return;

    final newHeight = renderBox.size.height;
    if ((_videoHeight - newHeight).abs() > 5) {
      // ✅ Larger threshold
      _videoHeight = newHeight;
      if (mounted) setState(() {});
    }
  }

  void _checkAndRestoreStreamAfterInit() {
    if (_device == null || _videoControlsBloc.isClosed) return;
    if (_tuyaDeviceDetail?.isPrivateModeEnabled == true) return;

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final currentState = _videoControlsBloc.state;
      if (!currentState.hasActiveStream && !currentState.isStreamLoading) {
        _videoControlsBloc.add(OpenVideoStreamEvent(_device!.devId));
      }
    });
  }

  void _showAdvancedControls(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AdvancedAudioVideoControls(deviceId: _device!.devId, onClose: () => Navigator.pop(context)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    shouldPiP = (args?["shouldPiP"] as bool?) ?? false;
    routeObserver.subscribe(this, ModalRoute.of(context)!);
    _extractDeviceFromArguments();
    debugPrint('Device extracted from arguments: ${_device?.devId}');
    if (_device != null) {
      _initializeDeviceBlocs();
      DeviceRemoteDataSourceImpl().getDeviceById(_device?.devId ?? '');
      _safeGetDeviceById(_device!.devId);
    }
  }

  // 🔥 RouteAware callbacks - manage Native PiP enable/disable
  @override
  void didPushNext() {
    // Called when a new route has been pushed on top of this route
    // (e.g., navigating from LiveView to Playback)
    final videoControlsBloc = _videoControlsBloc;
    if (!videoControlsBloc.isClosed) {
      videoControlsBloc.add(ToggleVoiceEvent(_device!.devId, false));
      videoControlsBloc.add(ToggleTalkEvent(_device!.devId, false));
      videoControlsBloc.add(ToggleRecordingEvent(_device!.devId, false));
    }
    // Disable PiP when navigating away
    PipControllerService.instance.disablePiP();
  }

  @override
  void didPopNext() {
    // Called when the top route has been popped off, and this route shows up again
    // (e.g., returning from Playback back to LiveView)
    _isReturningFromPlayback = true;

    // 🔧 CRITICAL FIX: Wait for playback P2P to be fully disconnected before restoring live
    // This prevents P2P connection conflicts between playback and live streaming
    _waitForPlaybackAndRestore();
  }

  /// 🔧 FIX: Wait for playback P2P disconnect then restore live stream
  Future<void> _waitForPlaybackAndRestore() async {
    if (!mounted) return;
    // Wait for playback P2P to be fully disconnected (with timeout)
    await _waitForPlaybackDisconnected();

    if (!mounted) return;

    // Additional safety delay after P2P disconnect
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    // Re-enable PiP when returning to LiveView
    PipControllerService.instance.enablePiP();

    // ✅ Force restore live stream when returning from playback
    _forceRestoreLiveStream();
  }

  @override
  void didPop() {
    // Called when this route has been popped off
    debugPrint('👋 [LiveView] didPop - screen popped from navigation stack');
    routeObserver.unsubscribe(this);
  }

  @override
  void didPush() {
    // Called when this route has been pushed
    debugPrint('🎬 [LiveView] didPush - screen pushed to navigation stack');
  }

  @override
  void didUpdateWidget(ViewVideoScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Khôi phục stream nếu cần thiết khi widget được cập nhật
    _checkAndRestoreStream();
  }

  void _showCollectionOverlay() {
    final localization = S.of(context)!;
    _popupOverlayEntry = OverlayEntry(
      builder: (context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return Material(
          color: AppTheme.lightTextColor.withOpacity(0.5), // nền tối mờ như dialog
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 300),
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Center(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 20.w),
                color: Theme.of(context).cardColor, // nền trắng toàn màn
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          width: 340.w,
                          child: Text(
                            localization.collect_favorite_point,
                            style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),

                    // Input
                    CustomTextFormField(
                      label: localization.enter_name,
                      controller: _favoriteNameController,
                      color: AppTheme.getTextColor(context),
                    ),
                    SizedBox(height: 18.h),
                    // Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: _hideCollectionOverlay, child: Text(localization.cancel)),
                        SizedBox(width: 12.w),
                        ElevatedButton(
                          onPressed: () {
                            // handle logic here
                            final name = _favoriteNameController.text.trim();
                            if (name.isEmpty || _ptzPresetBloc == null) {
                              ToastMessage.showErrorToast(localization.please_enter_location_name);
                              return;
                            }

                            _ptzPresetBloc!.add(SetPresetEvent(name));
                            _hideCollectionOverlay();
                          },
                          child: Text(localization.save_location),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    Navigator.of(context, rootNavigator: true).overlay!.insert(_popupOverlayEntry!);
  }

  void _hideCollectionOverlay() {
    _popupOverlayEntry?.remove();
    _popupOverlayEntry = null;
  }

  void _checkAndRestoreStream() {
    if (!mounted || _device == null) return;

    final bInTree = context.read<VideoControlsBloc>();
    debugPrint(
      'VideoControlsBloc field=${identityHashCode(_videoControlsBloc)} '
      'tree=${identityHashCode(bInTree)}',
    );

    if ((_tuyaDeviceDetail?.isPrivateModeEnabled ?? false) != true &&
        !bInTree.state.hasActiveStream &&
        !bInTree.state.isStreamLoading) {
      debugPrint('Khôi phục stream cho device: ${_device!.devId}');
      bInTree.add(OpenVideoStreamEvent(_device!.devId)); // ✅ dùng bloc “đang gắn trong tree”
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_videoControlsBloc.isClosed) {
      _videoControlsBloc.add(ToggleTalkEvent(_device!.devId, false));
      _videoControlsBloc.add(ToggleVoiceEvent(_device!.devId, false));
      _videoControlsBloc.add(ToggleRecordingEvent(_device!.devId, false));
    }
    routeObserver.unsubscribe(this);
    _bitrateTimer?.cancel();
    _dpTimer?.cancel();
    _hideControlsTimer?.cancel();

    // 🔥 Disable Native System PiP when leaving LiveViewScreen
    PipControllerService.instance.disablePiP();

    // ✅ Nếu đang ở PiP thì không dispose stream
    if (_isInSystemPipMode || LivePipManager.instance.isActive) {
      debugPrint('📺 PiP active → giữ stream sống, không dispose bloc');
      return;
    }

    final devId = _tuyaDeviceDetail?.devId;
    if (devId != null && !_videoControlsBloc.isClosed) {
      _videoControlsBloc.add(CloseVideoStreamEvent(devId, 0));
      _videoControlsBloc.add(const DisconnectAllEvent());
    }
    _overlayAnimationController.dispose();
    _resolutionOverlayAnimationController.dispose();
    _ptzPresetBloc?.close();

    _favoriteNameController.dispose();
    super.dispose();
  }

  /// Mở Cloud Storage Purchase Flow với categoryCode là "inspection"
  void _openCloudStoragePurchaseFlow(String type, S localizations) async {
    if (_device == null) {
      ToastMessage.showErrorToast(localizations.service_not_available);
      return;
    }

    // Lấy homeId từ TuyaCameraBloc
    final currentState = _tuyaCameraBloc.state;

    if (currentState is DeviceByIdLoaded) {
      homeId = currentState.device.homeId;
    }

    if (homeId == null) {
      _tuyaCameraBloc.add(const GetCurrentHomeIdEvent());
      return;
    }

    // 🔥 Disable PiP trước khi mở purchase page (để tránh trigger PiP khi mở native Activity)
    await PipControllerService.instance.disablePiP();
    debugPrint('🚫 [LiveView] Disabled PiP before opening purchase page');

    final cloudStorageBloc = CloudStorageInjection.createBloc();

    // Add event để mở purchase page
    cloudStorageBloc.add(
      OpenPurchasePageEvent(deviceId: _device!.devId, homeId: homeId!, language: 'vi', categoryCode: type),
    );

    await Future.delayed(const Duration(seconds: 3));
    await cloudStorageBloc.close();

    // 🔥 Re-enable PiP sau khi quay về
    if (mounted) {
      await PipControllerService.instance.enablePiP();
      debugPrint('✅ [LiveView] Re-enabled PiP after purchase page closed');
    }
  }

  void _safeGetDeviceById(String devId) {
    final s = _tuyaCameraBloc.state;
    if (s is! DeviceByIdLoading && s is! TuyaCameraLoading) {
      _tuyaCameraBloc.add(GetDeviceByIdEvent(devId));
    }
  }

  // ==================== Initialization Methods ====================

  void _initializeBlocs() {
    _videoControlsBloc = context.read<VideoControlsBloc>();
    _audioVisualAlarmBloc = sl<AudioVisualAlarmBloc>();
    _tuyaCameraBloc = sl<TuyaCameraBloc>();
    _ptzControlsBloc = sl<PtzControlsBloc>(); // 🔧 Khởi tạo PTZ controls bloc

    // huy 04/09/2025
    // ✅ Reset video controls state ngay khi khởi tạo để đảm bảo clean state
    _videoControlsBloc.add(const ResetUnifiedControlsEvent());
    // end
  }

  void _extractDeviceFromArguments() {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args != null && args['device'] is TuyaCameraEntity) {
      _device = args['device'] as TuyaCameraEntity;
    }
  }

  void _initializeDeviceBlocs() async {
    if (_device == null) return;

    _isInitialized = true;
    // Chỉ tạo PTZPresetBloc MỘT LẦN - không tạo lại nếu đã tồn tại
    if (_ptzPresetBloc == null) {
      _ptzPresetBloc = sl<PTZPresetBloc>(param1: _device!.devId, param2: 0);
      print('🆕 [LiveView] Created new PTZPresetBloc: ${_ptzPresetBloc.hashCode}');
    } else {
      print('♻️ [LiveView] Reusing existing PTZPresetBloc: ${_ptzPresetBloc.hashCode}');
    }
    // _ptzPresetBloc?.add(LoadPresetListEvent());
    // Khởi tạo giá trị ban đầu cho human tracking từ device
    _tuyaCameraBloc.add(GetDeviceByIdEvent(_device?.devId ?? ""));
    // 🔧 Khởi tạo PTZ controls với deviceId
    _ptzControlsBloc.add(InitializePtzControlsEvent(deviceId: _device!.devId, channel: 0));

    // 📹 Fetch multi-lens video segmentation model
    _fetchVideoSegmentationModel();

    // Chỉ mở video stream nếu không ở chế độ private
    _checkAndOpenVideoStreamIfNotPrivate();
    await Future.delayed(const Duration(milliseconds: 300));

    _videoControlsBloc.add(InitializeUnifiedControlsEvent(_device!.devId));
    _tuyaCameraBloc.add(GetWifiSignalStrengthEvent(deviceId: _device!.devId));

    // 🔋 Khởi tạo polling pin sau khi device đã sẵn sàng
    _loadPowerData();
  }

  /// Fetch video segmentation model for multi-lens cameras
  Future<void> _fetchVideoSegmentationModel() async {
    if (_device == null) return;

    try {
      final dataSource = MultiCameraNativeDataSourceImpl();
      final result = await dataSource.getCameraVideoSegmentationModel(_device!.devId);

      if (result != null && mounted) {
        final model = VideoSegmentationModel.fromMap(result);
        setState(() {
          _videoSegmentationModel = model;
          _isSegmentationModelLoading = false; // 🔥 FIX: Set loading false after fetch
        });

        if (model.supported) {
          debugPrint('📹 [LiveView] Multi-lens camera detected: ${model.totalSplitNum} lenses');
          debugPrint('📹 [LiveView] Align type: ${model.alignInfo?.alignType}');
        } else {
          debugPrint('📹 [LiveView] Single lens camera');
        }
      } else if (mounted) {
        // 🔥 FIX: Also set loading false if no result
        setState(() {
          _isSegmentationModelLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ [LiveView] Error fetching video segmentation: $e');
      // 🔥 FIX: Set loading false on error too
      if (mounted) {
        setState(() {
          _isSegmentationModelLoading = false;
        });
      }
    }
  }

  void _checkAndOpenVideoStreamIfNotPrivate() {
    final shouldOpenStream = _tuyaDeviceDetail?.isPrivateModeEnabled == false;

    if (shouldOpenStream && !_videoControlsBloc.isClosed) {
      final currentState = _videoControlsBloc.state;
      if (!currentState.hasActiveStream && !currentState.isStreamLoading) {
        _videoControlsBloc.add(OpenVideoStreamEvent(_device!.devId));

        // Simulate first frame rendered after a delay (temporary until native integration)
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && !_videoControlsBloc.isClosed && _videoControlsBloc.state.hasActiveStream) {
            _videoControlsBloc.add(const FirstFrameRenderedEvent());
          }
        });
      }
    } else {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _tuyaDeviceDetail == null && !_videoControlsBloc.isClosed) {
          _forceOpenVideoStream();
        }
      });
    }
  }

  void _forceOpenVideoStream() {
    if (_device != null && !_videoControlsBloc.isClosed) {
      debugPrint('🚀 Force opening video stream for ${_device!.devId}');
      _videoControlsBloc.add(OpenVideoStreamEvent(_device!.devId));

      // Simulate first frame rendered after a delay (temporary until native integration)
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && !_videoControlsBloc.isClosed && _videoControlsBloc.state.hasActiveStream) {
          _videoControlsBloc.add(const FirstFrameRenderedEvent());
        }
      });
    }
  }

  /// Force restore live stream when returning from playback
  Future<void> _forceRestoreLiveStream() async {
    if (_device == null || _videoControlsBloc.isClosed) return;

    // Skip if in private mode
    if (_tuyaDeviceDetail?.isPrivateModeEnabled == true) {
      debugPrint('🔒 [LiveView] Skip restore - private mode enabled');
      return;
    }

    // Check if stream is still alive
    final currentState = _videoControlsBloc.state;
    debugPrint('🔄 [LiveView] Returning from playback - hasActiveStream: ${currentState.hasActiveStream}');

    // 🔧 SMART RESTORE: Only recreate stream if it's actually lost or in error state
    // This avoids unnecessary loading when stream is still healthy
    if (currentState.hasActiveStream && currentState.streamError == null) {
      debugPrint('✅ [LiveView] Stream is healthy, no need to restore');

      // Just ensure first frame is marked as rendered if stream is active
      if (!currentState.isFirstFrameRendered) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted && !_videoControlsBloc.isClosed) {
            _videoControlsBloc.add(const FirstFrameRenderedEvent());
          }
        });
      }

      // Reset flag
      setState(() {
        _isReturningFromPlayback = false;
      });
      return;
    }

    // Only reset and recreate if stream is truly lost or has errors
    debugPrint('⚠️ [LiveView] Stream lost or has errors, recreating P2P connection');

    // Close any problematic stream
    if (currentState.hasActiveStream) {
      debugPrint('🛑 [LiveView] Closing problematic stream before reconnecting');
      _videoControlsBloc.add(CloseVideoStreamEvent(_device!.devId, 0));
      await Future.delayed(const Duration(milliseconds: 300));
    }

    _videoControlsBloc.add(const ResetUnifiedControlsEvent());

    // Wait for playback P2P cleanup
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted || _videoControlsBloc.isClosed) return;

      debugPrint('🔄 [LiveView] Creating new P2P connection for live streaming');
      _videoControlsBloc.add(OpenVideoStreamEvent(_device!.devId));

      // Give time for P2P connection to stabilize
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && !_videoControlsBloc.isClosed && _videoControlsBloc.state.hasActiveStream) {
          debugPrint('🎬 [LiveView] First frame rendered after playback return');
          _videoControlsBloc.add(const FirstFrameRenderedEvent());

          // Reset flag after video is restored
          if (mounted) {
            setState(() {
              _isReturningFromPlayback = false;
            });
          }
        }
      });
    });
  }

  /// Enhanced DP setting với retry mechanism
  Future<void> _setDpValueWithRetry({
    required String dpCode,
    required bool value,
    required String featureName,
    int maxRetries = 2,
  }) async {
    if (_device == null) return;
    // Clear cache và set DP value
    _tuyaCameraBloc.add(ClearCacheEvent());
    _tuyaCameraBloc.add(SetDpValueEvent(deviceId: _device!.devId, dpCode: dpCode, value: value));
    // Đợi kết quả, dù fail vẫn fetch lại
    await Future.delayed(const Duration(milliseconds: 500));

    // ⚠️ Luôn gọi lại GetDeviceByIdEvent để đồng bộ dù có thành công hay không
    _tuyaCameraBloc.add(GetDeviceByIdEvent(_device!.devId));

    // Đợi một chút để kiểm tra kết quả
    await Future.delayed(const Duration(milliseconds: 500));

    // Kiểm tra state consistency nếu có _tuyaDeviceDetail
    bool isStateCorrect = _checkStateConsistency(dpCode, value);

    if (!isStateCorrect && maxRetries > 0) {
      await _setDpValueWithRetry(dpCode: dpCode, value: value, featureName: featureName, maxRetries: maxRetries - 1);
    } else {
      debugPrint('❌ [$featureName] State still inconsistent after all retries');
    }
  }

  Future<void> _handleWireless(BuildContext ctx) async {
    if (_isWireless) return;
    setState(() {
      _isWireless = true;
    });

    final currentValue = _tuyaDeviceDetail?.isAwakeWireless ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.wirelessAwake, value: newValue, featureName: 'wirelessAwake');
  }

  Future<void> _handleBasicFlip(BuildContext ctx) async {
    if (_isBasicFlip) return;
    setState(() {
      _isBasicFlip = true;
    });

    final currentValue = _tuyaDeviceDetail?.isFlipBasic ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.basicFlip, value: newValue, featureName: 'flipBasic');
  }

  /// Kiểm tra state consistency cho specific DP code
  bool _checkStateConsistency(String dpCode, bool expectedValue) {
    if (_tuyaDeviceDetail == null) return false;

    switch (dpCode) {
      case DpCodes.floodlightSwitch:
        return _tuyaDeviceDetail!.isFloodlightEnabled == expectedValue;
      case DpCodes.basicPrivate:
        return _tuyaDeviceDetail!.isPrivateModeEnabled == expectedValue;
      case DpCodes.alarm:
        return _tuyaDeviceDetail!.isAlarmEnabled == expectedValue;
      case DpCodes.motionTracking:
        return _tuyaDeviceDetail!.isMotionTrackingEnabled == expectedValue;
      case DpCodes.humanoidFilter:
        return _tuyaDeviceDetail!.isHumanoidFilterEnabled == expectedValue;
      case DpCodes.cruiseSwitch:
        return _tuyaDeviceDetail!.isCruiseSwitchEnabled == expectedValue;
      case DpCodes.basicWdr:
        return _tuyaDeviceDetail!.isWdrEnabled == expectedValue;
      case DpCodes.wirelessAwake:
        return _tuyaDeviceDetail!.isAwakeWireless == expectedValue;
      case DpCodes.basicFlip:
        return _tuyaDeviceDetail!.isFlipBasic == expectedValue;
      default:
        return true;
    }
  }

  // ==================== Feature Handling Methods ====================
  void _handleDpFeatureTap(String dpCode, FeatureType type) {
    debugPrint("Feature tapped: $dpCode");
    // Ưu tiên xử lý theo dpCode trước
    switch (dpCode) {
      case DpCodes.alarm:
        _handleAlarmAction(context);
        return;
      case DpCodes.basicPrivate:
        _handlePrivateModeAction(context);
        return;
      case DpCodes.turnOnOffLight:
        _handleFloodlightAction(context);
        return;
      case DpCodes.motionTracking:
        _handleHumanTrackingAction(context);
        return;
      case DpCodes.humanoidFilter:
        _handleHumanoidFilterAction(context);
      case DpCodes.cruiseSwitch:
        _handleCruiseSwitch(context);
        return;
      case DpCodes.basicWdr:
        _handleWrdBasic(context);
        return;
      case DpCodes.wirelessAwake:
        _handleWireless(context);
      case DpCodes.basicFlip:
        _handleBasicFlip(context);
        return;
    }

    // Nếu không thuộc dpCode thì xử lý theo FeatureType
    switch (type) {
      case FeatureType.HD:
        _showResolutionSelector();
        break;
      case FeatureType.CruiseStatus:
      default:
        ToastMessage.showDevToast(message: "Tính năng đang được phát triển: $dpCode", context: context);
    }
  }

  void _changeVideoQuality(bool isHD) {
    if (_device == null || _videoControlsBloc.isClosed) return;
    final newQuality = isHD ? 4 : 2;
    _videoControlsBloc.add(SetVideoQualityEvent(_device!.devId, newQuality));
  }

  void _handleSuccessMessages(VideoControlsState state) {
    if (state.isFavoriteScreenshot == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _favoriteThumbnailPath = state.screenshotPath;
          });
        }
      });
    }
    if (state.screenshotSuccess) {
      if (state.screenshotPath != null && mounted && context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.mounted) {
            ScreenshotOverlayService.instance.showScreenshotPreview(
              context: context,
              screenshotPath: state.screenshotPath!,
              displayDuration: const Duration(seconds: 5),
            );
            // Sau khi show overlay, reset state để không show lại nữa
            _videoControlsBloc.add(ClearScreenshotPreviewEvent());
          }
        });
      }
    }
  }
  // ==================== Specific Feature Action Handlers ====================

  /// Xử lý sự kiện Human Tracking (Motion Tracking)
  Future<void> _handleHumanTrackingAction(BuildContext ctx) async {
    if (_isHumanTrackingLoading) {
      return;
    }
    setState(() {
      _isHumanTrackingLoading = true;
    });

    final currentValue = _tuyaDeviceDetail?.isMotionTrackingEnabled ?? false;
    final newValue = !currentValue;

    // Sử dụng enhanced method với retry mechanism
    await _setDpValueWithRetry(dpCode: DpCodes.motionTracking, value: newValue, featureName: 'Motion Tracking');
  }

  //Xử lý sự kiện _isHumanoidFilter
  Future<void> _handleHumanoidFilterAction(BuildContext ctx) async {
    if (_isHumanoidFilter) return;
    setState(() {
      _isHumanoidFilter = true;
    });
    final currentValue = _tuyaDeviceDetail?.isHumanoidFilterEnabled ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.humanoidFilter, value: newValue, featureName: 'Humanoid Filter');
  }

  /// Xử lý sự kiện Private Mode
  Future<void> _handlePrivateModeAction(BuildContext ctx) async {
    if (_isPrivateModeLoading) return;
    setState(() {
      _isPrivateModeLoading = true;
    });

    final currentValue = _tuyaDeviceDetail?.isPrivateModeEnabled ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.basicPrivate, value: newValue, featureName: 'Private Mode');
  }

  /// Xử lý sự kiện Floodlight (Đèn pha)
  Future<void> _handleFloodlightAction(BuildContext ctx) async {
    if (_isHeadLightLoading) return;
    setState(() {
      _isHeadLightLoading = true;
    });

    final currentValue = _tuyaDeviceDetail?.isFloodlightEnabled ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.floodlightSwitch, value: newValue, featureName: 'Floodlight');
  }

  Future<void> _handleCruiseSwitch(BuildContext ctx) async {
    if (_isCruiseSwitch) return;
    setState(() {
      _isCruiseSwitch = true;
    });

    final currentValue = _tuyaDeviceDetail?.isCruiseSwitchEnabled ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.cruiseSwitch, value: newValue, featureName: 'CruiseSwitch');
  }

  Future<void> _handleWrdBasic(BuildContext ctx) async {
    if (_isWrdBasic) return;
    setState(() {
      _isWrdBasic = true;
    });

    final currentValue = _tuyaDeviceDetail?.isWdrEnabled ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.basicWdr, value: newValue, featureName: 'wrdBasic');
  }

  Future<void> _handleAlarmAction(BuildContext ctx) async {
    if (_isAlarmLoading) return;
    setState(() {
      _isAlarmLoading = true;
    });

    final currentValue = _tuyaDeviceDetail?.isAlarmEnabled ?? false;
    final newValue = !currentValue;

    await _setDpValueWithRetry(dpCode: DpCodes.alarm, value: newValue, featureName: 'Alarm');
  }

  // 🔧 Updated method to get HD state for UI display
  bool _getHDState() {
    if (_videoControlsBloc.isClosed) {
      return false;
    }

    final currentQuality = _videoControlsBloc.state.videoQuality;
    return currentQuality > 2; // HD if quality > 2
  }

  // ==================== UI Builder Methods ====================
  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    if (_device == null) return _buildErrorScreen();
    return WillPopScope(
      onWillPop: () async {
        await navigatorKey.currentState?.pushNamedAndRemoveUntil(AppRoutes.bottomNavigation, (route) => false);
        return false; // ✅ Không cho pop mặc định nữa
      },
      child: MultiBlocProvider(
        providers: _buildBlocProviders(),
        child: MultiBlocListener(
          listeners: [
            BlocListener<TuyaCameraBloc, TuyaCameraState>(
              listener: (context, state) {
                if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;

                // 🔥 Log wirelessElectricity (DP 145) giống PowerManagement
                if (state is DpJsonValueLoaded && state.dpCode == '145') {
                  wirelessElectricity = _parseDouble(state.value);
                }

                if (state is TuyaCameraDpSetSuccess) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    if (mounted && _device != null) {
                      _safeGetDeviceById(_device!.devId);
                    }
                  });
                } else if (state is DeviceByIdLoaded) {
                  LoaddingIndicator.hide(context);
                  setState(() {
                    _tuyaDeviceDetail = state.device;
                  });
                  if (_tuyaDeviceDetail == null) return;
                }
                if (state is CurrentHomeIdLoaded) {
                  setState(() {
                    homeId = state.homeId;
                  });
                } else if (state is WifiSignalStrengthLoaded) {
                  setState(() {
                    _wifiSignalStrength = state.signalStrength;
                    _isWifiSignalLoading = false;
                  });
                } else if (state is WifiSignalStrengthError) {
                  setState(() {
                    _wifiSignalStrength = null;
                    _isWifiSignalLoading = false;
                  });
                } else if (state is TuyaCameraLoading) {
                  setState(() {
                    _isWifiSignalLoading = true;
                  });
                }
                if (mounted) {
                  setState(() {
                    _isHumanTrackingLoading = false;
                    _isPrivateModeLoading = false;
                    _isHeadLightLoading = false;
                    _isAlarmLoading = false;
                    _isHumanoidFilter = false;
                    _isCruiseSwitch = false;
                    _isWrdBasic = false;
                    _isWireless = false;
                    _isBasicFlip = false;
                  });
                }
              },
            ),
          ],
          child: PopScope(
            canPop: !_isFullscreen, // Prevent pop when in fullscreen
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop && _isFullscreen) {
                _exitFullscreen(); // Exit fullscreen instead of popping
              }
            },
            child: Scaffold(
              appBar:
                  (_isInSystemPipMode || _isFullscreen)
                      ? null
                      : _buildAppBar(() {
                        _showAdvancedControls(context);
                      }), // 🔥 Hide appBar in PiP or Fullscreen
              body:
                  _isFullscreen
                      ? _buildBody(localizations) // No SafeArea in fullscreen
                      : _buildBody(localizations),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    final localization = S.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localization.error_title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localization.device_info_not_found),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
              },
              child: Text(localization.back),
            ),
          ],
        ),
      ),
    );
  }

  List<BlocProvider> _buildBlocProviders() {
    return [
      BlocProvider<VideoControlsBloc>.value(value: _videoControlsBloc),
      BlocProvider<TuyaCameraBloc>.value(value: _tuyaCameraBloc),
      BlocProvider<PtzControlsBloc>.value(value: _ptzControlsBloc),
      if (_ptzPresetBloc != null) BlocProvider<PTZPresetBloc>.value(value: _ptzPresetBloc!),
    ];
  }

  PreferredSizeWidget _buildAppBar(VoidCallback? onTap) {
    return appBar(
      _device?.name ?? "",
      context,
      (_tuyaDeviceDetail ?? _device)?.devId ?? "",
      (_tuyaDeviceDetail ?? _device)!,
      icon: Icons.settings_input_svideo,
      onTapSettingVideo: onTap,
      () async {
        if (shouldPiP) {
          await navigatorKey.currentState?.pushNamedAndRemoveUntil(
            AppRoutes.bottomNavigation,
            (route) => false, // Xoá toàn bộ stack
          );
        }
        Navigator.pop(context);
      },
    );
  }

  Widget _buildBody(S localizations) {
    return MultiBlocListener(
      listeners: [
        // Listen to SleepBloc state changes for private mode
        BlocListener<SleepBloc, SleepState>(
          listener: (context, state) {
            if (state is SleepScheduleEnabled) {
              debugPrint('🔄 Sleep schedule changed: ${state.enabled}');
            }
          },
        ),
        // Listen to AudioVisualAlarmBloc state changes for alarm mode
        BlocListener<AudioVisualAlarmBloc, AudioVisualAlarmState>(
          listener: (context, state) {
            if (state is AudioVisualAlarmLoaded && mounted) {
              setState(() {});
            }
          },
        ),
      ],
      child: BlocBuilder<VideoControlsBloc, VideoControlsState>(
        builder: (context, state) {
          return _buildMainContent(state, localizations, _tuyaDeviceDetail ?? _device);
        },
      ),
    );
  }

  Widget _buildMainContent(VideoControlsState state, S localizations, TuyaCameraEntity? device) {
    // Chỉ khôi phục stream nếu không ở chế độ private
    if (_tuyaDeviceDetail?.isPrivateModeEnabled == false &&
        _device != null &&
        !state.hasActiveStream &&
        !state.isStreamLoading &&
        !_videoControlsBloc.isClosed) {
      // Delay một chút để tránh call liên tục
    } else if (state.screenshotSuccess) {
      _handleSuccessMessages(state);
    }

    return GestureDetector(
      onTap: () {
        if (_showPTZOverlay) {
          // _hidePTZOverlay();
        }
        if (_showResolutionOverlay) {
          _hideResolutionSelector();
        }
      },
      child:
          _isInSystemPipMode
              ? _buildPipOnlyView() // 🔥 PiP: CHỈ AndroidView thuần
              : Stack(
                fit: StackFit.expand,
                // Normal/Fullscreen: Same widget tree, different visibility
                children: [
                  // Video and controls layout
                  if (_isFullscreen)
                    // Fullscreen: Video fills entire screen
                    Positioned.fill(
                      // 🔥 OPTIMIZED: Fade video during fullscreen transition to hide resize jitter
                      child: AnimatedOpacity(
                        opacity: _isTransitioning ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 150),
                        child: VideoSectionWidget(
                        isFullScreen: _isFullscreen,
                        key: _videoKey, // CRITICAL: Same key always
                        isReturningFromPlayback: _isReturningFromPlayback,
                        onFullScreenPressed: _exitFullscreen,
                        pipFullScreen: () async {
                          await LivePipManager.instance.stopPiP();
                          await Future.delayed(const Duration(milliseconds: 100));
                          if (!mounted) return;
                          await navigatorKey.currentState?.pushNamedAndRemoveUntil(
                            "/view-video",
                            (route) => false,
                            arguments: {
                              "device": device,
                              "devId": device!.devId,
                              "title": device.name,
                              "shouldPiP": true,
                            },
                          );
                        },
                        device: _device!,
                        onPipStarted: () async {
                          if (mounted) setState(() {});
                          await Future.delayed(const Duration(milliseconds: 150));
                          if (!mounted) return;
                          await navigatorKey.currentState?.pushNamedAndRemoveUntil(
                            AppRoutes.bottomNavigation,
                            (route) => false,
                          );
                        },
                        onClose: () {
                          debugPrint("📺 [LiveView] In-app PiP closed");
                          _videoControlsBloc.add(CloseVideoStreamEvent(device!.devId, 0));
                          setState(() {});
                        },
                        videoControlsState: state,
                        isPrivateModeEnabled: _tuyaDeviceDetail?.isPrivateModeEnabled ?? false,
                        localizations: localizations,
                        segmentationModel: _videoSegmentationModel,
                        isSegmentationModelLoading: _isSegmentationModelLoading, // 🔥 FIX
                        multiLensLayoutMode: _multiLensLayoutMode,
                        onLensSelected: (index) {
                          setState(() => _selectedLensIndex = index);
                          debugPrint('📹 [LiveView] Selected lens: $index');
                        },
                        showOverlayControls: false,
                        onVideoTap: _toggleLiveControls,
                      ),
                      ), // Close AnimatedOpacity
                    )
                  else
                    // Normal: Video with fixed height in CustomScrollView to support fill remaining
                    Positioned.fill(
                      child: CustomScrollView(
                        physics: _showPTZOverlay ? NeverScrollableScrollPhysics() : BouncingScrollPhysics(),
                        slivers: [
                          // 1. Video Section
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: (_multiLensLayoutMode == MultiLensLayoutMode.split) ? 480.h : 280.h,
                              // 🔥 OPTIMIZED: Fade video during transition to hide resize jitter
                              child: AnimatedOpacity(
                                opacity: _isTransitioning ? 0.0 : 1.0,
                                duration: const Duration(milliseconds: 150),
                                child: VideoSectionWidget(
                                key: _videoKey, // CRITICAL: Same key always
                                isFullScreen: _isFullscreen,
                                isReturningFromPlayback: _isReturningFromPlayback,
                                onFullScreenPressed: _enterFullscreen,
                                pipFullScreen: () async {
                                  await LivePipManager.instance.stopPiP();
                                  await Future.delayed(const Duration(milliseconds: 100));
                                  if (!mounted) return;
                                  await navigatorKey.currentState?.pushNamedAndRemoveUntil(
                                    "/view-video",
                                    (route) => false,
                                    arguments: {
                                      "device": device,
                                      "devId": device!.devId,
                                      "title": device.name,
                                      "shouldPiP": true,
                                    },
                                  );
                                },
                                device: _device!,
                                onPipStarted: () async {
                                  if (mounted) setState(() {});
                                  await Future.delayed(const Duration(milliseconds: 150));
                                  if (!mounted) return;
                                  await navigatorKey.currentState?.pushNamedAndRemoveUntil(
                                    AppRoutes.bottomNavigation,
                                    (route) => false,
                                  );
                                },
                                onClose: () {
                                  debugPrint("📺 [LiveView] In-app PiP closed");
                                  _videoControlsBloc.add(CloseVideoStreamEvent(device!.devId, 0));
                                  setState(() {});
                                },
                                videoControlsState: state,
                                isPrivateModeEnabled: _tuyaDeviceDetail?.isPrivateModeEnabled ?? false,
                                localizations: localizations,
                                segmentationModel: _videoSegmentationModel,
                                isSegmentationModelLoading: _isSegmentationModelLoading, // 🔥 FIX
                                multiLensLayoutMode: _multiLensLayoutMode,
                                onLensSelected: (index) {
                                  setState(() => _selectedLensIndex = index);
                                  debugPrint('📹 [LiveView] Selected lens: $index');
                                },
                                showOverlayControls: _showLiveControls,
                                onVideoTap: _toggleLiveControls,
                              ),
                              ), // Close AnimatedOpacity
                            ),
                          ),

                          // 2. UI Controls (hidden in PiP/Fullscreen)
                          if (!_isInSystemPipMode && !_isFullscreen) ...[
                            // Main Control Bar
                            SliverToBoxAdapter(
                              child: MainControlBarWidget(
                                isActive: state.hasActiveStream,
                                device: _device!,
                                videoControlsState: state,
                                onScreenshotTap: () {
                                  debugPrint('📺 [LiveView] Screenshot tapped, isSnapShot: ${state.isSnapShot}');
                                  if (!_videoControlsBloc.isClosed) {
                                    _videoControlsBloc.add(TakeScreenshotEvent(_device!.devId, 0, state.isSnapShot));
                                  }
                                },
                                onVideoTap: () {
                                  debugPrint('📺 [LiveView] Video recording toggle tapped ${state.isRecording}');
                                  if (!_videoControlsBloc.isClosed) {
                                    _videoControlsBloc.add(ToggleRecordingEvent(_device!.devId, !state.isRecording));
                                  }
                                },
                                onMicTap: () async {
                                  // 🔥 Disable PiP trước khi request permission để tránh crash
                                  await PipControllerService.instance.disablePiP();

                                  final granted = await requestPermission(permission: Permission.microphone);

                                  // 🔥 Re-enable PiP sau khi permission dialog đóng
                                  if (mounted) {
                                    await PipControllerService.instance.enablePiP();
                                  }

                                  if (!granted) {
                                    debugPrint("❌ Microphone permission denied");
                                    return;
                                  }
                                  if (!_videoControlsBloc.isClosed) {
                                    _videoControlsBloc.add(ToggleTalkEvent(_device!.devId, !state.isTalkEnabled));
                                  }
                                },
                                onMoreTap: _showMoreOptions,
                              ),
                            ),

                            // PTZ Overlay OR Features List
                            if (_showPTZOverlay)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: PTZOverlay(
                                  _overlayAnimation,
                                  isSplit: _multiLensLayoutMode == MultiLensLayoutMode.pip,
                                  hidePTZOverlay: _hidePTZOverlay,
                                  showdialog: _showCollectionOverlay,
                                  devId: _device!.devId,
                                  topHeight: _videoHeight,
                                  ptzPresetBloc: _ptzPresetBloc,
                                ),
                              )
                            else
                              SliverToBoxAdapter(
                                child: Column(
                                  children: [
                                    FeaturesSectionWidget(
                                      isActiveColor: state.isFirstFrameRendered,
                                      localization: S.of(context),
                                      isAlarmLoading: _isAlarmLoading,
                                      isHumanTrackingLoading: _isHumanTrackingLoading,
                                      isHeadLightLoading: _isHeadLightLoading,
                                      dps: _tuyaDeviceDetail?.dps ?? {},
                                      onFeatureTap: _handleDpFeatureTap,
                                      videoControlsState: state,
                                      tuyaDeviceDetail: _tuyaDeviceDetail,
                                      features: generateFeatureLiveViewFromDps(_tuyaDeviceDetail?.dps ?? {}),
                                    ),
                                    StatusCardsSectionWidget(
                                      isActive: state.isFirstFrameRendered,
                                      onEventTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (_) => CategoryDetailScreen(
                                                  day: DateTime.now(),
                                                  title: _device?.name ?? 'Camera',
                                                  items: const [],
                                                  msgSrcId: _device?.devId,
                                                  onfresh: () async {},
                                                ),
                                          ),
                                        );
                                      },
                                      device: _tuyaDeviceDetail ?? _device!,
                                      onPlaybackTap: () async {
                                        await Navigator.pushNamed(
                                          context,
                                          '/playback-view',
                                          arguments: {'device': _tuyaDeviceDetail ?? _device, 'mode': 'playback'},
                                        );

                                        if (!mounted) return;
                                        // 🔥 Wait for playback P2P to be fully disconnected (state-based sync)
                                        await _waitForPlaybackDisconnected();
                                        if (!mounted) return;
                                        if (!_videoControlsBloc.isClosed && !_videoControlsBloc.state.hasActiveStream) {
                                          debugPrint('📺 [LiveView] Opening live stream after playback cleanup');
                                          _videoControlsBloc.add(OpenVideoStreamEvent(_device!.devId));
                                        }
                                      },
                                      onServiceTap: () => _openCloudStoragePurchaseFlow('inspection', localizations),
                                      onServiceCloudTap: () => _openCloudStoragePurchaseFlow('cloud', localizations),
                                      onExpiredTap: () {},
                                    ),
                                    SizedBox(height: 20.h),
                                    if (_tuyaDeviceDetail?.dps != null)
                                      Padding(padding: const EdgeInsets.symmetric(horizontal: 16.0)),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),

                  // 🔥 Hide all overlays in System PiP mode
                  if (!_isInSystemPipMode) ...[
                    // PTZ Overlay - với RepaintBoundary để tối ưu performance
                    // if (_showPTZOverlay)
                    //   RepaintBoundary(
                    //     child: PTZOverlay(
                    //       _overlayAnimation,
                    //       hidePTZOverlay: _hidePTZOverlay,
                    //       showdialog: _showCollectionOverlay,
                    //       devId: _device!.devId,
                    //       topHeight: _videoHeight,
                    //     ),
                    //   ),

                    // 🎬 Top right indicators with auto-hide (hide in fullscreen)
                    if (!_isFullscreen)
                      Positioned(
                        top: 21.h,
                        right: 10.w,
                        child: AnimatedOpacity(
                          opacity: _showLiveControls ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: IgnorePointer(
                            ignoring: !_showLiveControls,
                            child: _buildTopRightIndicators(_isFullscreen),
                          ),
                        ),
                      ),

                    // 🔲 Fullscreen controls overlay
                    // NOTE: No Positioned.fill tap layer here -  handles onVideoTap
                    // This allows sub-view drag/tap to work properly in fullscreen
                    if (_isFullscreen && _showLiveControls) ...[
                      // Close button (top right)
                      Positioned(
                        top: 20.h,
                        right: 20.w,
                        child: GestureDetector(
                          onTap: _exitFullscreen,
                          child: SizedBox(
                            width: 40.r,
                            height: 40.r,

                            child: Icon(Icons.close, color: Colors.white, size: 24.sp),
                          ),
                        ),
                      ),

                      // Camera name (top left)
                      Positioned(
                        top: 50.h,
                        left: 50.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8.r)),
                          child: Text(
                            _device?.name ?? '',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: MediaQuery.of(context).orientation == Orientation ? 9.sp : 5.sp,
                            ),
                          ),
                        ),
                      ),

                      // Bottom controls
                      Positioned(
                        bottom: 19.h,
                        left: 0.w,
                        right: 0.w,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 8.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40.r),
                              color: Colors.black.withOpacity(0.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Screenshot
                                _buildFullscreenControlButton(
                                  icon: Icons.camera_alt,
                                  onTap: () {
                                    if (!_videoControlsBloc.isClosed) {
                                      _videoControlsBloc.add(TakeScreenshotEvent(_device!.devId, 0, state.isSnapShot));
                                    }
                                  },
                                ),

                                _buildFullscreenControlButton(
                                  img:
                                      !state.isTalkEnabled
                                          ? "assets/images/live/ri_mic_2.svg"
                                          : "assets/images/live/ri_mic_2_active.svg",
                                  isActive: state.isTalkEnabled,
                                  onTap: () async {
                                    // 🔥 Disable PiP trước khi request permission để tránh crash

                                    if (!_videoControlsBloc.isClosed) {
                                      _videoControlsBloc.add(ToggleTalkEvent(_device!.devId, !state.isTalkEnabled));
                                    }
                                  },
                                ),
                                // Record
                                _buildFullscreenControlButton(
                                  icon: state.isRecording ? Icons.stop : Icons.videocam,
                                  isActive: state.isRecording,
                                  onTap: () {
                                    if (!_videoControlsBloc.isClosed) {
                                      _videoControlsBloc.add(ToggleRecordingEvent(_device!.devId, !state.isRecording));
                                    }
                                  },
                                ),
                                // Voice
                                _buildFullscreenControlButton(
                                  icon: state.isVoiceEnabled ? Icons.volume_up : Icons.volume_off,
                                  onTap: () {
                                    if (!_videoControlsBloc.isClosed) {
                                      _videoControlsBloc.add(ToggleVoiceEvent(_device!.devId, !state.isVoiceEnabled));
                                    }
                                  },
                                ),
                                // HD Quality
                                _buildFullscreenControlButton(
                                  icon: Icons.hd,
                                  onTap: () {
                                    _showResolutionSelector();
                                    _startHideControlsTimer();
                                  },
                                ),
                                // PTZ Controls
                                _buildFullscreenControlButton(
                                  icon: Icons.control_camera,
                                  isActive: _showFullscreenPTZ,
                                  onTap: () {
                                    setState(() => _showFullscreenPTZ = !_showFullscreenPTZ);
                                    _startHideControlsTimer();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // PTZ Joystick (small, bottom-right)
                      if (_showFullscreenPTZ)
                        Positioned(
                          bottom: 70.h,
                          right: 15.w,
                          child: BlocBuilder<PtzControlsBloc, PtzControlsState>(
                            builder: (context, ptzState) {
                              return PtzJoystickWidget(
                                size: 150.r,
                                knobRadius: 15.r,
                                onUserInteraction: _startHideControlsTimer,
                                showZoomControls: ptzState.isZoomSupported,
                                backgroundColor: Colors.black,
                                backgroundOpacity: 0.6,
                              );
                            },
                          ),
                        ),
                    ],

                    // Resolution Selector Overlay - LAST to be on top
                    if (_showResolutionOverlay)
                      RepaintBoundary(
                        child: ResolutionSelectorOverlayWidget(
                          overlayAnimation: _resolutionOverlayAnimation,
                          videoQuality: state.videoQuality,
                          hideOverlay: _hideResolutionSelector,
                          initialIsHD: _getHDState(),
                          onQualityChanged: (newQuality) {
                            _videoControlsBloc.add(SetVideoQualityEvent(_device!.devId, newQuality));
                          },
                          supportedQualities: state.supportedQualities,
                        ),
                      ),
                  ], // 🔥 End of conditional overlays
                ],
              ),
    );
  }

  //  ! 🔥 Build PiP-only view - CHỈ AndroidView thuần, không có gì khác
  Widget _buildPipOnlyView() {
    final size = MediaQuery.of(context).size;
    return Container(
      color: Colors.black,
      child: SizedBox.expand(
        // 🔥 Fill toàn bộ PiP window thay vì Center
        child:
            Platform.isAndroid
                ? VideoStreamWidget(
                  deviceId: _device!.devId,
                  channel: 0,
                  height: size.height / ScreenUtil().scaleHeight, // 🔥 Remove .h scaling
                  autoStart: true,
                  showControls: false,
                  creationParams: {
                    'devId': _device!.devId,
                    'mode': 'live',
                    'width': size.width.toInt(),
                    'height': size.height.toInt(),
                    'isLandscape': MediaQuery.of(context).orientation == Orientation.landscape,
                  },
                )
                : UiKitView(
                  viewType: 'tuya_camera_view',
                  creationParams: {
                    'deviceId': _device!.devId,
                    'width': size.width.toInt(),
                    'height': size.height.toInt(),
                    'isLandscape': MediaQuery.of(context).orientation == Orientation.landscape,
                  },
                  creationParamsCodec: const StandardMessageCodec(),
                ),
      ),
    );
  }

  /// Build control button for fullscreen
  Widget _buildFullscreenControlButton({
    IconData? icon,
    String? img,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: () {
        onTap();
        _startHideControlsTimer();
      },
      child: SizedBox(
        width: 30.w,
        height: 30.h,
        // decoration: BoxDecoration(color: isActive ? Colors.red : Colors.black54),
        child: icon != null ? Icon(icon, color: Colors.white, size: 12.sp) : SvgPicture.asset(img!),
      ),
    );
  }

  void _showMoreOptions() {
    debugPrint("okokok");

    setState(() {
      _showPTZOverlay = true;
      // _multiLensLayoutMode = MultiLensLayoutMode.pip;
    });
    _overlayAnimationController.forward();
  }

  void _hidePTZOverlay() {
    _overlayAnimationController.reverse().then((_) {
      if (mounted) {
        setState(() {
          _showPTZOverlay = false;
        });
      }
    });
  }

  void _showResolutionSelector() {
    if (_device != null && !_videoControlsBloc.isClosed) {
      _videoControlsBloc.add(FetchVideoQualityEvent(_device!.devId));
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

  /// 🔥 Wait for playback P2P to be fully disconnected (state-based sync)
  Future<void> _waitForPlaybackDisconnected() async {
    final playbackBloc = sl<PlaybackBloc>();

    debugPrint('⏳ [LiveView] Checking playback P2P status...');
    debugPrint('📊 [LiveView] Current playback P2P status: ${playbackBloc.p2pStatus}');

    // If already disconnected, return immediately
    if (playbackBloc.p2pStatus == PlaybackP2PStatus.disconnected) {
      debugPrint('✅ [LiveView] Playback P2P already disconnected');
      return;
    }

    // Wait for disconnected status (with timeout)
    final completer = Completer<void>();
    StreamSubscription? subscription;

    subscription = playbackBloc.stream.listen((state) {
      if (state is PlaybackP2PStatusChanged && state.status == PlaybackP2PStatus.disconnected) {
        debugPrint('✅ [LiveView] Playback P2P disconnected via state change');
        if (!completer.isCompleted) {
          completer.complete();
        }
        subscription?.cancel();
      }
    });

    try {
      await completer.future.timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('⚠️ [LiveView] Timeout waiting for playback disconnect, proceeding anyway');
        },
      );
    } finally {
      subscription.cancel();
    }
  }

  /// Build row chứa Multi-lens controls và WiFi Signal Indicator
  Widget _buildTopRightIndicators(bool isFullScreen) {
    final isMultiLens = _videoSegmentationModel?.supported == true && _videoSegmentationModel!.totalSplitNum == 2;
    final isWifi = _tuyaDeviceDetail?.categoryCode != 'dghsxj_1w_1';

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Multi-lens layout controls (only for dual-lens cameras)
        // Multi-lens layout toggle (only for dual-lens cameras)
        if (isMultiLens) ...[
          MultiLensLayoutControls(
            layoutMode: _multiLensLayoutMode,

            onToggleLayoutMode: () {
              setState(() {
                _multiLensLayoutMode =
                    _multiLensLayoutMode == MultiLensLayoutMode.split
                        ? MultiLensLayoutMode.pip
                        : MultiLensLayoutMode.split;
              });
            },
          ),
          SizedBox(width: 8.w),
        ],
        // WiFi Signal Indicator
        _buildWifiSignalIndicator(isWifi),
      ],
    );
  }

  /// Build WiFi Signal Strength Indicator Widget
  Widget _buildWifiSignalIndicator(bool isWifi) {
    // WiFi và Battery độc lập - chỉ cần bitrate để hiển thị
    final hasWifiData = _wifiSignalStrength != null;
    final hasBatteryData = wirelessElectricity != null && wirelessElectricity! > 0;

    // Parse signal strength to int
    int signalValue = hasWifiData ? (int.tryParse(_wifiSignalStrength!) ?? 0) : 0;

    // Determine signal quality and color for WiFi
    Color wifiColor;
    IconData wifiIcon;

    if (signalValue >= 80) {
      wifiColor = Colors.green;
      wifiIcon = Icons.signal_wifi_4_bar;
    } else if (signalValue >= 60) {
      wifiColor = Colors.lightGreen;
      wifiIcon = Icons.signal_wifi_4_bar;
    } else if (signalValue >= 40) {
      wifiColor = Colors.orange;
      wifiIcon = Icons.network_wifi_3_bar;
    } else if (signalValue >= 20) {
      wifiColor = Colors.deepOrange;
      wifiIcon = Icons.network_wifi_2_bar;
    } else {
      wifiColor = Colors.red;
      wifiIcon = Icons.network_wifi_1_bar;
    }
    int batteryLevelFromPercent(double percent) {
      if (percent <= 0) return 0;
      if (percent <= 12) return 1;
      if (percent <= 25) return 2;
      if (percent <= 37) return 3;
      if (percent <= 50) return 4;
      if (percent <= 62) return 5;
      if (percent <= 75) return 6;
      if (percent <= 87) return 7;
      return 8;
    }

    final level = batteryLevelFromPercent(wirelessElectricity ?? 0);
    // Determine battery color
    Color batteryColor;

    if ((wirelessElectricity ?? 0) >= 60) {
      batteryColor = Colors.green;
    } else if ((wirelessElectricity ?? 0) >= 30) {
      batteryColor = Colors.orange;
    } else {
      batteryColor = Colors.red;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.withOpacity(0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // WiFi indicator (độc lập)
          if (isWifi && hasWifiData) ...[Icon(wifiIcon, color: wifiColor, size: 20.sp), SizedBox(width: 4.w)],
          // Battery indicator (độc lập)
          if (!isWifi && hasBatteryData) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 5.w,
              children: [
                SizedBox(
                  child: SvgPicture.asset(
                    alignment: Alignment.center,
                    'assets/images/battery/fluent_battery-$level-regular.svg',
                    width: 20.sp,
                    height: 20.sp,
                    color: batteryColor, // nếu muốn tint màu
                  ),
                ),

                Text(
                  '${wirelessElectricity!.toInt()}%',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 12.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(width: 4.w),
          ],
          // Bitrate luôn hiển thị
          if ((isWifi && hasWifiData) || (!isWifi && hasBatteryData))
            Container(width: 1.w, height: 14.h, color: Colors.black, margin: EdgeInsets.symmetric(horizontal: 8.w)),
          Text(
            '$_currentBitRate KB/S',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 12.sp, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
