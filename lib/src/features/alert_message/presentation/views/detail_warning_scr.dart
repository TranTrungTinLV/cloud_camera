import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/presentation/bloc/alert_bloc.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/calendar_week_slider.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/widgets_details/index.dart';
import 'package:camera_app/src/widgets/loaddings/index.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CategoryDetailScreen extends StatefulWidget {
  final DateTime day;
  final String title;
  final List<TuyaMessage> items;
  final bool embedded;
  final RefreshCallback onfresh;
  final String? msgSrcId;
  final String? msgCode;

  const CategoryDetailScreen({
    super.key,
    required this.day,
    required this.title,
    required this.items,
    this.embedded = false,
    this.msgSrcId,
    required this.onfresh,
    this.msgCode,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

String? firstPic(dynamic value) {
  if (value is List && value.isNotEmpty) {
    final first = value.first;
    if (first is String) return first.replaceAll('[', '').replaceAll(']', '');
  } else if (value is String) {
    return value.replaceAll('[', '').replaceAll(']', '');
  }
  return null;
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  DateTime _selectedDay = DateTime.now();
  List<TuyaMessage> _messages = [];
  List<String> _alertDays = [];
  bool hasFetchedAlertList = false;
  final Map<String, Uint8List> _decryptedImages = {};
  final Set<String> _decryptingUrls = {};
  final Map<String, ImageProvider> _imageCache = {};
  static const int _maxConcurrentDecrypts = 3;
  final List<String> _decryptQueue = [];
  final ScrollController _scrollController = ScrollController();
  bool initFirst = true;
  bool isChecked = false;
  final Set<String> _selectedIds = {};

  // Simplified loading state - only show for delete operations
  bool _showDeleteLoading = false;
  
  // Track if initial data has been loaded
  bool _initialDataLoaded = false;

  // selection long mode
  bool isLong = false;
  
  // Store IDs being deleted for local removal
  Set<String> _pendingDeleteIds = {};

  static const List<String> _defaultMsgCodes = [
    "ipc_motion",
    "ipc_human",
    "ipc_bang",
    "ipc_dev_link",
    "ipc_passby",
    "ipc_linger",
    "ipc_leave_msg",
    "ipc_connected",
    "ipc_unconnected",
    "ipc_refuse",
    "ipc_cat",
    "ipc_car",
    "ipc_baby_cry",
    "ipc_antibreak",
  ];

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.day;
    
    // Initialize _messages using incoming items (same filter logic)
    _messages = widget.items
        .where((m) =>
            (widget.msgSrcId == null || m.msgSrcId == widget.msgSrcId) &&
            (widget.msgCode == null || m.msgCode == widget.msgCode))
        .toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    
    // Mark as loaded if we have initial data
    _initialDataLoaded = _messages.isNotEmpty;

    if (widget.msgSrcId != null) {
      // Schedule loading after frame to avoid build conflicts
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadDataForDay(_selectedDay, isInitial: true);
      });
    }
  }

  @override
  void dispose() {
    widget.onfresh();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadDataForDay(DateTime date, {bool isInitial = false}) {
    if (widget.msgSrcId == null) return;
    
    final bloc = context.read<AlertBloc>();
    final today = DateTime.now();
    final isToday = date.year == today.year && 
                    date.month == today.month && 
                    date.day == today.day;

    // Load calendar days (silent, no loading indicator)
    bloc.add(LoadAlertDaysEvent(
      year: date.year, 
      month: date.month, 
      devId: widget.msgSrcId!
    ));

    // Load messages for the selected day
    if (!isToday) {
      final start = DateTime(date.year, date.month, date.day);
      final startEpoch = start.millisecondsSinceEpoch ~/ 1000;
      bloc.add(LoadAlertListForDayEvent(
        devId: widget.msgSrcId!,
        startTime: startEpoch,
        msgCodes: _defaultMsgCodes,
      ));
    } else {
      bloc.add(LoadAllMessagesEvent(offset: 0, limit: 100));
    }
  }

  String _getWeekDisplayText(DateTime date) {
    final monday = date.subtract(Duration(days: (date.weekday - 1) % 7));
    final sunday = monday.add(Duration(days: 6));

    final startDay = monday.day.toString().padLeft(2, '0');
    final endDay = sunday.day.toString().padLeft(2, '0');

    if (monday.month == sunday.month) {
      return '$startDay - $endDay';
    } else {
      return '${monday.month.toString().padLeft(2, '0')}-$startDay / ${sunday.month.toString().padLeft(2, '0')}-$endDay';
    }
  }

  void _onPreviousWeek() {
    final previousWeek = _selectedDay.subtract(Duration(days: 7));
    _onDaySelected(previousWeek);
  }

  void _onNextWeek() {
    final nextWeek = _selectedDay.add(Duration(days: 7));
    _onDaySelected(nextWeek);
  }

  void _onDaySelected(DateTime date) {
    if (_selectedDay.year == date.year && 
        _selectedDay.month == date.month && 
        _selectedDay.day == date.day) {
      return; // Same day, no need to reload
    }
    
    setState(() => _selectedDay = date);
    _loadDataForDay(date);
  }

  void _handleDeleteSelected() {
    final localizations = S.of(context)!;
    if (_selectedIds.isEmpty) {
      ToastMessage.showErrorToast(localizations.not_selected_del);
      return;
    }

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (dialogContext) => DeleteConfirmationDialog(
        selectedCount: _selectedIds.length,
        selectedIds: _selectedIds,
        onConfirm: () {
          Navigator.pop(dialogContext);
          
          // Store IDs for local removal after success
          _pendingDeleteIds = Set.from(_selectedIds);
          
          // Show loading only for delete operation
          setState(() => _showDeleteLoading = true);
          context.read<AlertBloc>().add(
            BulkDeleteMessagesEvent(ids: _selectedIds.toList())
          );
        },
      ),
    );
  }

  void _showWeekPicker() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return WeekPickerPopup(
          initialDate: _selectedDay,
          alertDays: _alertDays,
          onWeekSelected: (DateTime selectedDate) {
            _onDaySelected(selectedDate);
          },
        );
      },
    );
  }

  // Local refresh that keeps the selected day
  Future<void> _onRefresh() async {
    _loadDataForDay(_selectedDay);
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Widget _buildMessageItem(BuildContext context, int i) {
    final m = _messages[i];

    return MessageItemWidget(
      message: m,
      selectedDay: _selectedDay,
      isLongMode: isLong,
      selectedIds: _selectedIds,
      imageCache: _imageCache,
      allMessages: _messages,
      embedded: widget.embedded,
      onLongPress: () {
        setState(() => isLong = true);
      },
      onSelectedChanged: (value) {
        setState(() {
          isChecked = value;
          if (value) {
            _selectedIds.add(m.id);
          } else {
            _selectedIds.remove(m.id);
          }
        });
      },
      onDelete: () {
        setState(() => _selectedIds.add(m.id));
        _handleDeleteSelected();
      },
    );
  }

  void _maybeStartNextDecrypt() {
    if (!mounted) return;
    if (_decryptingUrls.length >= _maxConcurrentDecrypts) return;
    if (_decryptQueue.isEmpty) return;

    final next = _decryptQueue.removeAt(0);
    _decryptingUrls.add(next);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AlertBloc>().add(DecryptImageEvent(next));
    });
  }

  // Check if two message lists are the same (by IDs)
  bool _messagesEqual(List<TuyaMessage> a, List<TuyaMessage> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }

  void _handleBlocState(BuildContext context, AlertState state) {
    // Handle calendar days
    if (state is AlertDaysLoaded) {
      if (mounted && _alertDays != state.days) {
        setState(() {
          _alertDays = state.days;
          initFirst = false;
        });
      }
      return;
    }

    // Handle messages loaded (from AlertListLoaded or MessagesLoaded)
    if (state is AlertListLoaded) {
      hasFetchedAlertList = true;
      final filtered = state.alerts
          .where((a) => widget.msgSrcId == null || a.msgSrcId == widget.msgSrcId)
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
      
      if (mounted) {
        // Only update if messages actually changed
        final hasChanges = !_messagesEqual(_messages, filtered);
        if (hasChanges || !_initialDataLoaded || _showDeleteLoading) {
          setState(() {
            _messages = filtered;
            _initialDataLoaded = true;
            _showDeleteLoading = false;
          });
        }
      }
      return;
    }

    if (state is MessagesLoaded) {
      final filtered = state.messages
          .where((m) {
            final matchDevice = widget.msgSrcId == null || m.msgSrcId == widget.msgSrcId;
            final matchCode = widget.msgCode == null || m.msgCode == widget.msgCode;
            return matchDevice && matchCode;
          })
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
      
      if (mounted) {
        // Only update if messages actually changed
        final hasChanges = !_messagesEqual(_messages, filtered);
        if (hasChanges || !_initialDataLoaded || _showDeleteLoading) {
          setState(() {
            _messages = filtered;
            _initialDataLoaded = true;
            _showDeleteLoading = false;
          });
        }
      }
      return;
    }

    // Handle filtered messages (from filter by type)
    if (state is Filtered) {
      // If "all" is selected, reload full data instead of using filtered result
      // because bloc's filter only loads 3 types for "all"
      if (state.selectedCode == 'all' || state.selectedCode == null) {
        _loadDataForDay(_selectedDay);
        return;
      }
      
      final filtered = state.messages
          .where((m) => widget.msgSrcId == null || m.msgSrcId == widget.msgSrcId)
          .toList()
        ..sort((a, b) => b.time.compareTo(a.time));
      
      if (mounted) {
        setState(() {
          _messages = filtered;
          _initialDataLoaded = true;
          _showDeleteLoading = false;
        });
      }
      return;
    }

    // Handle delete success
    if (state is MessageActionSuccess) {
      if (mounted && _pendingDeleteIds.isNotEmpty) {
        final deleteCount = _pendingDeleteIds.length;
        // Remove deleted items locally instead of reloading
        // This prevents image flickering
        setState(() {
          _messages = _messages
              .where((m) => !_pendingDeleteIds.contains(m.id))
              .toList();
          _showDeleteLoading = false;
          _selectedIds.clear();
          _pendingDeleteIds.clear();
        });
        debugPrint("MessageActionSuccess - removed $deleteCount items locally");
      }
      return;
    }

    // Handle errors
    if (state is AlertError || state is MessageActionError) {
      if (mounted) {
        setState(() {
          _showDeleteLoading = false;
          // Clear pending delete IDs on error - keep items in list
          _pendingDeleteIds.clear();
          // Keep selection so user can retry
        });
      }
      return;
    }

    // Handle image decryption
    if (state is ImageDecrypted) {
      final provider = MemoryImage(state.imageBytes);
      precacheImage(provider, context).whenComplete(() {
        if (!mounted) return;
        setState(() {
          _decryptedImages[state.url] = state.imageBytes;
          _imageCache[state.url] = provider;
          _decryptingUrls.remove(state.url);
        });
        _maybeStartNextDecrypt();
      });
      return;
    }
  }

  // Filter which states should trigger listener
  bool _shouldListenToState(AlertState prev, AlertState curr) {
    // Always listen to data loaded states
    if (curr is AlertDaysLoaded ||
        curr is AlertListLoaded ||
        curr is MessagesLoaded ||
        curr is Filtered ||
        curr is MessageActionSuccess ||
        curr is AlertError ||
        curr is MessageActionError ||
        curr is ImageDecrypted) {
      return true;
    }
    // Ignore AlertLoading to prevent flickering
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Show loading only when:
    // 1. Delete operation is in progress, OR
    // 2. Initial load with no data
    final showLoading = _showDeleteLoading || 
                        (!_initialDataLoaded && _messages.isEmpty);

    return Scaffold(
      bottomNavigationBar: isLong 
          ? DeleteBottomBar(onDeleteSelected: _handleDeleteSelected) 
          : null,
      appBar: DetailAppBar(
        weekDisplayText: _getWeekDisplayText(_selectedDay),
        onPreviousWeek: _onPreviousWeek,
        onNextWeek: _onNextWeek,
        onWeekPickerTap: _showWeekPicker,
        embedded: widget.embedded,
      ),
      body: BlocListener<AlertBloc, AlertState>(
        listenWhen: _shouldListenToState,
        listener: _handleBlocState,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                // Calendar widget - separate builder that only rebuilds on days loaded
                BlocBuilder<AlertBloc, AlertState>(
                  buildWhen: (prev, curr) => curr is AlertDaysLoaded,
                  builder: (context, state) {
                    return CalendarWeekSlider(
                      key: ValueKey('calendar_${_alertDays.length}'),
                      unselectedColor: AppTheme.getCard2Color(context),
                      alertDays: _alertDays,
                      initialDate: _selectedDay,
                      msgSrcId: widget.msgSrcId ?? '',
                      selected: _selectedDay,
                      onSelected: _onDaySelected,
                    );
                  },
                ),

                // Header row
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        S.of(context)!.tab_home,
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: AppTheme.getTextColor(context), 
                          fontSize: 20.sp
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => isLong = !isLong),
                        child: Icon(Icons.delete_forever),
                      ),
                    ],
                  ),
                ),

                // Message list
                Expanded(
                  child: _messages.isNotEmpty
                      ? SafeArea(
                        child: RefreshIndicator(
                            onRefresh: _onRefresh,
                            child: ListView.separated(
                              padding: EdgeInsets.all(20.sp),
                              controller: _scrollController,
                              cacheExtent: 1000,
                              addAutomaticKeepAlives: true,
                              addRepaintBoundaries: true,
                              itemCount: _messages.length,
                              separatorBuilder: (_, __) => SizedBox(height: 10.sp),
                              itemBuilder: (context, i) {
                                final m = _messages[i];
                                return RepaintBoundary(
                                  key: ValueKey('msg_${m.id}'),
                                  child: _buildMessageItem(context, i),
                                );
                              },
                            ),
                          ),
                      )
                      : _initialDataLoaded 
                          ? Center(
                              child: Text(
                                S.of(context)!.no_data,
                                style: TextStyle(
                                  color: AppTheme.getTextColor(context).withOpacity(0.6),
                                ),
                              ),
                            )
                          : SizedBox.shrink(),
                ),
              ],
            ),

            // Loading overlay - only shows for delete or initial load
            if (showLoading) 
              Positioned.fill(child: LoadingOverlayMessageWidget()),
          ],
        ),
      ),
    );
  }
}
