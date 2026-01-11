/// warning_scr.dart (đã FIX)
library;

import 'dart:async';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/warningScreenMode.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/presentation/bloc/alert_bloc.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/detail_warning_scr.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/widgets.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

String formatWhen(TuyaMessage m) {
  DateTime? dt;
  if (m.time != 0) {
    final millis = (m.time < 1000000000000) ? m.time * 1000 : m.time;
    dt = DateTime.fromMillisecondsSinceEpoch(millis);
  }
  if (dt == null || dt.millisecondsSinceEpoch == 0) {
    return m.dateTime.isNotEmpty ? m.dateTime : '';
  }
  return "${_two(dt.hour)}:${_two(dt.minute)}:${_two(dt.second)}";
}

String? firstPic(String? csvOrUrl) {
  final s = (csvOrUrl ?? '').trim();
  if (s.isEmpty) return null;
  final parts = s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  return parts.isEmpty ? null : parts.first;
}

String _two(int n) => n.toString().padLeft(2, '0');

String viLabelFromMsgCode(String? code, String fallback, BuildContext context) {
  final locaizton = S.of(context)!;
  switch ((code ?? '').toLowerCase()) {
    case 'ipc_motion':
      return locaizton.motion_detection;
    case 'ipc_human':
      return locaizton.person_detection;
    case 'ipc_bang':
      return locaizton.sound_detection;
    // case 'ipc_low_battery':
    //   return locaizton.low_battery;
    case 'login_msg_center':
      return locaizton.system_notification;
    case 'accept_device_share_msg_from':
      return locaizton.accept_device_share_msg_from;
    case 'sharer_remove_device_msg_from':
      return locaizton.sharer_remove_device_msg_from;
    default:
      return fallback; // ví dụ: msgTypeContent / msgTitle
  }
}

/// Get icon widget from message code
 Widget getIcon(String code) {
if (code.contains("ipc_motion")) return SvgPicture.asset('assets/images/icons/move.svg');
if (code.contains("ACCEPT_DEVICE_SHARE_MSG_FROM")) return Icon(Icons.share, color: Colors.amber);
if (code.contains("SHARER_REMOVE_DEVICE_SHARE_MSG_FROM")) return Icon(Icons.stop_screen_share, color: Colors.red);
if (code.contains("DEVICE_USER_DELETE_MSG_V2")) return Icon(Icons.close, color: Colors.red);
if (code.contains("ipc_human")) return SvgPicture.asset('assets/images/icons/human_detection.svg');
if (code.contains("ipc_bang")) return SvgPicture.asset('assets/images/icons/sound_detection.svg', width: 45.sp);
if (code.contains("ipc_doorbell")) return Icon(Icons.doorbell, color: Colors.blue);
if (code.contains("ipc_dev_link")) return Icon(Icons.link, color: Colors.green);
if (code.contains("ipc_passby")) return Icon(Icons.directions_walk, color: Colors.orange);
if (code.contains("ipc_linger")) return Icon(Icons.person_pin_circle, color: Colors.red);
if (code.contains("ipc_leave_msg")) return Icon(Icons.voicemail, color: Colors.purple);
if (code.contains("ipc_connected")) return Icon(Icons.call, color: Colors.green);
if (code.contains("ipc_unconnected")) return Icon(Icons.call_missed, color: Colors.red);
if (code.contains("ipc_refuse")) return Icon(Icons.call_end, color: Colors.red);
if (code.contains("ipc_cat")) return Icon(Icons.pets, color: Colors.brown);
if (code.contains("ipc_car")) return Icon(Icons.directions_car, color: Colors.blue);
if (code.contains("ipc_baby_cry")) return Icon(Icons.child_friendly, color: Colors.pink);
if (code.contains("ipc_antibreak")) return Icon(Icons.security, color: Colors.red);
if (code.contains("ipc_low_battery")) return Icon(Icons.battery_alert, color: Colors.orange);
if (code.contains("login_msg_center")) return SvgPicture.asset('assets/images/icons/emoji_bell.svg');
return Icon(Icons.help);
}

