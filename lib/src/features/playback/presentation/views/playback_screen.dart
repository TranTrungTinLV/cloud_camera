/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/views/playback_screen.dart
///
/// ✅ Purpose: Video playback screen with clean architecture
/// ✅ Main features:
/// - Video playback with timeline controls
/// - Recording and audio controls
/// - Warning alerts display
/// - Native platform integration
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/map_speed_to_text.dart';
import 'package:camera_app/src/features/alert_message/presentation/bloc/alert_bloc.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/bloc/cloud_playback_bloc.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/view/cloud_playback_tab.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/calendar_bloc/calendar_bloc.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/playback_bloc.dart' hide LoadAvailableDaysEvent;
import 'package:camera_app/src/features/playback/presentation/services/playback_event_channel_manager.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/alert_widget.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/control_grid_widget.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/download_progress_dialog.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/playback_video_widget.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/tuya_timeline_widget.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/tuya_camera_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/tuya_camera_state.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/control_videos_routers/control_widget_routes.dart';
import 'package:camera_app/src/features/videos/presentation/services/pip_controller_service.dart';
import 'package:camera_app/src/widgets/appBar/appBar.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/calendar/playback_calendar_widget.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class PlaybackScreen extends StatefulWidget {
  const PlaybackScreen({super.key});

  @override
  State<PlaybackScreen> createState() => _PlaybackScreenState();
}

class _PlaybackScreenState extends State<PlaybackScreen> with TickerProviderStateMixin {
  // ============= CONSTANTS =============
  static const _methodChannel = MethodChannel('tuya_playback');
  bool isPlay = false;
  bool _isPaused = false;
  // ============= STATE VARIABLES =============
  bool _isRecording = false;
  bool _isAudioOn = false;
  int _ignoreTicks = 0;
  Timer? _unlockTimer;
  double _currentValue = 40.0;
  DateTime _selectedDate = DateTime.now();
  FeatureType? _selectedFeature;
  List<PlaybackListEntity> _playbackSegments = [];
  late TabController _tabController;
  int _timelineUnitMode = 60; // Default: 60 seconds (1 minute)
  bool _isUserSeeking = false; // Track when user is manually seeking
  DateTime? _lastAutoJumpTime; // Prevent too frequent auto-jumps
  bool _isDownloadSelectionMode = false; // Track download selection mode
  final GlobalKey _timelineKey = GlobalKey();
  bool _isDownloading = false; // Track download state
  final ValueNotifier<double> _timelineValueNotifier = ValueNotifier(0);
  final ValueNotifier<int> _downloadProgressNotifier = ValueNotifier<int>(0);
  bool _wasPlayingBeforeDownload = false; // Track playback state before download
  bool _isLoadingPlayback = true; // Track loading state for video and seeking
  int _retryCount = 0; // Track retry attempts to force widget rebuild
  bool _isCalendarDialogOpen = false; // Prevent multiple calendar dialogs

  // ============= SPEED CONTROL VARIABLES =============
  List<int> _supportedSpeeds = [1]; // Default to 1x only
  int _currentSpeedIndex = 0;
  String _currentSpeedText = "1×";
  bool _speedsLoaded = false;
  bool _isFullscreen = false;
  bool isShowArrowBottom = false;

  // ============= CONTROLLERS & BLOCS =============
  late AnimationController _animationController;
  late VideoControlsBloc _unifiedVideoControlsBloc;
  late TuyaCameraBloc _tuyaCameraBloc;
  PlaybackBloc? _playbackBloc; // 🔧 FIX: Store reference for dispose cleanup

  // ============= DEVICE DATA =============

  TuyaCameraEntity? _device;

  String? _deviceId;
  int? homeId;
  // String? _mode;
  int _channel = 0;

  // ============= EVENT CHANNEL MANAGER =============
  final _eventManager = PlaybackEventChannelManager();
  late Function(dynamic) _eventListener;

  @override
  void initState() {
    super.initState();
    _setupEventChannelListener(); // Setup listener đầu tiên
    _initializeControllers();
    _tabController = TabController(length: 2, vsync: this);
    // _loadWarnings();
    // context.read<AlertBloc>().add(LoadAlertTypesEvent());
  }

