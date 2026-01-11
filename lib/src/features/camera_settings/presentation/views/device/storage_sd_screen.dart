/// -------------------------------------------------------------------------
/// 📁 storage_sd_screen.dart
///
/// ✅ Mục đích:
/// Màn hình cài đặt và quản lý bộ nhớ SD của thiết bị.
///
/// ✅ Flow:
/// - Load dữ liệu SD card từ Tuya qua các DP code:
/// - 109: sd_storage (total|used|free) -> KB
/// - 110: sd_status
/// - 150: record_switch (bật/tắt ghi hình)
/// - 151: record_mode (chế độ ghi hình: 1=sự kiện, 2=liên tục)
/// - Hiển thị trạng thái thẻ nhớ, dung lượng đã dùng, progress bar.
/// - Cho phép bật/tắt ghi hình, chuyển đổi chế độ ghi, định dạng thẻ nhớ.
/// -------------------------------------------------------------------------

library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:camera_app/src/widgets/loaddings/loading_overlay_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StorageSDScreen extends StatefulWidget {
  const StorageSDScreen({super.key});

  @override
  State<StorageSDScreen> createState() => _StorageSDScreenState();
}

class _StorageSDScreenState extends State<StorageSDScreen> with WidgetsBindingObserver {
  static const _dpDelayMs = 700; // thời gian chờ khi gửi lệnh lên server
  static const _kbPerGb = 1024 * 1024;

  String? deviceId;
  late TuyaCameraEntity device;

  // State từ server - ĐỂ NULL để biết chưa có data
  String? sdStorage; // DP 109 - null = chưa load
  String? sdStatus; // DP 110 - null = chưa load
  bool? recordSwitch; // DP 150 - null = chưa load
  bool? motionRecord;
  String? recordMode; // DP 151 - null = chưa load
  double usedPercentage = 0.0;
  final Map<String, bool?> dpSupport = {'109': null, '110': null, '150': null, '151': null, '113': null};
  // Tính cho UI - chỉ khi đã có data
  bool get isEventMode => recordMode == "1";
  bool get isContinuousMode => recordMode == "2";

  // Kiểm tra đã load xong tất cả data chưa
  bool get hasAllData => sdStorage != null || sdStatus != null || recordSwitch != null || recordMode != null;
  bool get hasBaseData => sdStorage != null && sdStatus != null;
  bool get hasRecordingData =>
      dpSupport['150'] == true && dpSupport['151'] == true && recordSwitch != null && recordMode != null;
  // Base: chỉ cần MỘT trong 109/110 là cũng cho hiện phần base
  bool get hasSomeBaseData => sdStorage != null || sdStatus != null;

  bool get hasMotionRecordOnly => dpSupport['150'] != true && dpSupport['113'] == true && motionRecord != null;
  bool get showRecordingCard => (recordSwitch != null) || hasRecordingData || hasMotionRecordOnly;

  // !

  String? currentDpCode;
  bool isLoading = false;
  late String loadingMessage;
  bool isDataLoaded = false;
  bool _hasInitialized = false; // Flag để tránh load nhiều lần

  // ✅ FIX 1: Thêm flag để tránh rebuild không cần thiết
  bool _isProcessingAction = false;

  // ✅ FIX 2: Cache UI state để tránh flicker
  Widget? _cachedContent;

  @override
  void initState() {
    super.initState();
    // ✅ Khởi tạo loading state ngay từ đầu
    _resetLoadingState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadingMessage = S.of(context)!.progress;
    // ✅ Chỉ load data 1 lần khi lần đầu vào màn hình
    if (!_hasInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        device = args['device'];
        deviceId = device.devId;
        _hasInitialized = true;
        // ✅ Load data ngay khi có deviceId
        _loadSdCardData();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && deviceId != null && mounted && !_isProcessingAction) {
      _resetLoadingState();
      _loadSdCardData();
    }
  }

  // ✅ FIX 3: Optimized reset loading state - không reset data đã có
  void _resetLoadingState() {
    debugPrint("resetLoadding");
    if (mounted && !_isProcessingAction) {
      setState(() {
        isDataLoaded = false;
        isLoading = true;
        loadingMessage = "Loading...";
        // ✅ Chỉ reset data khi thực sự cần thiết
        if (!(sdStorage != null || sdStatus != null || recordSwitch != null || recordMode != null)) {
          sdStorage = null;
          sdStatus = null;
          recordSwitch = null;
          recordMode = null;
          usedPercentage = 0.0;
        }
      });
    }
  }