enum MessageType { private, system }

class WarningScreen extends StatefulWidget {
  // final bool embedded;
  final VoidCallback? onBack;
  final String? deviceId;
  final WarningScreenMode mode;
  const WarningScreen({super.key, this.onBack, this.deviceId, required this.mode});

  @override
  State<WarningScreen> createState() => WarningScreenState();
}

class WarningScreenState extends State<WarningScreen> {
  static const _defaultOffset = 0;
  static const _defaultLimit = 100;
  final _sc = ScrollController();
  String? lastLoadedDeviceId;
  bool inFlight = false;
  bool _hasLoadedInitially = false;
  MessageType selectedTab = MessageType.private; // Default to private messages
  @override
  void initState() {
    super.initState();

    _sc.addListener(() {
      if (_sc.position.extentAfter < 300) {
        final s = context.read<AlertBloc>().state;
        if (s is! MessagesLoaded) return;

        if ((widget.deviceId?.isNotEmpty ?? false)) {
          context.read<AlertBloc>().add(
            LoadOlderMessagesByIdEvent(msgSrcId: widget.deviceId!, offset: s.messages.length),
          );
        } else {
          context.read<AlertBloc>().add(LoadAllMessagesEvent(offset: s.messages.length, limit: _defaultLimit));
        }
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tự động load data khi màn hình được hiển thị
    if (!_hasLoadedInitially) {
      _hasLoadedInitially = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        dispatchLoad();
      });
    }
  }

  void dispatchLoad() {
    final bloc = context.read<AlertBloc>();
    final curState = bloc.state;

    // Always load for tab change, but skip if same data and same tab
    if (curState is MessagesLoaded &&
        curState.messages.isNotEmpty &&
        lastLoadedDeviceId == widget.deviceId &&
        !inFlight) {
      return;
    }

    inFlight = true;
    lastLoadedDeviceId = widget.deviceId;

    switch (widget.mode) {
      case WarningScreenMode.embeddedInLiveView:
        if (widget.deviceId?.isNotEmpty ?? false) {
          bloc.add(LoadMessagesByIdEvent(offset: _defaultOffset, limit: _defaultLimit, deviceId: widget.deviceId!));
        }
        break;

      case WarningScreenMode.tabMain:
      default:
        bloc.add(LoadAllMessagesEvent(offset: _defaultOffset, limit: _defaultLimit));
        break;
    }

    Future.delayed(const Duration(milliseconds: 200), () => inFlight = false);
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    inFlight = false; // Reset to force reload
    lastLoadedDeviceId = '__force_reload__'; // Force reload bằng cách reset lastLoadedDeviceId
    dispatchLoad();
    await Future.delayed(const Duration(milliseconds: 350));
  }

  /// Public method để force refresh từ bên ngoài (TabContentWidget)
  void forceRefresh() {
    inFlight = false;
    lastLoadedDeviceId = '__force_reload__';
    dispatchLoad();
  }

  List<TuyaMessage> _filterMessagesByTab(List<TuyaMessage> messages) {
    switch (selectedTab) {
      case MessageType.private:
        // Filter for device messages (exclude system messages)
        return messages.where((msg) => msg.msgCode != 'login_msg_center' && msg.msgSrcId.isNotEmpty).toList();
      case MessageType.system:
        // Filter for system messages
        return messages.where((msg) => msg.msgCode == 'login_msg_center' || msg.msgSrcId.isEmpty).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.mode == WarningScreenMode.embeddedInLiveView)
                IconButton(icon: const Icon(Icons.arrow_back), onPressed: widget.onBack),
              Expanded(
                child: Text(
                  localization.alert_message_title ?? "",
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500),
                ),
              ),

              IconButton(
                icon: Icon(Icons.settings, color: Colors.grey[600]),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.settingmessagenotification);
                },
              ),
            ],
          ),
          SizedBox(height: 8.sp),
          Row(
            spacing: 10.w,
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTab = MessageType.private;
                    });
                    // Load data only when tab is tapped
                    if (!_hasLoadedInitially) {
                      _hasLoadedInitially = true;
                    }
                    _refresh(); // Reload messages for new tab
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.r),
                      color:
                          selectedTab == MessageType.private
                              ? AppTheme.lightPrimaryColor.withOpacity(0.1)
                              : Theme.of(context).cardColor,
                      border:
                          selectedTab == MessageType.private
                              ? Border.all(color: AppTheme.lightPrimaryColor, width: 2)
                              : null,
                    ),
                    padding: EdgeInsets.all(15.sp),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          spacing: 14.h,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 5.w),
                              child: SvgPicture.asset(
                                'assets/images/icons/person_group.svg',
                                colorFilter:
                                    selectedTab == MessageType.private
                                        ? ColorFilter.mode(AppTheme.lightPrimaryColor, BlendMode.srcIn)
                                        : null,
                              ),
                            ),
                            Text(
                              localization.private_notification ?? 'Thông báo riêng tư',
                              style: GoogleFonts.inter(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: selectedTab == MessageType.private ? AppTheme.lightPrimaryColor : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedTab = MessageType.system;
                    });
                    // Load data only when tab is tapped
                    if (!_hasLoadedInitially) {
                      _hasLoadedInitially = true;
                    }
                    _refresh(); // Reload messages for new tab
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14.r),
                      color:
                          selectedTab == MessageType.system
                              ? AppTheme.lightPrimaryColor.withOpacity(0.1)
                              : Theme.of(context).cardColor,
                      border:
                          selectedTab == MessageType.system
                              ? Border.all(color: AppTheme.lightPrimaryColor, width: 2)
                              : null,
                    ),
                    padding: EdgeInsets.all(15.sp),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          spacing: 14.h,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(left: 5.w),
                              child: SvgPicture.asset(
                                'assets/images/icons/emoji_bell.svg',
                                colorFilter:
                                    selectedTab == MessageType.system
                                        ? ColorFilter.mode(AppTheme.lightPrimaryColor, BlendMode.srcIn)
                                        : null,
                              ),
                            ),
                            Text(
                              localization.system_notification ?? 'Thông báo hệ thống',
                              style: GoogleFonts.inter(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: selectedTab == MessageType.system ? AppTheme.lightPrimaryColor : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: BlocBuilder<AlertBloc, AlertState>(
              builder: (context, state) {
                if (state is MessagesLoaded || state is AlertError || state is AlertDaysLoaded) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    LoaddingIndicator.hide(context);
                  });
                }
                if (state is AlertInitial) {
                  // Don't auto-load, show empty state
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_none, size: 64.sp, color: Colors.grey),
                        SizedBox(height: 16.sp),
                        Text(
                          localization.notification_empty ?? "",
                          style: TextStyle(color: Colors.grey, fontSize: 16.sp),
                        ),
                        // SizedBox(height: 16.sp),
                        // Text('Tap a tab to load messages', style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                      ],
                    ),
                  );
                }
                if (state is AlertLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is AlertError) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    LoaddingIndicator.hide(context);
                  });
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.message,
                          style: TextStyle(color: Colors.red, fontSize: 14.sp),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12.sp),
                        ElevatedButton.icon(
                          onPressed: dispatchLoad,
                          icon: const Icon(Icons.refresh),
                          label: Text(localization.retry ?? 'Thử lại'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is MessagesLoaded) {
                  final allItems = state.messages;
                  final filteredItems = _filterMessagesByTab(allItems);

                  if (selectedTab == MessageType.system) {
                    // For system messages, display them directly without grouping by device
                    final systemMessages = filteredItems;

                    if (systemMessages.isEmpty) {
                      return Container(
                        alignment: Alignment.center,
                        child: RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView(
                            shrinkWrap: true,
                            controller: _sc,
                            children: [
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32.sp),
                                  child: Column(
                                    children: [
                                      Icon(Icons.notifications_none, size: 64.sp, color: Colors.grey),
                                      SizedBox(height: 16.sp),
                                      Text(
                                        localization.notification_empty ?? "",
                                        style: TextStyle(color: Colors.grey, fontSize: 16.sp),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Sort system messages by time
                    systemMessages.sort((a, b) => b.time.compareTo(a.time));

                    final ui = <Widget>[];
                    for (final msg in systemMessages) {
                      final label = viLabelFromMsgCode(msg.msgCode, msg.msgTypeContent, context);
                      final thumb =
                          firstPic(msg.icon) ?? firstPic(msg.attachPics) ?? 'assets/images/icons/emoji_bell.svg';

                      ui.add(SizedBox(height: 8.sp));
                      ui.add(
                        SystemMessageTile(
                          title: msg.title.ifEmpty(localization.system_notification ?? 'Thông báo hệ thống'),
                          subtitle: '${formatWhen(msg)} | $label',
                          content: msg.msgContent,
                          thumb: thumb,
                          localization: localization,
                          onTap:
                              (widget.deviceId == null || widget.deviceId!.isEmpty)
                                  ? null
                                  : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => CategoryDetailScreen(
                                              day: DateTime.now(),
                                              title: localization.system_notification ?? 'Thông báo hệ thống',
                                              items: [msg], // Just this message
                                              msgSrcId: msg.msgSrcId, // Empty for system messages
                                              onfresh: _refresh,
                                            ),
                                      ),
                                    );
                                  },
                        ),
                      );
                    }

                    return RefreshIndicator(onRefresh: _refresh, child: ListView(controller: _sc, children: ui));
                  }

                  // For private messages (existing logic)
                  final items = filteredItems;

                  if (items.isEmpty) {
                    return Container(
                      alignment: Alignment.center,
                      child: RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          shrinkWrap: true,
                          controller: _sc,
                          children: [
                            Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.sp),
                                child: Column(
                                  children: [
                                    Icon(Icons.group, size: 64.sp, color: Colors.grey),
                                    SizedBox(height: 16.sp),
                                    Text(
                                      localization.notification_empty ?? "",
                                      style: TextStyle(color: Colors.grey, fontSize: 16.sp),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // 🔥 Gộp theo device (msgSrcId)
                  final byDevice = <String, List<TuyaMessage>>{};
                  for (final m in items) {
                    final key = m.msgSrcId.ifEmpty('');
                    if (key.isEmpty) continue; // bỏ system nếu cần
                    (byDevice[key] ??= <TuyaMessage>[]).add(m);
                  }

                  // sort từng group & order device theo event mới nhất
                  for (final list in byDevice.values) {
                    list.sort((a, b) => b.time.compareTo(a.time));
                  }
                  final deviceIds =
                      byDevice.keys.toList()
                        ..sort((a, b) => byDevice[b]!.first.time.compareTo(byDevice[a]!.first.time));

                  final ui = <Widget>[];
                  for (final devId in deviceIds) {
                    final devMsgs = byDevice[devId]!;
                    final latest = devMsgs.first;
                    debugPrint("latest.deviceName::: ${latest.deviceName} ---- ${latest.devName}");
                    // thumb: ưu tiên icon, rồi attachPics
                    final thumb = firstPic(latest.icon) ?? firstPic(latest.attachPics) ?? 'assets/images/video.png';
                    final latestLabel = viLabelFromMsgCode(latest.msgCode, latest.msgTypeContent, context);
                    ui.add(SizedBox(height: 8.sp));
                    ui.add(
                      DeviceMessageTile(
                        devName: latest.devName.ifEmpty(latest.deviceName),
                        subtitle: '${formatWhen(latest)} | $latestLabel', // 👈
                        localization: localization,
                        thumb: thumb,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => CategoryDetailScreen(
                                    day: DateTime.now(),
                                    title: latest.title.ifEmpty('Camera'),
                                    items: allItems, // ✅ đưa full list

                                    msgSrcId: devId, // ✅ detail lọc theo device
                                    onfresh: _refresh,
                                  ),
                            ),
                          );
                        },
                      ),
                    );
                  }

                  return RefreshIndicator(onRefresh: _refresh, child: ListView(controller: _sc, children: ui));
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

extension _StrX on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
