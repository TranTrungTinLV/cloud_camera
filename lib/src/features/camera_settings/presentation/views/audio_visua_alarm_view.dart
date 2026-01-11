/*
 * AcousticAlarmScreen - Màn hình hiển thị cấu hình âm thanh cảnh báo
 *
 * Cách hoạt động:
 * 1. Widget này tạo ra màn hình cho phép người dùng cấu hình các thiết lập âm thanh và đèn báo động
 * 2. Người dùng có thể bật/tắt báo động âm thanh và báo động âm thanh kèm đèn nhấp nháy
 * 3. Khi một trong các tùy chọn được bật, tùy chọn cài đặt âm thanh chi tiết sẽ hiển thị
 * 4. Người dùng có thể xác nhận lựa chọn bằng nút "Lưu" để lưu các cài đặt
 * 5. Các cài đặt sẽ được áp dụng khi có sự cố báo động xảy ra trong ứng dụng camera
 *
 * Cách sử dụng:
 * - Thêm AcousticAlarmScreen vào routes của ứng dụng
 * - Điều hướng đến màn hình này khi người dùng muốn cấu hình âm thanh báo động
 * - Có thể truyền title qua arguments của route để tùy chỉnh tiêu đề màn hình
 * - Cài đặt được lưu khi người dùng nhấn nút "Lưu"
 *
 * Các tham số:
 * - title: Tiêu đề màn hình (được truyền qua route arguments)
 * - _isAudioAlarmEnabled: Trạng thái bật/tắt của báo động âm thanh
 * - _isFlashingAlarmEnabled: Trạng thái bật/tắt của báo động âm thanh kèm đèn nhấp nháy
 */

library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_bloc.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_event.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_state.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/switch_options_visua_alarm_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 👉 Màn hình cấu hình âm thanh cảnh báo.
class AcousticAlarmScreen extends StatefulWidget {
  const AcousticAlarmScreen({super.key});

  @override
  State<AcousticAlarmScreen> createState() => _AcousticAlarmScreenState();
}

class _AcousticAlarmScreenState extends State<AcousticAlarmScreen> {
  // Trạng thái của các switch
  bool _isAudioAlarmEnabled = false;
  bool _isFlashingAlarmEnabled = false;

  // Loại âm thanh đã chọn
  String _soundType = 'siren';

  // Tên hiển thị của loại âm thanh
  String _soundTypeName = 'Còi';

  // ID của thiết bị
  String _deviceId = '';

  // Bloc để quản lý trạng thái báo động âm quang
  late AudioVisualAlarmBloc _audioVisualAlarmBloc;

  // Flag để đánh dấu đã fetch dữ liệu: Chỉ dành cho dev khi chưa có sdk. Khi nào có sẽ xoá
  bool _hasInitialFetch = false;