  void _syncTabWithStorage() {
    final hasSdCard = _device?.isSdCard == true;

    if (!hasSdCard) {
      // ❌ Không có SD → nhảy sang Đám mây (index = 1)
      if (_tabController.index != 1) {
        _tabController.animateTo(1);
      }
    } else {
      // ✅ Có SD → về Cục bộ (index = 0)
      if (_tabController.index != 0) {
        _tabController.animateTo(0);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 🔧 FIX: Store PlaybackBloc reference here (before dispose) to avoid deactivated widget error
    _playbackBloc ??= context.read<PlaybackBloc>();
    if (_deviceId == null) {
      _extractRouteArguments();
    }
  }

  @override
  void dispose() {
    // 🔧 CRITICAL: Call cleanup asynchronously but don't await (dispose can't be async)
    // This ensures proper P2P cleanup before returning to live view
    _cleanupResources();

    super.dispose();
  }

  // ============= INITIALIZATION METHODS =============

  void _initializeControllers() {
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _unifiedVideoControlsBloc = sl<VideoControlsBloc>();
    _tuyaCameraBloc = sl<TuyaCameraBloc>();
  }

  // void _loadWarnings() {
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     context.read<MessageBloc>().add(LoadAllWarnings());
  //   });
  // }

  void _extractRouteArguments() {
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args == null) return;

    _device = args['device'] as TuyaCameraEntity?;

    if (_device == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncTabWithStorage();
    });
    setState(() {
      _currentValue = 0.0;
    });

    _deviceId = _device!.devId;
    _channel = 0;
    // final mode = args['mode'] as String? ?? 'playback';

    // ✅ Delay nhỏ để đảm bảo listener đã hoàn toàn ready
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        _fetchPlaybackData();
        _loadSupportedSpeeds();
        _queryTimeSlicesForCurrentDate();
      }
    });
  }

  /// Query time slices for current date to enable seek
  Future<void> _queryTimeSlicesForCurrentDate() async {
    if (_deviceId == null) return;
    try {
      await _methodChannel.invokeMethod('queryRecordTimeSliceByDay', {
        'devId': _deviceId,
        'year': _selectedDate.year,
        'month': _selectedDate.month,
        'day': _selectedDate.day,
      });
    } catch (e) {
      debugPrint('❌ [PlaybackScreen] queryRecordTimeSliceByDay error: $e');
    }
  }

  void _fetchPlaybackData() {
    context.read<AlertBloc>().add(
      LoadAlertDaysEvent(year: _selectedDate.year, month: _selectedDate.month, devId: _device!.devId),
    );
  }

  void _cleanupResources() {
    if (_deviceId != null) {
      _stopNativePlayback();

      // Cleanup cloud playback nếu đang ở tab cloud
      if (_device != null) {
        final cloudBloc = sl<CloudPlaybackBloc>();
        cloudBloc.add(DestroyCloudPlaybackEvent(_device!.devId));
        debugPrint('🗑️ [PlaybackScreen] Destroying cloud playback for: ${_device!.devId}');
      }
    }
    // Remove listener from singleton manager
    _eventManager.removeListener(_eventListener);

    // 🔧 Safe dispose animation controller
    if (_animationController.isAnimating) {
      _animationController.stop();
    }
    _animationController.dispose();
    _downloadProgressNotifier.dispose();
  }
  // ============= SPEED CONTROL METHODS =============

  void _loadSupportedSpeeds() {
    if (_deviceId == null) return;
    context.read<PlaybackBloc>().add(LoadSupportedSpeedsEvent(_deviceId!));
  }

  Future<void> _setPlaybackSpeed(int speed) async {
    if (_deviceId == null) return;

    try {
      // 1️⃣ Gửi event sang PlaybackBloc
      context.read<PlaybackBloc>().add(SetSpeedEvent(_deviceId!, speed));

      // 2️⃣ Update UI ngay lập tức
      setState(() {
        _currentSpeedText = mapSpeedToText(speed);
      });
    } catch (e) {
      ToastMessage.showErrorToast('${S.of(context)!.error_change_speed}: $e');
    }
  }

  // ============= EVENT CHANNEL METHODS =============

  void _setupEventChannelListener() {
    _eventListener = _handleEventChannelData;
    _eventManager.addListener(_eventListener);
  }

  /// Safely cast dynamic map to Map<String, dynamic>
  Map<String, dynamic>? _safeMapCast(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  void _handleEventChannelData(dynamic event) {
    try {
      final eventMap = _safeMapCast(event);
      if (eventMap == null) return;

      final eventType = eventMap['event'] as String?;
      if (eventType == null) return;
      switch (eventType) {
        case 'date_change_loading':
          // Handle loading event for date change (Android only)
          final loading = eventMap['loading'] as bool? ?? true;
          // if (mounted && loading) {
          //   setState(() {
          //     _isLoadingPlayback = true;
          //   });
          //   debugPrint('🔄 [PlaybackScreen] Date change loading started');
          // }
          break;
        case 'onPlaybackSegments':
          final segments = eventMap['segments'];
          // NOTE: Không set _isLoadingPlayback = true ở đây vì đã set từ _handleDateSelection
          // Loading sẽ được tắt khi nhận first_frame_rendered hoặc khi không có segments
          if (segments != null) {
            _handlePlaybackSegments(segments);
          } else {
            // Không có segments - tắt loading vì không có video để phát
            if (mounted) {
              setState(() {
                _isLoadingPlayback = false;
                _playbackSegments = [];
              });
            }
          }
          break;

        case 'playback_paused':
          if (mounted) {
            setState(() {
              isPlay = false;
              _isPaused = true;
            });
          }
          break;
        case 'playback_failed':
          final errorCode = eventMap['errCode'];
          if (mounted) {
            setState(() {
              _isLoadingPlayback = false;
            });
          }
          debugPrint("Lỗi playback:::::$errorCode");
          context.read<PlaybackBloc>().add(PlaybackFailureEvent(errorCode));
        case 'playback_resumed':
          if (mounted) {
            setState(() {
              isPlay = true;
              _isPaused = false;
            });
          }
          break;
        case 'onPlaybackTick':
          final tickData = eventMap['eventData'];
          if (tickData != null) _handlePlaybackTick(tickData);
          break;
        case 'first_frame_rendered':
          // Video đã thực sự sẵn sàng phát - tắt loading
          debugPrint('✅ [PlaybackScreen] First frame rendered - video ready');
          if (mounted) {
            setState(() {
              _isLoadingPlayback = false;
            });
          }
          break;
        case 'playback_speed_changed':
          final deviceId = eventMap['deviceId'];
          final speedText = eventMap['speedText'];
          if (deviceId == _deviceId) {
            setState(() {
              _currentSpeedText = speedText;
            });
          }
          break;
        case 'download_progress':
          final progress = eventMap['progress'] as int?;
          if (progress != null && mounted) {
            _downloadProgressNotifier.value = progress;
          }
          break;
        case 'download_completed':
          if (mounted) {
            _isDownloading = false;
            _downloadProgressNotifier.value = 0;
            DownloadProgressDialog.close(context);
            ToastMessage.showSuccessToast(S.of(context)!.video_save_library);

            // Resume playback (fire and forget)
            _resumePlaybackIfNeeded();
          }
          break;
        case 'download_failed':
          if (mounted) {
            _isDownloading = false;
            _downloadProgressNotifier.value = 0;
            DownloadProgressDialog.close(context);
            // Resume playback (fire and forget)
            _resumePlaybackIfNeeded();
          }
          break;
        case 'playback_finished':
          // Handle playback finished event để auto-jump sang segment tiếp theo
          _handlePlaybackFinished();
          break;
        case 'p2p_recovery_needed':
          // Handle P2P recovery needed event
          debugPrint('⚠️ [PlaybackScreen] P2P recovery needed');
          _handleP2PRecovery();
          break;
        case 'playback_timeout':
          // Handle playback timeout event
          final segment = eventMap['segment'] as String?;
          final message = eventMap['message'] as String?;
          debugPrint('❌ [PlaybackScreen] Playback timeout for segment: $segment - $message');
          _handlePlaybackTimeout();
          break;
        case 'continuous_play_limit_reached':
          // Handle continuous play limit
          debugPrint('⚠️ [PlaybackScreen] Continuous play limit reached');
          if (mounted) {
            setState(() {
              isPlay = false;
              _isPaused = true;
            });
          }
          break;
        default:
          break;
      }
    } catch (e) {
      debugPrint("❌ [PlaybackScreen] Error processing event: $e");
    }
  }

  void _handlePlaybackSegments(dynamic segments) {
    try {
      final segmentsList =
          segments is List<dynamic> ? segments : (segments is List ? List<dynamic>.from(segments) : null);

      if (segmentsList == null) return;

      final parsedSegments = segmentsList.map(_parseSegment).toList();

      if (mounted) {
        setState(() {
          _playbackSegments = parsedSegments;
          // ✅ FIX: Chỉ set isPlay = true khi có segments
          isPlay = parsedSegments.isNotEmpty;
        });
        _animationController.value = 1.0;

        // ✅ Tắt loading sau khi nhận segments (video sẽ bắt đầu render)
        // Future.delayed(const Duration(milliseconds: 500), () {
        //   if (mounted) {
        //     setState(() {
        //       _isLoadingPlayback = false;
        //     });
        //   }
        // });

        if (parsedSegments.isNotEmpty) {
          final firstSegment = parsedSegments.first;
          final firstStartSeconds =
              firstSegment.startTime
                  .difference(
                    DateTime(firstSegment.startTime.year, firstSegment.startTime.month, firstSegment.startTime.day),
                  )
                  .inSeconds;

          setState(() {
            _currentValue = firstStartSeconds.toDouble();
          });

          final startOfDay =
              DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day).millisecondsSinceEpoch ~/ 1000;
          // final endOfDay = startOfDay + 86400;
          context.read<AlertBloc>().add(
            LoadAlertListForDayEvent(
              startTime: startOfDay,
              msgCodes: ['ipc_motion', 'ipc_human', 'ipc_bang'],
              devId: _device!.devId,
            ),
          );
          // // Auto play: seek đến đầu segment đầu tiên
          // if (_deviceId != null) {
          //   context.read<PlaybackBloc>().add(SeekPlaybackEvent(_deviceId!, firstStartSeconds));
          // }
        } else {
          // ✅ FIX: Không có video cho ngày này - tắt loading và reset currentValue
          debugPrint('⚠️ [PlaybackScreen] No segments for this date - turning off loading');
          setState(() {
            _isLoadingPlayback = false;
            _currentValue = 0.0;
          });
        }
      }
    } catch (e) {
      debugPrint("❌ [PlaybackScreen] Error parsing segments: $e");
      // Clear loading on error
      if (mounted) {
        setState(() {
          _isLoadingPlayback = false;
        });
      }
    }
  }

  PlaybackListEntity _parseSegment(dynamic item) {
    final segmentMap = _safeMapCast(item);
    if (segmentMap == null) return _createEmptySegment();

    try {
      final startTime = (segmentMap['startTime'] as int?) ?? 0;
      final endTime = (segmentMap['endTime'] as int?) ?? 0;
      final videoType = (segmentMap['videoType'] as int?) ?? 0;

      return PlaybackListEntity(
        startTime: DateTime.fromMillisecondsSinceEpoch(startTime * 1000),
        endTime: DateTime.fromMillisecondsSinceEpoch(endTime * 1000),
        recordType: videoType == 0 ? 'all' : 'event',
        did: '',
        channel: 0,
      );
    } catch (e) {
      return _createEmptySegment();
    }
  }

  PlaybackListEntity _createEmptySegment() {
    final now = DateTime.now();
    return PlaybackListEntity(startTime: now, endTime: now, recordType: 'all', did: '', channel: 0);
  }

  void _handlePlaybackTick(dynamic eventData) {
    final data = _safeMapCast(eventData);
    if (data == null) return;

    final timestamp = data['timestamp'] as int?;
    final zeroClock = data['zeroClock'] as int?;
    if (timestamp == null || zeroClock == null) return;

    final currentValue = timestamp - zeroClock;
    if (currentValue < 0 || currentValue > 86400) return;

    // Handle ignore ticks (for seek debouncing)
    if (_ignoreTicks > 0) {
      _ignoreTicks--;
      return;
    }

    _updatePlaybackPosition(currentValue.toDouble());
    _checkAndJumpToNextSegment(currentValue.toDouble());
  }

  void _updatePlaybackPosition(double value) {
    setState(() {
      _currentValue = value;
    });
  }

  void _checkAndJumpToNextSegment(double currentTime) {
    // Don't auto-jump if user is seeking
    if (_isUserSeeking) {
      return;
    }

    // Prevent too frequent auto-jumps (wait at least 2 seconds between jumps)
    if (_lastAutoJumpTime != null) {
      final timeSinceLastJump = DateTime.now().difference(_lastAutoJumpTime!);
      if (timeSinceLastJump.inSeconds < 2) {
        return;
      }
    }

    // Find current segment
    final currentSegment = _findSegmentForTime(currentTime);
    if (currentSegment == null) return;

    final segmentEnd = currentSegment.endTime.secondsFromStartOfDay;
    final timeUntilEnd = segmentEnd - currentTime;

    // Check if reached end of segment (within 2 seconds to be safe)
    if (timeUntilEnd <= 2.0 && timeUntilEnd > 0) {
      // Find next segment
      final currentIndex = _playbackSegments.indexOf(currentSegment);
      if (currentIndex < _playbackSegments.length - 1) {
        final nextSegment = _playbackSegments[currentIndex + 1];
        final nextSegmentStart = nextSegment.startTime.secondsFromStartOfDay.toInt();

        // Update last jump time
        _lastAutoJumpTime = DateTime.now();

        setState(() {
          _currentValue = nextSegmentStart.toDouble();
          _ignoreTicks = 2; // Minimal ignore for smooth auto-jump
        });

        if (_deviceId != null) {
          context.read<PlaybackBloc>().add(SeekPlaybackEvent(_deviceId!, nextSegmentStart));
        }
      }
    }
  }

  //  Handle playback finished event từ iOS
  void _handlePlaybackFinished() {
    if (_isUserSeeking) {
      return;
    }

    // Find current segment based on _currentValue
    final currentSegment = _findSegmentForTime(_currentValue);
    if (currentSegment == null) {
      return;
    }

    // Find next segment
    final currentIndex = _playbackSegments.indexOf(currentSegment);
    if (currentIndex < _playbackSegments.length - 1) {
      final nextSegment = _playbackSegments[currentIndex + 1];
      final nextSegmentStart = nextSegment.startTime.secondsFromStartOfDay.toInt();

      setState(() {
        _currentValue = nextSegmentStart.toDouble();
        _ignoreTicks = 2; // Minimal ignore ticks
      });

      if (_deviceId != null) {
        context.read<PlaybackBloc>().add(SeekPlaybackEvent(_deviceId!, nextSegmentStart));
      }
    }
  }

  Future<void> _stopNativePlayback() async {
    try {
      await _methodChannel.invokeMethod('stopPlayback', {'devId': _deviceId});
      await _methodChannel.invokeMethod('forceDisconnect', {'devId': _deviceId});
    } catch (e) {
      debugPrint('❌ Error stopping native playback: $e');
    }
  }

  /// 🔧 Destroy P2P connection properly to prevent conflicts with live streaming
  Future<void> _destroyP2PConnection() async {
    if (_deviceId == null) return;

    try {
      // According to SDK documentation: Must unregister listener and destroy P2P object
      await _methodChannel.invokeMethod('destroyP2P', {'devId': _deviceId});
      debugPrint('✅ [PlaybackScreen] P2P connection destroyed successfully');
    } catch (e) {
      debugPrint('❌ [PlaybackScreen] Error destroying P2P connection: $e');
    }
  }

  void _handleP2PRecovery() async {
    debugPrint('🔧 [PlaybackScreen] Starting P2P recovery...');
    if (!mounted) return;

    setState(() {
      _isLoadingPlayback = true;
      isPlay = false;
      _retryCount++; // Force widget rebuild to recreate native view
    });

    // Wait a bit for native view to reinitialize and auto-connect
    await Future.delayed(const Duration(seconds: 2));

    // Try to reload segments
    if (mounted) {
      try {
        // Reload segments for current date (native view handles connection internally)
        await _methodChannel.invokeMethod('queryRecordTimeSliceByDay', {
          'devId': _deviceId,
          'year': _selectedDate.year,
          'month': _selectedDate.month,
          'day': _selectedDate.day,
        });
      } catch (e) {
        debugPrint('❌ [PlaybackScreen] P2P recovery failed: $e');
        if (mounted) {
          setState(() {
            _isLoadingPlayback = false;
          });
          // Show error to user
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(S.of(context)!.camera_connection_interrupted), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  void _handlePlaybackTimeout() {
    debugPrint('⏱️ [PlaybackScreen] Handling playback timeout...');
    if (!mounted) return;

    setState(() {
      isPlay = false;
      _isPaused = true;
    });

    // Try recovery after timeout
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _handleP2PRecovery();
      }
    });
  }

  /// Handle retry connection when user presses retry button on error screen
  Future<void> _handleRetryConnection() async {
    debugPrint('🔄 [PlaybackScreen] User triggered retry connection...');
    if (!mounted || _deviceId == null) return;

    // Reset error state in bloc
    context.read<PlaybackBloc>().add(ResetPlaybackStateEvent());

    setState(() {
      _isLoadingPlayback = true;
      isPlay = false;
      _isPaused = false;
      _playbackSegments = [];
      _currentValue = 0.0;
    });
    try {
      // 1. Force disconnect to cleanup any stale connections
      await _methodChannel.invokeMethod('forceDisconnect', {'devId': _deviceId});
      debugPrint('✅ [PlaybackScreen] Force disconnected before retry');
      // Wait for cleanup
      await Future.delayed(const Duration(milliseconds: 500));
      // 2. Force widget rebuild - native view will auto-connect when recreated
      if (mounted) {
        setState(() {
          _retryCount++; // Increment to change widget key and force rebuild
        });
      }
      // Wait for native view to initialize and auto-connect
      await Future.delayed(const Duration(milliseconds: 800));
      // 3. Query segments for current date (native view handles connection internally)
      if (mounted) {
        await _methodChannel.invokeMethod('queryRecordTimeSliceByDay', {
          'devId': _deviceId,
          'year': _selectedDate.year,
          'month': _selectedDate.month,
          'day': _selectedDate.day,
        });
        debugPrint('✅ [PlaybackScreen] Queried segments for retry');
      }
    } catch (e) {
      debugPrint('❌ [PlaybackScreen] Retry connection failed: $e');
      if (mounted) {
        setState(() {
          _isLoadingPlayback = false;
        });
        ToastMessage.showErrorToast(S.of(context)!.camera_connection_interrupted);
      }
    }
  }

  // ============= PLAYBACK CONTROL METHODS =============
  PlaybackListEntity? _findSegmentForTime(double time) {
    try {
      return _playbackSegments.firstWhere((seg) {
        final start = seg.startTime.secondsFromStartOfDay;
        final end = seg.endTime.secondsFromStartOfDay;
        return time >= start && time <= end;
      });
    } catch (_) {
      return null;
    }
  }

  void _handleSeek(double value) {
    final targetTimestamp = value.toInt();
    // Mark as user seeking and show loading
    setState(() {
      _isUserSeeking = true;
      _isLoadingPlayback = true;
    });

    final segment = _findSegmentForTime(value);
    if (segment == null) {
      ToastMessage.showErrorToast(S.of(context)!.no_video_at_this_time);
      setState(() {
        _isUserSeeking = false;
        _isLoadingPlayback = false;
      });
      return;
    }

    final segmentStart = segment.startTime.secondsFromStartOfDay.toInt();
    final segmentEnd = segment.endTime.secondsFromStartOfDay.toInt();
    final clampedTimestamp = targetTimestamp.clamp(segmentStart, segmentEnd);

    setState(() {
      _currentValue = clampedTimestamp.toDouble();
      _ignoreTicks = 2;
    });

    if (_deviceId != null) {
      context.read<PlaybackBloc>().add(SeekPlaybackEvent(_deviceId!, clampedTimestamp));

      // Clear user seeking flag and loading after a delay
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _isUserSeeking = false;
            _isLoadingPlayback = false;
          });
        }
      });
    } else {
      setState(() {
        _isUserSeeking = false;
        _isLoadingPlayback = false;
      });
    }
  }

  void _handleSpeedChange() {
    if (!_speedsLoaded || _supportedSpeeds.isEmpty) {
      ToastMessage.showErrorToast(S.of(context)!.speed_list_not_loaded);
      return;
    }

    // Cycle to next supported speed
    _currentSpeedIndex = (_currentSpeedIndex + 1) % _supportedSpeeds.length;
    final nextSpeed = _supportedSpeeds[_currentSpeedIndex];

    // Set the new speed
    _setPlaybackSpeed(nextSpeed);
  }

  // ============= RECORDING METHODS =============

  void _handleStartLocalRecording() {
    final recordFilePath = _generateRecordFilePath();

    context.read<PlaybackBloc>().add(
      StartLocalRecordingEvent(did: _deviceId!, channel: _channel, recordFilePath: recordFilePath, enableVoice: true),
    );

    context.read<PlaybackBloc>().add(ForceIFrameEvent(did: _deviceId!, channel: _channel));
  }

  String _generateRecordFilePath() {
    return '/storage/emulated/0/recordings/${DateTime.now().millisecondsSinceEpoch}.prv';
  }

  void _handleStopLocalRecording() {
    context.read<PlaybackBloc>().add(StopLocalRecordingEvent(_deviceId!));
  }

  void _handleConvertSnapshot() {
    context.read<PlaybackBloc>().add(
      ConvertSnapshotEvent(
        yuvData: Uint8List(0), // TODO: Replace with actual data
        width: 1920,
        height: 1080,
      ),
    );

    setState(() {
      _selectedFeature = null;
    });
  }

  // ============= FEATURE TOGGLE METHODS =============

  void toggleFeature(FeatureType feature) {
    switch (feature) {
      case FeatureType.record:
        _toggleRecording();
        break;
      case FeatureType.audio:
        _toggleAudio();
        break;
      case FeatureType.capture:
        _handleConvertSnapshot();
        break;
      case FeatureType.speed:
        _handleSpeedChange();
        break;
      case FeatureType.download:
        _handleDownloadVideo();
        break;
      default:
        _toggleGenericFeature(feature);
    }
  }

  void _toggleRecording() {
    if (_isRecording) {
      _handleStopLocalRecording();
      _updateRecordingState(false, null);
    } else {
      _handleStartLocalRecording();
      _updateRecordingState(true, FeatureType.record);
    }
  }

  void _updateRecordingState(bool isRecording, FeatureType? feature) {
    setState(() {
      _isRecording = isRecording;
      _selectedFeature = feature;
    });
  }

  void _toggleAudio() {
    context.read<PlaybackBloc>().add(
      ToggleAudioPlaybackEvent(
        did: _deviceId!,
        channel: _channel,
        isPlayControl: !_isAudioOn,
        mute: _isAudioOn ? 1 : 0,
      ),
    );

    _updateAudioState();
  }

  void _updateAudioState() {
    setState(() {
      _isAudioOn = !_isAudioOn;
      _selectedFeature = _isAudioOn ? FeatureType.audio : null;
    });
  }

  void _toggleGenericFeature(FeatureType feature) {
    setState(() {
      _selectedFeature = _selectedFeature == feature ? null : feature;
    });
  }

  void _handleDownloadVideo() async {
    final state = _timelineKey.currentState;
    if (state == null) {
      return;
    }

    if (_isDownloadSelectionMode) {
      // User wants to cancel selection mode
      try {
        await (state as dynamic).disableSelectionMode();

        setState(() {
          _isDownloadSelectionMode = false;
          _selectedFeature = null;
        });
      } catch (e) {
        ToastMessage.showErrorToast(S.of(context)!.error_cancel_video_selection);
      }
    } else {
      // Enable selection mode
      try {
        await (state as dynamic).enableSelectionMode(minLength: 10, maxLength: 300);
        setState(() {
          _isDownloadSelectionMode = true;
          _selectedFeature = FeatureType.download;
        });
      } catch (e) {}
    }
  }

  void _handleConfirmDownload() async {
    if (!_isDownloadSelectionMode) return;

    final state = _timelineKey.currentState;
    if (state == null) {
      return;
    }

    try {
      final result = await (state as dynamic).finishSelection();
      if (result != null) {
        final startTime = result['startTime'] as int;
        final duration = result['duration'] as int;
        // Call native download API
        await _downloadVideo(startTime, duration);

        setState(() {
          _isDownloadSelectionMode = false;
          _selectedFeature = null;
        });
      }
    } catch (e) {}
  }

  Future<void> _downloadVideo(int startTime, int duration) async {
    try {
      // Save current playback state
      _wasPlayingBeforeDownload = isPlay && !_isPaused;

      _isDownloading = true;
      _downloadProgressNotifier.value = 0;

      // Show progress dialog
      DownloadProgressDialog.show(context, _downloadProgressNotifier);

      // Start download
      await _methodChannel.invokeMethod('downloadVideo', {
        'devId': _deviceId,
        'startTime': startTime,
        'duration': duration,
      });
    } on PlatformException catch (e) {
      if (mounted) {
        _isDownloading = false;
        _downloadProgressNotifier.value = 0;
        DownloadProgressDialog.close(context);

        // Show specific error message based on error code
        if (e.code == 'NO_VIDEO_DATA') {
          ToastMessage.showErrorToast(S.of(context)!.no_video_in_selected_segment);
        } else {
          ToastMessage.showErrorToast(mapErrorToDisplayMessage(context, e.message!) ?? 'Lỗi khi tải video');
        }

        // Try to resume if was playing
        await _resumePlaybackIfNeeded();
      }
    } catch (e) {
      debugPrint('❌ [Download] Error: $e');
      if (mounted) {
        _isDownloading = false;
        _downloadProgressNotifier.value = 0;
        DownloadProgressDialog.close(context);
        ToastMessage.showErrorToast('${S.of(context)!.video_save_error}: $e');

        // Try to resume if was playing
        await _resumePlaybackIfNeeded();
      }
    }
  }

  Future<void> _resumePlaybackIfNeeded() async {
    if (_wasPlayingBeforeDownload && _deviceId != null && mounted) {
      try {
        await _methodChannel.invokeMethod('resumePlayback', {'devId': _deviceId});
      } catch (e) {
        debugPrint('⚠️ [Download] Resume error: $e');
      }
      _wasPlayingBeforeDownload = false;
    }
  }

  bool isActive(FeatureType feature) {
    switch (feature) {
      case FeatureType.record:
        return _isRecording;
      case FeatureType.audio:
        return _isAudioOn;
      case FeatureType.download:
        return _isDownloadSelectionMode;
      default:
        return _selectedFeature == feature;
    }
  }

  // ============= UI METHODS =============

  /// Hiển thị dialog chọn ngày
  Future<DateTime?> _showCalendarDialog() async {
    debugPrint("Height:::::${MediaQuery.of(context).size.height}");
    DateTime tempSelected = _selectedDate;
    return showDialog<DateTime>(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                backgroundColor: Theme.of(context).colorScheme.surface,
                contentPadding: EdgeInsets.zero,
                content: Container(
                  padding: EdgeInsets.symmetric(horizontal: 24.h),
                  alignment: Alignment.center,
                  height: MediaQuery.of(context).size.height / 2.5.h,
                  width: 350.w,
                  child: Center(
                    child: BlocProvider.value(
                      value: context.read<CalendarBloc>(),
                      child: PlaybackCalendarWidget(
                        deviceId: _deviceId!,
                        selectedDate: tempSelected,
                        onDateSelected: (date) {
                          setStateDialog(() {
                            tempSelected = date;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                // ),
              );
            },
          ),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 8.w),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(6.r)),
      child: GestureDetector(
        onTap: _handleDateSelection,
        child: Row(
          children: [
            Icon(Icons.arrow_left, size: 20.sp),
            Text(
              DateFormat('dd-MM-yyyy').format(_selectedDate),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
            ),

            Icon(Icons.arrow_right, size: 20.sp),
          ],
        ),
      ),
    );
  }

  void _enterFullscreen() {
    debugPrint('🔲 [LiveView] Entering fullscreen mode');
    setState(() {
      _isFullscreen = true;
    });
    // Set landscape orientation
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    // Hide system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  /// 🔲 Exit fullscreen mode
  void _exitFullscreen() {
    debugPrint('🔲 [LiveView] Exiting fullscreen mode');
    setState(() {
      _isFullscreen = false;
    });
    // Restore portrait orientation
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: SystemUiOverlay.values);
  }

  void _handleDateSelection() async {
    if (_isCalendarDialogOpen) return;
    _isCalendarDialogOpen = true;
    // 🔧 FIX: Load available days và ĐỢI cho đến khi load xong trước khi mở calendar
    final calendarBloc = context.read<CalendarBloc>();

    calendarBloc.add(LoadAvailableDaysEvent(devId: _deviceId!, year: _selectedDate.year, month: _selectedDate.month));

    // Đợi cho đến khi CalendarBloc emit CalendarLoaded hoặc CalendarError (timeout 5s)
    try {
      await calendarBloc.stream.firstWhere((state) => state is CalendarLoaded || state is CalendarError);
    } catch (e) {
      debugPrint('⚠️ [PlaybackScreen] Calendar load timeout or error: $e');
      // Vẫn mở dialog dù timeout, widget sẽ tự load lại trong initState
    }

    if (!mounted) {
      _isCalendarDialogOpen = false;
      return;
    }

    final selectedDate = await _showCalendarDialog();
    if (!mounted) {
      _isCalendarDialogOpen = false;
      return;
    }

    if (selectedDate != null) {
      setState(() {
        _selectedDate = selectedDate;
      });

      // Longer delay to ensure native view is completely disposed and recreated
      await Future.delayed(const Duration(milliseconds: 500));

      // Force widget rebuild by triggering setState again
      if (mounted) {
        setState(() {});
      }

      // 3. Wait for native view to auto-connect (view is recreated with new key)
      await Future.delayed(const Duration(milliseconds: 800));

      // 4. Query segments for new date (native view handles connection internally)
      try {
        await _methodChannel.invokeMethod('queryRecordTimeSliceByDay', {
          'devId': _deviceId,
          'year': selectedDate.year,
          'month': selectedDate.month,
          'day': selectedDate.day,
        });
        debugPrint('✅ [PlaybackScreen] Queried segments for new date');
      } catch (e) {
        debugPrint('❌ queryRecordTimeSliceByDay error: $e');
      }
      // Trigger alert list và các data phụ trợ
      _fetchPlaybackData();
    }
    _isCalendarDialogOpen = false;
  }

  Widget _buildVideoSection(PlaybackState state, bool isFullScreen, S localization) {
    return Stack(
      fit: isFullScreen ? StackFit.expand : StackFit.loose,
      children: [
        PlaybackVideoWidget(
          isError: state is PlaybackError,
          enterFullscreen: _exitFullscreen,
          onFullScreenPressed: _enterFullscreen,

          errorCode: state is PlaybackError ? (state).errorCode : null,
          isFullscreen: _isFullscreen,
          deviceId: _device!.devId,
          selectedDate: _selectedDate,
          channel: _channel,
          segments: _playbackSegments,
          autoStart: true,
          isPlay: !_isPaused,
          animationController: _animationController,
          currentSpeed: _currentSpeedText,
          onToggle: _handleSpeedChange,
          onRetry: _handleRetryConnection,
          timelineKey: _timelineKey,
        ),

        Positioned.fill(
          // bottom: 25.h,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 4.h,
            children: [
              if (isFullScreen)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isShowArrowBottom = !isShowArrowBottom;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
                    child: Icon(
                      !isShowArrowBottom ? Icons.arrow_drop_down : Icons.arrow_drop_up,
                      size: 12.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              // 🔥 FIX: Only render timeline here when FULLSCREEN
              // In normal mode, timeline is rendered in _buildBody to avoid duplicate GlobalKey
              if (isFullScreen && !isShowArrowBottom) _buildTimelineSection(localization),
            ],
          ),
        ),
        // Loading indicator overlay
        if (_isLoadingPlayback)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.getPrimaryColor(context)),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      S.of(context)!.loading,
                      style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
          ),
        // 🔥 Empty recordings overlay - show when not loading and no segments
        if (!_isLoadingPlayback && _playbackSegments.isEmpty)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.7),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.videocam_off_outlined, size: 48.sp, color: Colors.white70),
                    SizedBox(height: 16.h),
                    Text(
                      localization.no_recordings_for_this_date,
                      style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w500),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      DateFormat('dd/MM/yyyy').format(_selectedDate),
                      style: TextStyle(color: Colors.white60, fontSize: 14.sp),
                    ),
                    SizedBox(height: 24.h),
                    ElevatedButton.icon(
                      onPressed: _handleDateSelection,
                      icon: const Icon(Icons.calendar_today, size: 18),
                      label: Text(localization.select_other_day),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.getPrimaryColor(context),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("_device!.isSdCard: ${_device!.isSdCard}");
    if (_device == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final localization = S.of(context)!;
    return MultiBlocProvider(
      providers: [
        BlocProvider<VideoControlsBloc>.value(value: _unifiedVideoControlsBloc),
        BlocProvider<CalendarBloc>(create: (context) => sl<CalendarBloc>()),
      ],
      child: BlocListener<TuyaCameraBloc, TuyaCameraState>(
        listener: (context, state) {
          if (state is CurrentHomeIdLoaded) {
            homeId = state.homeId;
            debugPrint('🏠 [Playback] HomeId updated from Bloc: $homeId');
          }
        },
        child: Scaffold(
          appBar:
              !_isFullscreen
                  ? appBar(_device!.name, context, _device!.devId, _device!, () => Navigator.pop(context))
                  : null,
          body: SafeArea(
            child: Column(
              children: [
                if (!_isFullscreen)
                  TabBar(
                    controller: _tabController,
            
                    dividerColor: Colors.transparent,
                    labelColor: AppTheme.getPrimaryColor(context),
                    indicatorColor: AppTheme.getPrimaryColor(context),
                    labelStyle: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w700),
                    unselectedLabelStyle: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w400),
                    tabs: [Tab(child: Text(localization.local)), Tab(child: Text(localization.cloud))],
                  ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    physics:
                        const NeverScrollableScrollPhysics(), // 🔒 Disable swipe to prevent conflict with timeline gesture
                    children: [_device!.isSdCard == true ? _buildBody(localization) : _localVideo(), _cloudVideo()],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: _isDownloadSelectionMode ? _buildConfirmDownloadButton(localization) : null,
        ),
      ),
    );
  }

  Widget _buildConfirmDownloadButton(S localization) {
    return FloatingActionButton.extended(
      onPressed: _handleConfirmDownload,
      backgroundColor: AppTheme.getPrimaryColor(context),
      icon: const Icon(Icons.check, color: Colors.white),
      label: Text(
        localization.video_download ?? "",
        style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildBody(S localization) {
    return BlocListener<PlaybackBloc, PlaybackState>(
      listener: _handlePlaybackStateChanges,
      child: SingleChildScrollView(
        child: BlocBuilder<PlaybackBloc, PlaybackState>(
          builder: (context, state) {
            return SizedBox(
              height: _isFullscreen ? MediaQuery.of(context).size.height : null,
              child: Column(
                crossAxisAlignment: _isFullscreen ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
                mainAxisAlignment: _isFullscreen ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _isFullscreen ? MediaQuery.of(context).size.height : null,
                    child: _buildVideoSection(state, _isFullscreen, localization),
                  ),
                  if (!_isFullscreen) ...[
                    Padding(
                      padding: EdgeInsets.only(top: 8.h, bottom: 12.h, left: 12.w, right: 12.w),
                      child: ControlGridWidget(
                        selectedFeature: _selectedFeature,
                        currentSpeedText: _currentSpeedText,
                        onToggleFeature: toggleFeature,
                        childDate: _buildDateSelector(),
                        onCloudStorageTap: () {}, // Removed: handled by CloudPlaybackTab
                      ),
                    ),
                    _buildUnitModeSelector(localization),
                    SizedBox(height: 8.h),
                    _buildTimelineSection(localization),
                    BlocBuilder<AlertBloc, AlertState>(
                      builder: (context, state) {
                        if (state is AlertLoading) {
                          return const Center(child: CircularProgressIndicator());
                        } else if (state is AlertTypesLoaded) {
                          return AlertListWidget(alerts: state.alertTypes);
                        } else {
                          return const SizedBox.shrink(); // hoặc placeholder nếu cần
                        }
                      },
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _localVideo() {
    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 30.w),
      margin: EdgeInsets.symmetric(horizontal: 25.w, vertical: 30.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        image: DecorationImage(
          image: AssetImage(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/images/background_local_video_dark.png'
                : 'assets/images/background_local_video.png',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: CustomBottom(onPressed: () {}, title: S.of(context)!.add_button, vertical: 90.h, horizontal: 30.w),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset('assets/images/sd_card.svg'),
              SizedBox(height: 21.h),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    S.of(context)!.local_storage_title,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 20.sp),
                  ),
                  SizedBox(height: 21.h),
                  Text(
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                    S.of(context)!.videoStorageOptions,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cloudVideo() {
    return CloudPlaybackTab(
      device: _device!,
      homeId: homeId,
      isFullScreen: _isFullscreen,
      enterFullScreen: _enterFullscreen,
      exitFullScreen: _exitFullscreen,
      selectedDate: _selectedDate, // ✅ Sync date from Local tab
      onPurchasePageOpened: () async {
        // Disable PiP before opening purchase page
        await PipControllerService.instance.disablePiP();
        debugPrint('🚫 [Playback] Disabled PiP before opening purchase page');

        // Re-enable PiP after purchase page closed
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) {
          await PipControllerService.instance.enablePiP();
          debugPrint('✅ [Playback] Re-enabled PiP after purchase page closed');
        }
      },
    );
  }

  void _handlePlaybackStateChanges(BuildContext context, PlaybackState state) {
    switch (state.runtimeType) {
      case PlaybackSnapshotSuccess:
        _handleSnapshotSuccess();
        ToastMessage.showSuccessToast((state as PlaybackSnapshotSuccess).msg);
        break;
      case PlaybackRecordingStarted:
        ToastMessage.showSuccessToast((state as PlaybackRecordingStarted).msg);
        break;
      case ToggleAudioPlayBackSuccess:
        ToastMessage.showSuccessToast((state as ToggleAudioPlayBackSuccess).msg);
      case AlertListLoaded:
        final alerts = (state as AlertListLoaded).alerts;
      case SupportedSpeedsLoaded:
        final s = state as SupportedSpeedsLoaded;
        setState(() {
          _supportedSpeeds = s.speeds;
          _speedsLoaded = true;
          _currentSpeedIndex = 0;
          _currentSpeedText = s.speedText;
        });
      case AlertTypesLoaded:
        final types = (state as AlertTypesLoaded).alertTypes;
        break;
    }
  }

  void _handleSnapshotSuccess() {
    setState(() {
      if (_selectedFeature == FeatureType.capture) {
        _selectedFeature = null;
      }
    });
  }

  Widget _buildTimelineSection(S localization) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // 👇 Native view là CHILD TRỰC TIẾP
        TuyaTimelineWidget(
          key: _timelineKey,
          deviceId: _device!.devId,
          selectedDate: _selectedDate,
          segments: _playbackSegments,
          currentTime: _currentValue,
          unitMode: _timelineUnitMode,
          onTimeChanged: (time) {
            _timelineValueNotifier.value = time;
          },
          onSeekConfirmed: (time) {
            setState(() {
              _currentValue = time;
            });
            _handleSeek(time);
          },
          onUnitModeChanged: (mode) {
            setState(() => _timelineUnitMode = mode);
          },
          height: _isFullscreen ? 80.h : 100.h,
        ),
      ],
    );
  }

  Widget _buildUnitModeSelector(S localization) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(8.r)),
      child:
          Platform.isIOS
              ? Column(
                children: [
                  Text(
                    localization.time_distance ?? "",
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 10.h),
                  // First row: 1 min, 5 min, 10 min
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(child: _buildUnitModeButton('1 ${localization.minute}', 60)),
                      SizedBox(width: 8.w),
                      Expanded(child: _buildUnitModeButton('5 ${localization.minute}', 300)),
                      SizedBox(width: 8.w),
                      Expanded(child: _buildUnitModeButton('10 ${localization.minute}', 600)),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  // Second row: 15 min, 30 min, 1 hour
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(child: _buildUnitModeButton('15 ${localization.minute}', 900)),
                      SizedBox(width: 8.w),
                      Expanded(child: _buildUnitModeButton('30 ${localization.minute}', 1800)),
                      SizedBox(width: 8.w),
                      Expanded(child: _buildUnitModeButton('1 ${localization.hour}', 3600)),
                    ],
                  ),
                ],
              )
              : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(child: _buildUnitModeButton('1 ${localization.minute}', 60)),
                  SizedBox(width: 8.w),
                  Expanded(child: _buildUnitModeButton('10 ${localization.minute}', 600)),
                  SizedBox(width: 8.w),
                  Expanded(child: _buildUnitModeButton('1 ${localization.hour}', 3600)),
                ],
              ),
    );
  }

  Widget _buildUnitModeButton(String label, int mode) {
    final isSelected = _timelineUnitMode == mode;
    return GestureDetector(
      onTap: () {
        setState(() {
          _timelineUnitMode = mode;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange : Colors.grey[800],
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(color: isSelected ? Colors.orange : Colors.grey[700]!, width: isSelected ? 2.0 : 1.0),
        ),
        child: Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[400],
              fontSize: 11.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

// Extension hỗ trợ
extension DateTimeExtension on DateTime {
  double get secondsFromStartOfDay {
    final startOfDay = DateTime(year, month, day);
    return difference(startOfDay).inSeconds.toDouble();
  }
}
