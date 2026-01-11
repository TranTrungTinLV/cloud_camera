/// -------------------------------------------------------------------------
/// 📁 File: cloud_playback_tab.dart
/// ✅ Purpose: Cloud playback tab widget for embedding in playback screen
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/cloud_calendar_widget.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/cloud_common_widgets.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/cloud_playback_controls.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/cloud_playback_video_widget.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/cloud_purchase_prompt.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/cloud_timeline_widget.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/snapshot_preview_overlay.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/time_event_item.dart';
import 'package:camera_app/src/features/cloud_playback/presentation/widgets/time_piece_item.dart';
import 'package:camera_app/src/features/cloud_storage/di/cloud_storage_injection.dart';
import 'package:camera_app/src/features/cloud_storage/presentation/bloc/cloud_storage_event.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/download_progress_dialog.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/recording_bottom_overlay_widget.dart';
import 'package:camera_app/src/widgets/loaddings/loading_overlay_message.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/cloud_playback_entity.dart';
import '../bloc/cloud_playback_bloc.dart';

class CloudPlaybackTab extends StatefulWidget {
  final TuyaCameraEntity device;
  final int? homeId;
  final VoidCallback? onPurchasePageOpened;
  final bool isFullScreen;
  final Function() enterFullScreen;
  final Function() exitFullScreen;
  final DateTime? selectedDate; // ✅ Sync date from Local playback

  const CloudPlaybackTab({
    super.key,
    required this.device,
    this.homeId,
    this.onPurchasePageOpened,
    required this.exitFullScreen,
    required this.isFullScreen,
    required this.enterFullScreen,
    this.selectedDate,
  });

  @override
  State<CloudPlaybackTab> createState() => _CloudPlaybackTabState();
}