  void _handleMotionRecordChange(bool value) {
    if (mounted) {
      final localization = S.of(context);
      setState(() {
        _isProcessingAction = true;
        isLoading = true;
        loadingMessage = localization?.processing ?? "Processing...";
        motionRecord = value;
        _cachedContent = null;
      });
    }
    _setDpWithDelay({'113': value});
  }

  // ------------------------ LOAD DATA ------------------------

  void _loadSdCardData() {
    if (deviceId != null && !isDataLoaded && !_isProcessingAction) {
      if (mounted) {
        final localization = S.of(context);
        setState(() {
          isLoading = true;
          loadingMessage = "Loading...";
        });
      }
      final bloc = context.read<TuyaCameraBloc>();
      _getDpValue(bloc, '109');
    }
  }

  void _getDpValue(TuyaCameraBloc bloc, String dpCode) {
    currentDpCode = dpCode;
    bloc.add(GetDpJsonValueEvent(devId: deviceId!, dpCode: dpCode));
  }

  // ------------------------ UI ------------------------

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final title = args?['title'] as String?;
    final localization = S.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: BlocListener<TuyaCameraBloc, TuyaCameraState>(
        listener: (context, state) {
          debugPrint("state statusCard::::$state");
          if (state is DpJsonLoading) {
            final localization = S.of(context);
            setState(() {
              isLoading = true;
              loadingMessage = "Loading...";
            });
          }
          if (state is DpJsonValueLoaded) {
            _handleDpValueByCode(state.dpCode, state.value); // xử lý theo dpCode, KHÔNG cần currentDpCode
          } else if (state is DpJsonValueNotFound) {
            _handleDpNotFound(currentDpCode ?? ''); // nếu Bloc chưa emit dpCode trong NotFound
          } else if (state is TuyaCameraJsonSetSuccess) {
            _handleActionSuccess();
          } else if (state is TuyaCameraError) {
            if (mounted) {
              setState(() {
                isLoading = false;
                _isProcessingAction = false; // ✅ Reset processing flag
              });
            }
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
          }
        },
        child: LoadingOverlayWidget(isLoading: isLoading, loadingText: loadingMessage, child: _buildBody(localization)),
      ),
    );
  }

  // ✅ FIX 5: Tách riêng body để tránh rebuild không cần thiết
  Widget _buildBody(S localization) {
    // ✅ Cache content khi đã có đủ data để tránh flicker
    if ((hasSomeBaseData || recordSwitch != null || hasRecordingData) && !isLoading) {
      _cachedContent ??= _buildContent(localization);
      return _cachedContent!;
    }
    if (hasSomeBaseData || recordSwitch != null || hasRecordingData) {
      return _buildContent(localization);
    }

    return const SizedBox(width: double.infinity, height: double.infinity, child: Center(child: SizedBox.shrink()));
  }

  // ✅ Tách riêng content để dễ quản lý
  Widget _buildContent(S localization) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        spacing: 16.h,
        children: [
          // Cài đặt ghi hình
          if (showRecordingCard)
            Container(
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12.r)),
              child: Column(
                spacing: 8.h,
                children: [
                  // Bật/tắt ghi hình
                  if (recordSwitch != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(localization.toggle_record, style: const TextStyle(fontWeight: FontWeight.w600)),
                        CustomSwitch(
                          value: recordSwitch ?? false,
                          onChanged: (value) {
                            if (!isLoading && !_isProcessingAction) _handleRecordSwitchChange(value);
                          },
                        ),
                      ],
                    ),

                  // Chỉ hiện mode khi đã bật ghi hình
                  if ((recordSwitch == true) && hasRecordingData) ...[
                    SizedBox(height: 6.h),
                    // Mode 1: Sự kiện
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                localization.record_on_alarm,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            CustomSwitch(
                              value: isEventMode,
                              onChanged: (value) {
                                if (!isLoading && !_isProcessingAction && value) _handleRecordModeChange("1");
                              },
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 300.w,
                          child: Text(
                            localization.record_on_alarm_description,
                            style: TextStyle(fontSize: 12.sp, color: AppTheme.getSecondaryTextColor(context)),
                          ),
                        ),
                      ],
                    ),
                    // Mode 2: Liên tục
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                localization.record_all_day,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            CustomSwitch(
                              value: isContinuousMode,
                              onChanged: (value) {
                                if (!isLoading && !_isProcessingAction && value) _handleRecordModeChange("2");
                              },
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          localization.record_all_day_description,
                          style: TextStyle(fontSize: 12.sp, color: AppTheme.getSecondaryTextColor(context)),
                        ),
                      ],
                    ),
                  ],

                  if (dpSupport['150'] != true && dpSupport['113'] == true && motionRecord != null) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                localization.record_when_motion ?? "",
                                style: const TextStyle(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            CustomSwitch(
                              value: motionRecord ?? false,
                              onChanged: (value) {
                                if (!isLoading && !_isProcessingAction) _handleMotionRecordChange(value);
                              },
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 300.w,
                          child: Text(
                            localization.record_when_motion_description ?? "",
                            style: TextStyle(fontSize: 12.sp, color: AppTheme.getSecondaryTextColor(context)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

          // Dung lượng & trạng thái
          Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12.r)),
            child: Column(
              spacing: 12.h,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        localization.status_storage,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        "${localization.capacity}: ${sdStorage ?? '0GB'}",
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(flex: 2, child: Text(localization.sdcard_status, overflow: TextOverflow.ellipsis)),
                    Expanded(
                      flex: 1,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 8.w,
                            height: 8.h,
                            decoration: BoxDecoration(color: _getSDStatusColor(), shape: BoxShape.circle),
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              sdStatus ?? localization.sd_status_checking,
                              style: TextStyle(color: _getSDStatusColor()),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Stack(
                  alignment: Alignment.centerRight,
                  children: [
                    Container(
                      height: 25.h,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10.r)),
                      child: LinearProgressIndicator(
                        value: usedPercentage,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                      ),
                    ),
                    Padding(padding: EdgeInsets.only(right: 8.w), child: Text(_getUsedStorage())),
                  ],
                ),
              ],
            ),
          ),

          // Nút Format
          CustomBottom(
            horizontal: 20.w,
            vertical: 10.h,
            onPressed:
                (isLoading || _isProcessingAction)
                    ? null
                    : () async {
                      final localization = S.of(context)!;
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder:
                            (_) => AlertDialog(
                              title: Text(localization.format_memory),
                              content: Text(localization.description_format_sd),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: Text(localization.cancel, style: const TextStyle(color: Colors.red)),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: Text(localization.confirm),
                                ),
                              ],
                            ),
                      );
                      if (confirm == true) _formatSdCard();
                    },
            title: localization.format_memory,
          ),
        ],
      ),
    );
  }

  // ------------------------ HANDLE SERVER RESPONSES ------------------------

  void _handleDpValueByCode(String dpCode, String value) {
    setState(() {
      isLoading = false;
      isDataLoaded = true;
    });
    // setState(() {
    switch (dpCode) {
      case '109':
        dpSupport['109'] = true;
        _parseSdStorageInfo(value);
        // hỏi 110 nếu chưa có
        if (sdStatus == null) _getDpValue(context.read<TuyaCameraBloc>(), '110');
        // 👉 hỏi 113 độc lập
        if (dpSupport['113'] == null) _getDpValue(context.read<TuyaCameraBloc>(), '113');
        break;

      case '110':
        dpSupport['110'] = true;
        sdStatus = _parseSdStatus(value);
        // hỏi 150 nếu chưa biết support
        if (dpSupport['150'] == null) _getDpValue(context.read<TuyaCameraBloc>(), '150');
        // 👉 vẫn hỏi 113 nếu chưa
        if (dpSupport['113'] == null) _getDpValue(context.read<TuyaCameraBloc>(), '113');
        break;

      case '150':
        if (value != 'null') {
          dpSupport['150'] = true;
          recordSwitch = _parseBool(value);
          if (dpSupport['151'] == null) _getDpValue(context.read<TuyaCameraBloc>(), '151');
          // vẫn ok nếu trước đó đã load 113
          if (dpSupport['113'] == null) _getDpValue(context.read<TuyaCameraBloc>(), '113');
        } else {
          // ❌ KHÔNG đụng tới 113 ở đây nữa
          dpSupport['150'] = false;
          recordSwitch = null;
          recordMode = null;
        }
        break;

      case '151':
        final parsed = _parseMode(value);
        if (parsed == '1' || parsed == '2') {
          dpSupport['151'] = true;
          recordMode = parsed;
        } else {
          dpSupport['151'] = true;
        }
        // đảm bảo có 113
        if (dpSupport['113'] == null) _getDpValue(context.read<TuyaCameraBloc>(), '113');
        break;

      case '113':
        if (value != 'null') {
          dpSupport['113'] = true;
          motionRecord = _parseBool(value);
        } else {
          dpSupport['113'] = false;
          motionRecord = null;
        }
        break;
    }

    // ✅ đủ dữ liệu để hiện UI nếu có bất kỳ cái nào trong đám này
    if (sdStorage != null || sdStatus != null || recordSwitch != null || recordMode != null || motionRecord != null) {
      isLoading = false;
      isDataLoaded = true;
      _cachedContent = null;
    }
    // });
  }

  void _handleDpNotFound(String dpCode) {
    setState(() {
      if (dpCode == '109' || dpCode == '110') {
        dpSupport[dpCode] = false;
        isLoading = false;
        isDataLoaded = true;
      } else if (dpCode == '150' || dpCode == '151' || dpCode == '113') {
        dpSupport[dpCode] = false;

        if (dpCode == '150') {
          // ❗ chỉ reset thứ thuộc 150
          recordSwitch = null;
          recordMode = null;
          // ❌ KHÔNG động vào 113 ở đây nữa
        }

        if (sdStorage != null || sdStatus != null || motionRecord != null) {
          isLoading = false;
          isDataLoaded = true;
        }
      }
    });
  }

  // ✅ FIX 6: Optimized action success handling
  void _handleActionSuccess() {
    debugPrint('✅ Action completed successfully');

    if (mounted) {
      setState(() {
        isLoading = false;
        _isProcessingAction = false;
      });
    }

    // ✅ Tăng delay và chỉ reload khi thực sự cần thiết
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted && !_isProcessingAction) {
        debugPrint('🔄 Reloading data after action success');
        _cachedContent = null; // Clear cache
        _resetLoadingState();
        _loadSdCardData();
      }
    });
  }

  // ------------------------ PARSERS ------------------------

  bool _parseBool(dynamic v) {
    final s = v.toString().trim().toLowerCase();
    return s == '1' || s == 'true' || s == 'on';
  }

  String _parseMode(dynamic v) {
    final s = v.toString().trim();
    debugPrint('🔍 Parsing mode: "$s"');

    if (s == '1' || s == '2') return s;

    // ✅ IGNORE "true"/"false" responses - đây là bug của server
    if (s.toLowerCase() == 'true' || s.toLowerCase() == 'false') {
      debugPrint('⚠️ Server returned boolean "$s" for DP 151, keeping current mode: $recordMode');
      return recordMode ?? '1'; // giữ nguyên mode hiện tại
    }

    // đôi khi firmware trả "event"/"always" hoặc rỗng -> chuẩn hóa
    final lower = s.toLowerCase();
    if (lower.contains('event')) return '1';
    if (lower.contains('continuous') || lower.contains('always')) return '2';

    debugPrint('⚠️ Invalid mode value: "$s"');
    return ''; // không hợp lệ -> sẽ self-heal nếu cần
  }

  void _parseSdStorageInfo(String value) {
    try {
      final parts = value.split('|');
      if (parts.length >= 3) {
        final totalKB = int.tryParse(parts[0]) ?? 0;
        final usedKB = int.tryParse(parts[1]) ?? 0;

        final totalGB = totalKB / _kbPerGb;
        final usedGB = usedKB / _kbPerGb;

        sdStorage = '${totalGB.toStringAsFixed(1)}GB';
        usedPercentage = totalKB > 0 ? usedKB / totalKB : 0.0;

        debugPrint(
          'SD Storage: total=${totalGB.toStringAsFixed(2)}GB, used=${usedGB.toStringAsFixed(2)}GB, ${(usedPercentage * 100).toStringAsFixed(1)}%',
        );
      }
    } catch (e) {
      debugPrint("❌ Error parsing storage info: $e");
    }
  }

  String _parseSdStatus(String value) {
    final localization = S.of(context);
    switch (value) {
      case '1':
        return localization?.sd_status_normal ?? 'Normal';
      case '2':
        return localization?.sd_status_error ?? 'Card Error';
      case '3':
        return localization?.sd_status_full ?? 'Full';
      case '4':
        return localization?.sd_status_formatting ?? 'Formatting';
      case '5':
        return localization?.sd_status_no_card ?? 'No Card';
      case '7':
        return localization?.sd_status_starting ?? 'Starting';
      default:
        return localization?.sd_status_normal ?? 'Normal';
    }
  }

  // ------------------------ ACTIONS (SEND TO SERVER) ------------------------

  void _formatSdCard() {
    if (deviceId == null) return;
    if (mounted) {
      final localization = S.of(context);
      setState(() {
        _isProcessingAction = true;
        isLoading = true;
        loadingMessage = localization?.processing ?? "Processing...";
      });
    }
    context.read<TuyaCameraBloc>().add(SetDpJsonValueEvent(deviceId: deviceId!, dps: {'111': true}));
  }

  void _handleRecordSwitchChange(bool value) {
    if (mounted) {
      final localization = S.of(context);
      setState(() {
        _isProcessingAction = true;
        isLoading = true;
        loadingMessage = localization?.processing ?? "Processing...";
        recordSwitch = value;
        _cachedContent = null; // ✅ Clear cache để UI update ngay
      });
    }

    // Nếu bật ghi hình mà mode hiện tại không hợp lệ -> set 151 trước, rồi bật 150
    if (value && !(recordMode == "1" || recordMode == "2")) {
      recordMode = "1"; // default an toàn
      _setDpWithDelay({'151': recordMode}).then((_) {
        _setDpWithDelay({'150': true});
      });
    } else {
      // Chỉ đổi switch
      _setDpWithDelay({'150': value});
    }
  }

  void _handleRecordModeChange(String targetMode) {
    debugPrint('🎯 User changing mode to: $targetMode');

    // Chỉ gọi khi muốn ON một mode -> đảm bảo mode còn lại OFF bằng cách gửi duy nhất DP 151
    if (mounted) {
      final localization = S.of(context);
      setState(() {
        _isProcessingAction = true;
        isLoading = true;
        loadingMessage = localization?.processing ?? "Processing...";
        recordMode = targetMode;
        _cachedContent = null; // ✅ Clear cache để UI update ngay
      });
    }

    // Nếu switch đang OFF, ưu tiên bật switch trước rồi set mode (để tránh trạng thái nhìn sai)
    if (recordSwitch != true) {
      debugPrint('📝 Setting switch ON first, then mode to $targetMode');
      recordSwitch = true;
      _setDpWithDelay({'150': true}).then((_) {
        _setDpWithDelay({'151': targetMode});
      });
    } else {
      debugPrint('📝 Setting mode directly to $targetMode');
      _setDpWithDelay({'151': targetMode});
    }
  }

  Future<void> _setDpWithDelay(Map<String, dynamic> dps, {int? delayMs}) async {
    if (deviceId == null) return;
    final ms = delayMs ?? _dpDelayMs;
    debugPrint('⏳ Waiting ${ms}ms before sending DP: $dps');
    await Future.delayed(Duration(milliseconds: ms));
    if (!mounted) return;
    debugPrint('📤 Sending DP to server: $dps');
    context.read<TuyaCameraBloc>().add(SetDpJsonValueEvent(deviceId: deviceId!, dps: dps));
  }

  // ------------------------ HELPERS ------------------------

  String _getUsedStorage() {
    if (sdStorage != null && sdStorage!.contains('GB')) {
      final totalGBStr = sdStorage!.replaceAll('GB', '');
      final totalGB = double.tryParse(totalGBStr) ?? 0.0;
      final usedGB = (totalGB * usedPercentage).toStringAsFixed(1);
      return "$usedGB GB / ${totalGB.toStringAsFixed(1)} GB";
    }
    return '0 GB / 0 GB';
  }

  Color _getSDStatusColor() {
    final localization = S.of(context);
    final status = sdStatus ?? localization?.sd_status_checking ?? 'Checking...';
    final normalStatus = localization?.sd_status_normal ?? 'Normal';
    final errorStatus = localization?.sd_status_error ?? 'Card Error';
    final fullStatus = localization?.sd_status_full ?? 'Full';
    final formattingStatus = localization?.sd_status_formatting ?? 'Formatting';
    final noCardStatus = localization?.sd_status_no_card ?? 'No Card';
    final startingStatus = localization?.sd_status_starting ?? 'Starting';

    if (status == normalStatus) {
      return Colors.green;
    } else if (status == errorStatus) {
      return Colors.red;
    } else if (status == fullStatus) {
      return Colors.orange;
    } else if (status == formattingStatus) {
      return Colors.blue;
    } else if (status == noCardStatus) {
      return Colors.grey;
    } else if (status == startingStatus) {
      return Colors.amber;
    } else {
      return Colors.grey;
    }
  }
}