  @override
  void initState() {
    super.initState();

    // Khởi tạo bloc từ service locator
    _audioVisualAlarmBloc = sl<AudioVisualAlarmBloc>();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Lấy deviceId từ tham số truyền vào qua route
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('deviceId')) {
      _deviceId = args['deviceId'];

      // Gửi sự kiện lấy cài đặt báo động từ thiết bị
      if (!_hasInitialFetch) {
        _audioVisualAlarmBloc.add(FetchAudioVisualAlarmSettingsEvent(deviceId: _deviceId));
        _hasInitialFetch = true;
      }
    } else {
      // Nếu không có deviceId, đặt giá trị mặc định
      setState(() {
        _isAudioAlarmEnabled = false;
        _isFlashingAlarmEnabled = false;
        _soundType = 'siren';
        _soundTypeName = 'siren';
      });
    }
  }

  @override
  void dispose() {
    // Không cần đóng bloc vì đã được quản lý bởi service locator
    super.dispose();
  }

  // Cập nhật cài đặt báo động âm quang
  void _updateSettings() {
    if (_deviceId.isEmpty) {
      debugPrint("Không thể cập nhật cài đặt: Không có device ID");
      return;
    }

    // Gửi sự kiện cập nhật cài đặt báo động âm quang
    _audioVisualAlarmBloc.add(
      UpdateAudioVisualAlarmSettingsEvent(
        deviceId: _deviceId,
        isAudioEnabled: _isAudioAlarmEnabled,
        isFlashingEnabled: _isFlashingAlarmEnabled,
        soundType: _soundType,
      ),
    );
  }

  // Lấy tên hiển thị của loại âm thanh dựa trên giá trị
  String _getSoundTypeName(String soundType) {
    switch (soundType) {
      case 'custom':
        return S.of(context)!.custom_record;
      case 'dog_bark':
        return S.of(context)!.barking;
      case 'siren':
        return S.of(context)!.whistle;
      default:
        return 'Còi';
    }
  }

  // Chuyển đến màn hình chọn loại âm thanh
  Future<void> _navigateToSoundSelection() async {
    final result = await Navigator.pushNamed(
      context,
      '/alarm-sound-selection',
      arguments: {
        'deviceId': _deviceId,
        'isAudioEnabled': _isAudioAlarmEnabled,
        'isFlashingEnabled': _isFlashingAlarmEnabled,
        'currentSoundType': _soundType,
      },
    );
    if (result != null && result is String) {
      setState(() {
        _soundType = result;
        _soundTypeName = _getSoundTypeName(result);
      });
      // Cập nhật cài đặt sau khi thay đổi âm thanh
      _updateSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    String? title = args?['title'] ?? '';
    final localizations = S.of(context);

    return BlocProvider.value(
      value: _audioVisualAlarmBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
          iconTheme: const IconThemeData(color: AppTheme.lightSecondButtonColor),
          centerTitle: true,
        ),
        body: BlocConsumer<AudioVisualAlarmBloc, AudioVisualAlarmState>(
          listener: (context, state) {
            if (state is AudioVisualAlarmLoaded) {
              // Cập nhật UI khi đã tải xong cài đặt ban đầu
              setState(() {
                _isAudioAlarmEnabled = state.isAudioEnabled;
                _isFlashingAlarmEnabled = state.isFlashingEnabled;
                if (state.soundType != null) {
                  _soundType = state.soundType!;
                  _soundTypeName = _getSoundTypeName(_soundType);
                }
              });
            } else if (state is AudioVisualAlarmError) {
              debugPrint("Lỗi:::: Cập nhật Thất bại");
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Lỗi: ${state.message}'), backgroundColor: Colors.red));
            }
          },
          builder: (context, state) {
            // Sử dụng state từ bloc để hiển thị UI
            final isAudioEnabled = state is AudioVisualAlarmLoaded ? state.isAudioEnabled : _isAudioAlarmEnabled;
            final isFlashingEnabled =
                state is AudioVisualAlarmLoaded ? state.isFlashingEnabled : _isFlashingAlarmEnabled;
            final soundType =
                state is AudioVisualAlarmLoaded && state.soundType != null
                    ? _getSoundTypeName(state.soundType!)
                    : _soundTypeName;
            debugPrint("soundType::::: $soundType");
            return Stack(
              children: [
                Column(
                  children: [
                    // Báo động âm thanh
                    SwitchOption(
                      title: localizations?.sound_alarm ?? "",
                      description: localizations?.alarm_desc_sound ?? "",
                      value: isAudioEnabled,
                      onChanged: (value) {
                        setState(() {
                          _isAudioAlarmEnabled = value;
                          _isFlashingAlarmEnabled = false;
                        });
                        _updateSettings();
                      },
                    ),

                    // Báo thức bằng âm thanh và đèn nhấp nháy
                    SwitchOption(
                      title: localizations?.wake_up_alarm_sound ?? "",
                      description: localizations?.wake_up_alarm_sound_desc ?? "",
                      value: isFlashingEnabled,
                      onChanged: (value) {
                        setState(() {
                          _isFlashingAlarmEnabled = value;
                          _isAudioAlarmEnabled = false;
                        });
                        _updateSettings();
                      },
                    ),

                    // Cài đặt âm thanh báo động - chỉ hiển thị khi một trong các tùy chọn trên được bật
                    if (_isAudioAlarmEnabled || _isFlashingAlarmEnabled)
                      Padding(
                        padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 8.h),
                        child: InkWell(
                          onTap: () {
                            // Điều hướng đến màn hình cài đặt âm thanh
                            _navigateToSoundSelection();
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  localizations?.setting_alarm_sound ?? "Cài đặt âm thanh báo động",
                                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
                                ),
                                Row(
                                  children: [
                                    Text(soundType, style: TextStyle(fontSize: 14.sp, color: Colors.grey)),
                                    SizedBox(width: 8.w),
                                    Icon(Icons.arrow_forward_ios, size: 14.sp, color: Colors.grey),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // Hiển thị màn hình loading
                if (state is AudioVisualAlarmLoading)
                  Container(
                    color: Colors.black.withOpacity(0.1),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