class _CloudPlaybackTabState extends State<CloudPlaybackTab>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  late CloudPlaybackBloc _bloc;
  late TabController _tabController;
  CloudDayEntity? _selectedDay;
  bool _hasAutoPlayed = false; // Track if we've auto-played
  final DateTime _focusedDay = DateTime.now();
  final List<CloudTimeEventEntity> _timeEvents = [];
  final bool _showCalendar = false;

  int? _selectedPieceIndex; // Track selected time piece index
  int _currentSegmentIndex = -1; // ✅ Track current segment for auto-scroll
  double _currentTimelinePosition = 0; // Timeline position in seconds from start of day
  final int _timelineUnitMode = 60; // Timeline unit mode (60, 600, 3600)

  // 🔥 Smooth playback state variables (like local playback)
  int _ignoreTicks = 0; // Prevent tick interference during seek
  bool _isUserSeeking = false; // Track when user is manually seeking
  DateTime? _lastAutoJumpTime; // Prevent too frequent auto-jumps
  bool _isLoadingSeek = false; // Loading state during seek

  // 🔥 Download progress state (like local playback)
  bool _isDownloading = false;
  final ValueNotifier<int> _downloadProgressNotifier = ValueNotifier<int>(0);

  // 🔥 Track shown snapshot to prevent duplicate overlays
  String? _lastShownSnapshotPath;

  // 🔥 Speed control variables (like local playback)
  final List<int> _supportedSpeeds = [1, 2, 4, 8]; // Cloud playback speeds
  int _currentSpeedIndex = 0;

  // ✅ ScrollController for Video list auto-scroll
  final ScrollController _videoListScrollController = ScrollController();
  static const double _itemHeight = 80.0; // Approximate height of each TimePieceItem

  // 🔥 Fullscreen mode

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I<CloudPlaybackBloc>();
    _tabController = TabController(length: 1, vsync: this); // ✅ Temporary: Only Video tab
    _tabController.addListener(_onTabChanged);

    // ✅ Flow theo iOS documentation:
    // 1. Check cloud support (optional nhưng recommended)
    // 2. Load cloud data (loadCloudData) - trả về state + cloudDays
    _initializeCloudPlayback();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;

    if (_tabController.index == 1 && _selectedDay != null) {
      // Tab Event được chọn -> Load Events
      debugPrint('📅 [CloudPlaybackTab] Switched to Event tab, loading events...');
      _bloc.add(LoadCloudTimeEventsEvent(widget.device.devId, _selectedDay!.timestamp));
    }
  }

  /// Initialize cloud playback theo flow của Tuya iOS SDK
  /// Reference: ThingSmartCloudManager documentation
  Future<void> _initializeCloudPlayback() async {
    // Step 1: Check if device supports cloud storage (optional)
    // _bloc.add(CheckCloudSupportEvent(widget.device.devId));
    // Step 2: Load cloud data - iOS: manager.loadCloudData()
    // Trả về ThingSmartCloudState và cloudDays array
    _bloc.add(LoadCloudDataEvent(widget.device.devId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _videoListScrollController.dispose(); // ✅ Dispose ScrollController
    // ⚠️ KHÔNG destroy ở đây vì BLoC là singleton và có thể được dùng ở nhiều nơi
    // Chỉ destroy khi thực sự cần (ví dụ: thoát app hoặc logout)
    // _bloc.add(DestroyCloudPlaybackEvent(widget.device.devId));
    super.dispose();
  }

  /// Auto-play cloud video for selected date (like Local playback)
  ///
  /// Logic giống Local playback:
  /// 1. Sử dụng selectedDate từ Local tab hoặc DateTime.now()
  /// 2. Tìm cloud day matching với ngày đã chọn
  /// 3. Nếu tìm thấy → load và play
  /// 4. Nếu không tìm thấy → hiển thị "no data" và KHÔNG auto-play
  void _autoPlayFirstDayIfNeeded(CloudPlaybackState state) {
    // Only auto-play once and if we have valid cloud data
    if (_hasAutoPlayed) return;

    // ✅ CHECK: Camera phải có đăng ký cloud
    if (state.cloudStatus != CloudServiceStatus.active) return;

    // ✅ CHECK: Phải có ít nhất 1 ngày có video
    if (state.cloudDays.isEmpty) return;

    _hasAutoPlayed = true;

    // ✅ FIX: Use selectedDate from Local tab or DateTime.now() (like Local playback)
    final targetDate = widget.selectedDate ?? DateTime.now();

    // Try to find cloud day matching the target date
    CloudDayEntity? matchingDay;
    try {
      matchingDay = state.cloudDays.firstWhere((day) {
        final dayDate = DateTime.fromMillisecondsSinceEpoch(day.timestamp * 1000);
        return dayDate.year == targetDate.year && dayDate.month == targetDate.month && dayDate.day == targetDate.day;
      });
    } catch (_) {
      matchingDay = null;
    }

    if (matchingDay != null) {
      // ✅ Found matching cloud day for selected date
      debugPrint('📅 [CloudPlayback] Found cloud data for ${targetDate.day}-${targetDate.month}-${targetDate.year}');
      setState(() {
        _selectedDay = matchingDay;
      });
      _loadDataForDay(matchingDay);
    } else {
      // ❌ No cloud data for selected date - show most recent day in UI but don't auto-play
      debugPrint(
        '📅 [CloudPlayback] No cloud data for ${targetDate.day}-${targetDate.month}-${targetDate.year}, showing most recent',
      );
      final mostRecentDay = state.cloudDays.first;
      setState(() {
        _selectedDay = mostRecentDay;
      });
      // 🔥 Don't auto-play, just load timeline to show available data
      _bloc.add(LoadCloudTimelineEvent(widget.device.devId, mostRecentDay.timestamp));
    }
  }

  // Track auto-play video state
  bool _hasAutoPlayedVideo = false;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<CloudPlaybackBloc, CloudPlaybackState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ToastMessage.showErrorToast(state.errorMessage!);
          }

          // 🔥 Download progress listener (like local playback)
          if (state.isDownloading && !_isDownloading) {
            // Download just started - show dialog with cancel button
            _isDownloading = true;
            _downloadProgressNotifier.value = 0;
            DownloadProgressDialog.show(
              context,
              _downloadProgressNotifier,
              onCancel: () {
                // User clicked cancel - trigger cancel event
                _bloc.add(CancelCloudDownloadEvent(widget.device.devId));
                DownloadProgressDialog.close(context);
                _isDownloading = false;
                _downloadProgressNotifier.value = 0;
              },
            );
          } else if (state.isDownloading && _isDownloading) {
            // Download in progress - update progress (only if not 100%)
            if (state.downloadProgress < 100) {
              _downloadProgressNotifier.value = state.downloadProgress;
            }
          } else if (!state.isDownloading && _isDownloading) {
            // 🔥 FIX: Download finished - close dialog immediately and reset state
            // Set flag BEFORE closing dialog to prevent duplicate close attempts
            _isDownloading = false;
            final wasSuccess = state.downloadProgress == 100;
            _downloadProgressNotifier.value = 0; // Reset progress first

            // Close dialog safely
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && Navigator.of(context).canPop()) {
                DownloadProgressDialog.close(context);
              }
            });

            // Show success toast
            if (wasSuccess) {
              ToastMessage.showSuccessToast(S.of(context)!.video_save_library);
            }
          }

          // 🔥 Snapshot success listener - show preview overlay (only once per snapshot)
          if (state.lastSnapshotPath != null &&
              state.lastSnapshotPath!.isNotEmpty &&
              state.lastSnapshotPath != _lastShownSnapshotPath) {
            _lastShownSnapshotPath = state.lastSnapshotPath;
            SnapshotPreviewOverlay.show(context, state.lastSnapshotPath!);
          }

          // ✅ AUTO-PLAY LOGIC: Khi list video (timePieces hoặc timeEvents) được load
          // 🔥 FIX: Add validation to ensure timePieces belong to selected day
          if (!_hasAutoPlayedVideo &&
              !state.isTimelineLoading && // Wait for timeline to finish loading
              state.timePieces.isNotEmpty &&
              state.cloudStatus == CloudServiceStatus.active &&
              _selectedDay != null) {
            // Verify timePieces belong to selected day (prevent playing wrong day)
            final firstPiece = state.timePieces.first;
            final startOfDay = _selectedDay!.timestamp;
            final endOfDay = startOfDay + 86400;

            // Check if first piece is within selected day bounds
            if (firstPiece.startTime >= startOfDay && firstPiece.startTime < endOfDay) {
              _hasAutoPlayedVideo = true;

              // Calculate timeline position (seconds from start of day)
              final firstStartSeconds = (firstPiece.startTime - startOfDay).toDouble();

              // Trigger play sau 1 delay nhỏ để UI render xong
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                debugPrint('🎬 [CloudPlaybackTab] Auto-playing first time piece: ${firstPiece.startTime}');

                // Set timeline position to first segment (like local playback)
                setState(() {
                  _currentTimelinePosition = firstStartSeconds;
                  _selectedPieceIndex = 0;
                });

                _bloc.add(
                  PlayCloudVideoEvent(
                    deviceId: widget.device.devId,
                    startTime: firstPiece.startTime,
                    endTime: firstPiece.endTime,
                    isEvent: false,
                  ),
                );
              });
            } else {
              debugPrint('⚠️ [CloudPlaybackTab] TimePieces belong to different day, skipping auto-play');
            }
          }

          // 🔥 UPDATE TIMELINE POSITION: Listen for tick events from native
          // currentTimestamp and zeroClock are updated by cloud_playback_tick events
          if (state.currentTimestamp > 0 && state.zeroClock > 0) {
            // Skip ticks if user is seeking or we need to ignore
            if (_isUserSeeking) return;
            if (_ignoreTicks > 0) {
              _ignoreTicks--;
              return;
            }

            final newPosition = (state.currentTimestamp - state.zeroClock).toDouble();
            if ((newPosition - _currentTimelinePosition).abs() > 0.5) {
              // ✅ Find current segment and check if changed
              final currentSegment = _findSegmentForTime(newPosition, state);
              final newSegmentIndex = currentSegment != null ? state.timePieces.indexOf(currentSegment) : -1;

              // Update timeline position
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _currentTimelinePosition = newPosition;
                    _isLoadingSeek = false; // Clear loading when tick arrives
                  });

                  // ✅ Auto-scroll if segment changed during playback
                  if (newSegmentIndex >= 0 && newSegmentIndex != _currentSegmentIndex) {
                    _currentSegmentIndex = newSegmentIndex;
                    _selectedPieceIndex = newSegmentIndex;
                    _scrollToSegment(newSegmentIndex);
                    debugPrint('📜 [CloudPlayback] Auto-scroll: segment changed to $newSegmentIndex');
                  }

                  // Check for auto-jump to next segment
                  _checkAutoJumpToNextSegment(newPosition, state);
                }
              });
            }
          }
        },
        builder: (context, state) {
          // Show loading state when initially loading cloud data
          if (state.status == CloudPlaybackStatus.loading && state.cloudDays.isEmpty) {
            return _buildLoadingState();
          }

          if (state.cloudStatus == CloudServiceStatus.active) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _autoPlayFirstDayIfNeeded(state);
            });
            return _buildCloudPlaybackUI(state);
          }

          return _buildCloudPurchasePrompt();
        },
      ),
    );
  }

  // ... (giữ nguyên các methods khác)

  /// Build item cho mỗi time event (có thumbnail)
  Widget _buildTimeEventItem(CloudTimeEventEntity event) {
    final duration = event.endTime - event.startTime;
    return TimeEventItem(
      event: event,
      onTap: () {
        _bloc.add(LoadCloudTimelineEvent(widget.device.devId, _selectedDay!.timestamp));
        var endTime = event.endTime;
        var isEventPlay = true;
        if (endTime <= event.startTime) {
          endTime = event.startTime + 10;
          isEventPlay = false;
        }

        Future.delayed(const Duration(milliseconds: 300), () {
          _bloc.add(
            PlayCloudVideoEvent(
              deviceId: widget.device.devId,
              startTime: event.startTime,
              endTime: endTime,
              isEvent: isEventPlay,
            ),
          );
        });
      },
      onDownload: () {
        var eventDuration = duration;
        if (eventDuration <= 0) {
          eventDuration = 10; // Default 10s if invalid
        }
        _bloc.add(
          DownloadCloudVideoEvent(deviceId: widget.device.devId, startTime: event.startTime, duration: eventDuration),
        );
        ToastMessage.showSuccessToast('${S.of(context)!.video_download}...');
      },
      onDelete: () {
        var eventDuration = duration;
        if (eventDuration <= 0) {
          eventDuration = 10;
        }
        _deleteVideo(
          CloudTimePieceEntity(startTime: event.startTime, endTime: event.startTime + eventDuration, playTime: 0),
        );
      },
    );
  }

  /// Build item cho mỗi time piece (video segment)
  Widget _buildTimePieceItem(CloudTimePieceEntity piece, int index, bool isSelected) {
    return TimePieceItem(
      piece: piece,
      index: index,
      isSelected: isSelected,
      onTap: () {
        setState(() => _selectedPieceIndex = index);

        // Show loading feedback
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 16.w,
                  height: 16.h,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                ),
                SizedBox(width: 12.w),
                Text(S.of(context)!.video_playing),
              ],
            ),
            duration: Duration(seconds: 2),
            backgroundColor: AppTheme.getPrimaryColor(context),
          ),
        );

        _bloc.add(
          PlayCloudVideoEvent(
            deviceId: widget.device.devId,
            startTime: piece.startTime,
            endTime: piece.endTime,
            isEvent: false,
          ),
        );
      },
      onDownload: () => _downloadVideo(piece),
      onDelete: () => _deleteVideo(piece),
    );
  }

  /// Download video segment
  void _downloadVideo(CloudTimePieceEntity piece) {
    final duration = piece.endTime - piece.startTime;
    _bloc.add(DownloadCloudVideoEvent(deviceId: widget.device.devId, startTime: piece.startTime, duration: duration));
    ToastMessage.showSuccessToast('Đang tải video...');
  }

  /// Delete video segment
  void _deleteVideo(CloudTimePieceEntity piece) async {
    final duration = piece.endTime - piece.startTime;

    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(S.of(context)!.del_video),
            content: Text(S.of(context)!.confirm_delete_video),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(S.of(context)!.cancel)),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: Text(S.of(context)!.delete),
              ),
            ],
          ),
    );

    if (confirm == true) {
      debugPrint('🗑️ [CloudPlaybackTab] Deleting video: ${piece.startTime} - ${piece.endTime}');

      _bloc.add(DeleteCloudVideoEvent(deviceId: widget.device.devId, startTime: piece.startTime, duration: duration));

      ToastMessage.showSuccessToast('${S.of(context)!.deleting_video}...');

      // Reload timeline after delete
      Future.delayed(const Duration(seconds: 2), () {
        if (_selectedDay != null) {
          _loadDataForDay(_selectedDay!);
        }
      });
    }
  }

  /// Load data for specific day (Timeline + Events if on Event tab)
  void _loadDataForDay(CloudDayEntity day) {
    // 🔥 FIX: Stop current playback before loading new day (like local playback)
    _bloc.add(StopCloudVideoEvent(widget.device.devId));

    // Reset timeline state for new day
    setState(() {
      _currentTimelinePosition = 0;
      _ignoreTicks = 0;
      _isUserSeeking = false;
      _isLoadingSeek = false;
    });
    // Load timeline for new day
    _bloc.add(LoadCloudTimelineEvent(widget.device.devId, day.timestamp));

    // Only load events if we are on the Events tab
    if (_tabController.index == 1) {
      _bloc.add(LoadCloudTimeEventsEvent(widget.device.devId, day.timestamp));
    }
  }

  /// Show speed selector dialog
  /// Handle speed change - cycle through supported speeds (like local playback)
  void _showSpeedSelector(int currentSpeed) {
    // Cycle to next supported speed
    _currentSpeedIndex = (_currentSpeedIndex + 1) % _supportedSpeeds.length;
    final nextSpeed = _supportedSpeeds[_currentSpeedIndex];

    // Set the new speed
    _bloc.add(SetCloudPlaybackSpeedEvent(widget.device.devId, nextSpeed));
  }

  /// ✅ Scroll Video list to the selected segment with animation
  /// Centers the selected item in the visible viewport
  void _scrollToSegment(int segmentIndex) {
    if (!_videoListScrollController.hasClients) return;
    if (segmentIndex < 0) return;

    // Use post-frame callback to ensure layout is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_videoListScrollController.hasClients) return;

      // Get viewport height (visible area of ListView)
      final viewportHeight = _videoListScrollController.position.viewportDimension;

      // Calculate target offset to CENTER the item in viewport
      // Item position - half viewport + half item height = centered position
      final itemPosition = segmentIndex * _itemHeight;
      final centeredOffset = itemPosition - (viewportHeight / 2) + (_itemHeight / 2);

      // Get max scroll extent
      final maxScrollExtent = _videoListScrollController.position.maxScrollExtent;
      final clampedOffset = centeredOffset.clamp(0.0, maxScrollExtent);

      // Animate scroll to centered position
      _videoListScrollController.animateTo(
        clampedOffset,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );

      debugPrint('📜 [CloudPlayback] Scrolling to segment $segmentIndex (centered offset: $clampedOffset)');
    });
  }

  Widget _buildLoadingState() {
    return const LoadingOverlayMessageWidget();
  }

  void _openCloudStoragePurchaseFlow(String type, S localizations) async {
    if (widget.homeId == null) {
      ToastMessage.showErrorToast(localizations.service_not_available);
      return;
    }

    widget.onPurchasePageOpened?.call();

    final cloudStorageBloc = CloudStorageInjection.createBloc();

    cloudStorageBloc.add(
      OpenPurchasePageEvent(deviceId: widget.device.devId, homeId: widget.homeId!, language: 'vi', categoryCode: type),
    );

    await Future.delayed(const Duration(seconds: 3));
    await cloudStorageBloc.close();
  }

  Widget _buildCloudPurchasePrompt() {
    final localization = S.of(context)!;
    return CloudPurchasePrompt(onPurchasePressed: () => _openCloudStoragePurchaseFlow('cloud_storage', localization));
  }

  /// Navigate to previous cloud day
  void _goToPreviousDay(List<CloudDayEntity> cloudDays) {
    if (_selectedDay == null || cloudDays.isEmpty) return;

    final currentIndex = cloudDays.indexWhere((d) => d.timestamp == _selectedDay!.timestamp);
    if (currentIndex < cloudDays.length - 1) {
      final prevDay = cloudDays[currentIndex + 1]; // Older day (higher index)
      setState(() {
        _selectedDay = prevDay;
        _selectedPieceIndex = null;
        _hasAutoPlayedVideo = false;
      });
      _loadDataForDay(prevDay);
    }
  }

  /// Navigate to next cloud day
  void _goToNextDay(List<CloudDayEntity> cloudDays) {
    if (_selectedDay == null || cloudDays.isEmpty) return;

    final currentIndex = cloudDays.indexWhere((d) => d.timestamp == _selectedDay!.timestamp);
    if (currentIndex > 0) {
      final nextDay = cloudDays[currentIndex - 1]; // Newer day (lower index)
      setState(() {
        _selectedDay = nextDay;
        _selectedPieceIndex = null;
        _hasAutoPlayedVideo = false;
      });
      _loadDataForDay(nextDay);
    }
  }

  /// Show calendar dialog (similar to local playback)
  Future<DateTime?> _showCalendarDialog(CloudPlaybackState state) async {
    if (state.cloudDays.isEmpty) return null;

    final selectedDate =
        _selectedDay != null ? DateTime.fromMillisecondsSinceEpoch(_selectedDay!.timestamp * 1000) : DateTime.now();
    DateTime tempSelected = selectedDate;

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
                  width: 320.w,
                  height: MediaQuery.of(context).size.height * 0.45,
                  child: Center(
                    child: CloudCalendarWidget(
                      cloudDays: state.cloudDays,
                      selectedDate: tempSelected,
                      onDateSelected: (date) {
                        setStateDialog(() {
                          tempSelected = date;
                        });
                      },
                    ),
                  ),
                ),
              );
            },
          ),
    );
  }

  /// Handle date selection (show calendar dialog)
  void _handleDateSelection(CloudPlaybackState state) async {
    final selectedDate = await _showCalendarDialog(state);
    if (selectedDate != null && mounted) {
      // Find matching CloudDayEntity from the selected date
      final matchingDay = state.cloudDays.firstWhere((day) {
        final dayDate = DateTime.fromMillisecondsSinceEpoch(day.timestamp * 1000);
        return dayDate.year == selectedDate.year &&
            dayDate.month == selectedDate.month &&
            dayDate.day == selectedDate.day;
      }, orElse: () => state.cloudDays.first);

      setState(() {
        _selectedDay = matchingDay;
        _selectedPieceIndex = null;
        _hasAutoPlayedVideo = false;
      });
      _loadDataForDay(matchingDay);
    }
  }

  /// Handle record button tap - toggle recording state
  void _handleRecordTap(CloudPlaybackState state) {
    if (state.isRecording) {
      // Stop recording
      _bloc.add(StopCloudRecordEvent(widget.device.devId));
      ToastMessage.showSuccessToast('Recording saved');
    } else {
      // Start recording
      _bloc.add(StartCloudRecordEvent(widget.device.devId));
      ToastMessage.showDevToast(message: 'Recording started...', context: context);
    }
  }

  /// Handle snapshot button tap (Imou style with flash animation)
  void _handleSnapshotTap() {
    // Show flash animation
    _showSnapshotFlash();

    // Trigger snapshot
    _bloc.add(TakeCloudSnapshotEvent(widget.device.devId));
  }

  /// Show white flash animation when taking snapshot
  void _showSnapshotFlash() {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder:
          (context) => TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 0.0),
            duration: const Duration(milliseconds: 200),
            builder: (context, value, child) {
              return Container(color: Colors.white.withOpacity(value));
            },
          ),
    );

    overlay.insert(overlayEntry);

    // Remove overlay after animation
    Future.delayed(const Duration(milliseconds: 250), () {
      overlayEntry.remove();
    });
  }

  /// Toggle fullscreen mode
  void _toggleFullscreen() {
    if (widget.isFullScreen) {
      widget.exitFullScreen();
    } else {
      widget.enterFullScreen();
    }
  }

  /// Date Selector (Compact style like local playback)
  Widget _buildDateSelector(CloudPlaybackState state) {
    if (_selectedDay == null) return const SizedBox.shrink();
    final selectedDate = DateTime.fromMillisecondsSinceEpoch(_selectedDay!.timestamp * 1000);
    final currentIndex = state.cloudDays.indexWhere((d) => d.timestamp == _selectedDay!.timestamp);
    final canGoNext = currentIndex > 0; // Newer day available
    final canGoPrev = currentIndex < state.cloudDays.length - 1; // Older day

    return Container(
      padding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 8.w),
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(6.r)),

      child: Row(
        mainAxisSize: MainAxisSize.min,

        children: [
          GestureDetector(
            onTap: canGoPrev ? () => _goToPreviousDay(state.cloudDays) : null,
            child: Icon(Icons.arrow_left, size: 20.sp, color: canGoPrev ? null : Colors.grey.withOpacity(0.5)),
          ),
          GestureDetector(
            onTap: () => _handleDateSelection(state),
            child: Text(
              DateFormat('dd-MM-yyyy').format(selectedDate),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
            ),
          ),
          GestureDetector(
            onTap: canGoNext ? () => _goToNextDay(state.cloudDays) : null,
            child: Icon(Icons.arrow_right, size: 20.sp, color: canGoNext ? null : Colors.grey.withOpacity(0.5)),
          ),
        ],
      ),
    );
  }

  /// Build cloud timeline widget
  Widget _buildCloudTimeline(CloudPlaybackState state) {
    if (_selectedDay == null) return const SizedBox.shrink();

    final selectedDate = DateTime.fromMillisecondsSinceEpoch(_selectedDay!.timestamp * 1000);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: CloudTimelineWidget(
        deviceId: widget.device.devId,
        selectedDate: selectedDate,
        timePieces: state.timePieces,
        currentTime: _currentTimelinePosition,
        unitMode: _timelineUnitMode,
        onTimeChanged: (timeInterval) {
          // Update timeline position during drag
          setState(() {
            _currentTimelinePosition = timeInterval;
          });
        },
        onSeekConfirmed: (timeInterval) {
          // Convert seconds from start of day to absolute timestamp
          _handleTimelineSeek(timeInterval, state);
        },
        height: 80.h,
      ),
    );
  }

  /// Find segment containing the given timestamp (in seconds from start of day)
  /// Returns null if no segment contains this timestamp
  CloudTimePieceEntity? _findSegmentForTime(double timeInSeconds, CloudPlaybackState state) {
    if (_selectedDay == null) return null;

    final startOfDay = _selectedDay!.timestamp;
    final absoluteTimestamp = startOfDay + timeInSeconds.toInt();

    try {
      return state.timePieces.firstWhere((piece) {
        return absoluteTimestamp >= piece.startTime && absoluteTimestamp <= piece.endTime;
      });
    } catch (_) {
      return null;
    }
  }

  /// Check and auto-jump to next segment when current segment ends (like local playback)
  void _checkAutoJumpToNextSegment(double currentTimeInDay, CloudPlaybackState state) {
    if (_isUserSeeking || state.timePieces.isEmpty || _selectedDay == null) return;

    // Prevent too frequent auto-jumps (wait at least 2 seconds between jumps)
    if (_lastAutoJumpTime != null) {
      final timeSinceLastJump = DateTime.now().difference(_lastAutoJumpTime!);
      if (timeSinceLastJump.inSeconds < 2) return;
    }

    final startOfDay = _selectedDay!.timestamp;
    final currentSegment = _findSegmentForTime(currentTimeInDay, state);
    if (currentSegment == null) return;

    final segmentEndInDay = (currentSegment.endTime - startOfDay).toDouble();
    final timeUntilEnd = segmentEndInDay - currentTimeInDay;

    // Check if reached end of segment (within 2 seconds)
    if (timeUntilEnd <= 2.0 && timeUntilEnd > 0) {
      final currentIndex = state.timePieces.indexOf(currentSegment);
      if (currentIndex < state.timePieces.length - 1) {
        final nextSegment = state.timePieces[currentIndex + 1];
        final nextSegmentStartInDay = (nextSegment.startTime - startOfDay).toDouble();

        _lastAutoJumpTime = DateTime.now();
        debugPrint('🔄 [CloudPlayback] Auto-jumping to next segment: ${nextSegment.startTime}');

        setState(() {
          _currentTimelinePosition = nextSegmentStartInDay;
          _ignoreTicks = 2; // Minimal ignore for smooth auto-jump
        });

        // Play next segment
        _bloc.add(
          SeekCloudVideoEvent(
            deviceId: widget.device.devId,
            timestamp: nextSegment.startTime,
            endTime: nextSegment.endTime,
          ),
        );
      }
    }
  }

  /// Handle timeline seek - convert relative time to absolute timestamp and trigger playback
  void _handleTimelineSeek(double timeInterval, CloudPlaybackState state) {
    if (_selectedDay == null || state.timePieces.isEmpty) return;

    final startOfDay = _selectedDay!.timestamp;

    // 🔥 FIX: Find segment for seek position (like local playback)
    final segment = _findSegmentForTime(timeInterval, state);

    if (segment == null) {
      // No segment at this time - show error toast and don't seek
      ToastMessage.showErrorToast(S.of(context)!.no_video_at_this_time);
      debugPrint('⚠️ [CloudPlayback] No segment at time ${timeInterval.toInt()}s from start of day');
      return;
    }

    // ✅ Find segment index for auto-scroll
    final segmentIndex = state.timePieces.indexOf(segment);

    // 🔥 Set seeking flags (like local playback)
    setState(() {
      _isUserSeeking = true;
      _isLoadingSeek = true;
      _selectedPieceIndex = segmentIndex; // Update selected index
    });

    // Clamp timestamp to segment bounds
    final seekTimestamp = startOfDay + timeInterval.toInt();
    final clampedTimestamp = seekTimestamp.clamp(segment.startTime, segment.endTime);

    debugPrint(
      '⏩ [CloudPlayback] Timeline seek to: $clampedTimestamp (within segment ${segment.startTime}-${segment.endTime})',
    );

    // Find the end of the segment for playback
    final endTime = segment.endTime;

    // Trigger seek via bloc
    _bloc.add(SeekCloudVideoEvent(deviceId: widget.device.devId, timestamp: clampedTimestamp, endTime: endTime));

    // Update local state
    setState(() {
      _currentTimelinePosition = (clampedTimestamp - startOfDay).toDouble();
      _ignoreTicks = 2; // Prevent tick from resetting position during seek
    });

    // ✅ Auto-scroll Video list to the selected segment
    _scrollToSegment(segmentIndex);

    // Clear user seeking flag after a delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isUserSeeking = false;
          _isLoadingSeek = false;
        });
      }
    });
  }

  /// Main UI Builder with Tabs
  Widget _buildCloudPlaybackUI(CloudPlaybackState state) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cloud video player area - fullscreen or normal
          Container(
            height: widget.isFullScreen ? MediaQuery.of(context).size.height : 280.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: widget.isFullScreen ? BorderRadius.zero : BorderRadius.circular(10.r),
            ),
            // Only use AspectRatio in normal mode to maintain 16:9
            // In fullscreen, let video fill entire screen without aspect ratio constraint
            child:
                widget.isFullScreen
                    ? Stack(
                      fit: StackFit.expand,
                      children: [
                        // Native cloud player - fills entire screen in fullscreen
                        Positioned.fill(
                          child: CloudPlaybackVideoWidget(
                            deviceId: widget.device.devId,
                            isFullscreen: true,
                            fit: BoxFit.cover,
                          ),
                        ),

                        // Loading overlay - show until video is ready (like Local playback)
                        if (!state.isVideoReady)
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
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                        // 🔴 RECORDING OVERLAY
                        if (state.isRecording)
                          Positioned(
                            bottom: 60.h,
                            left: 12.w,
                            child: RecordingBottomOverlayWidget(
                              isRecording: state.isRecording,
                              recordingDuration: Duration.zero,
                              deviceId: widget.device.devId,
                            ),
                          ),

                        // Controls
                        CloudPlaybackControls(
                          isPaused: state.isPaused,
                          isFullScreen: widget.isFullScreen,
                          isMuted: state.isMuted,
                          isRecording: state.isRecording,
                          currentSpeed: state.currentSpeed,
                          onPlayPause: () {
                            if (state.isPaused) {
                              _bloc.add(ResumeCloudVideoEvent(widget.device.devId));
                            } else {
                              _bloc.add(PauseCloudVideoEvent(widget.device.devId));
                            }
                          },
                          onMuteToggle: () {
                            _bloc.add(SetCloudMuteEvent(widget.device.devId, !state.isMuted));
                          },
                          onSpeedTap: () => _showSpeedSelector(state.currentSpeed),
                          onRecordTap: () => _handleRecordTap(state),
                          onSnapshotTap: () => _handleSnapshotTap(),
                          onFullscreenTap: _toggleFullscreen,
                        ),
                      ],
                    )
                    : Center(
                      child: AspectRatio(
                        aspectRatio: 16 / 9, // Only use in normal mode
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            // Native cloud player
                            Positioned.fill(
                              child: CloudPlaybackVideoWidget(
                                deviceId: widget.device.devId,
                                isFullscreen: false,
                                fit: BoxFit.cover,
                              ),
                            ),

                            // Loading overlay - show until video is ready (like Local playback)
                            if (!state.isVideoReady)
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
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                            // 🔴 RECORDING OVERLAY
                            if (state.isRecording)
                              Positioned(
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: RecordingBottomOverlayWidget(
                                    isRecording: state.isRecording,
                                    recordingDuration: Duration.zero,
                                    deviceId: widget.device.devId,
                                  ),
                                ),
                              ),

                            // Controls
                            CloudPlaybackControls(
                              isPaused: state.isPaused,
                              isFullScreen: widget.isFullScreen,
                              isMuted: state.isMuted,
                              isRecording: state.isRecording,
                              currentSpeed: state.currentSpeed,
                              onPlayPause: () {
                                if (state.isPaused) {
                                  _bloc.add(ResumeCloudVideoEvent(widget.device.devId));
                                } else {
                                  _bloc.add(PauseCloudVideoEvent(widget.device.devId));
                                }
                              },
                              onMuteToggle: () {
                                _bloc.add(SetCloudMuteEvent(widget.device.devId, !state.isMuted));
                              },
                              onSpeedTap: () => _showSpeedSelector(state.currentSpeed),
                              onRecordTap: () => _handleRecordTap(state),
                              onSnapshotTap: () => _handleSnapshotTap(),
                              onFullscreenTap: _toggleFullscreen,
                            ),
                          ],
                        ),
                      ),
                    ),
          ),

          // Spacing - hide in fullscreen to prevent overflow
          if (!widget.isFullScreen) SizedBox(height: 4.h),

          // Cloud Timeline - hide in fullscreen
          if (_selectedDay != null && state.timePieces.isNotEmpty && !widget.isFullScreen) _buildCloudTimeline(state),

          if (!widget.isFullScreen) SizedBox(height: 8.h),

          // Date selector - hide in fullscreen
          if (_selectedDay != null && !widget.isFullScreen) _buildDateSelector(state),
          if (!widget.isFullScreen) SizedBox(height: 8.h),

          // TabBar - hide in fullscreen
          // ✅ Temporary: Hide tab selector since only 1 tab (Video)
          // TODO: Uncomment when re-enabling Event tab
          /*
          if (!widget.isFullScreen)
            Container(
              margin: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppTheme.getPrimaryColor(context).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppTheme.getPrimaryColor(context)),
                ),
                labelColor: AppTheme.getPrimaryColor(context),
                unselectedLabelColor: Colors.grey,
                dividerColor: Colors.transparent,
                labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp),
                tabs: [Tab(text: "Video"), Tab(text: S.of(context)!.events)],
                padding: EdgeInsets.symmetric(vertical: 8.h),
              ),
            ),
          */
          if (!widget.isFullScreen) SizedBox(height: 8.h),

          // TabBarView content with fixed height - hide in fullscreen
          if (!widget.isFullScreen)
            SizedBox(
              height: 280.h, // Fixed height instead of Expanded
              child: TabBarView(controller: _tabController, children: [_buildVideoList(state)]), // ✅ Only Video tab
            ),
        ],
      ),
    );
  }

  /// Build list Video continuous (TimePieces)
  Widget _buildVideoList(CloudPlaybackState state) {
    // ✅ FIX: No loading in tabs - loading is shown on video widget
    if (state.timePieces.isEmpty) {
      return _buildEmptyState(S.of(context)!.no_video_recording);
    }

    return ListView.builder(
      controller: _videoListScrollController, // ✅ Attach ScrollController for auto-scroll
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      itemCount: state.timePieces.length,
      itemBuilder: (context, index) {
        final piece = state.timePieces[index];
        final isSelected = _selectedPieceIndex == index;
        return _buildTimePieceItem(piece, index, isSelected);
      },
    );
  }

  /// Build list Events (TimeEvents)
  Widget _buildEventList(CloudPlaybackState state) {
    // ✅ FIX: No loading in tabs - loading is shown on video widget
    if (state.timeEvents.isEmpty) {
      return _buildEmptyState("Không có sự kiện nào");
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      itemCount: state.timeEvents.length,
      itemBuilder: (context, index) {
        final event = state.timeEvents[index];
        return _buildTimeEventItem(event);
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return EmptyStateWidget(message: message);
  }
}
