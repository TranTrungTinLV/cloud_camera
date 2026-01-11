import 'dart:async';
import 'dart:convert';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_bloc.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_event.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_state.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/device_setup_success_screen.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/widgets.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SetupCompleteScreen extends StatefulWidget {
  const SetupCompleteScreen({super.key});

  @override
  State<SetupCompleteScreen> createState() => _SetupCompleteScreenState();
}

class _SetupCompleteScreenState extends State<SetupCompleteScreen> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _progressController;
  Timer? _autoNavigateTimer;

  // Device pairing bloc để lắng nghe kết quả pairing
  DevicePairingBloc? _devicePairingBloc;
  StreamSubscription? _pairingSubscription;

  // Event Channel để listen pairing result từ native
  static const EventChannel _pairingEventChannel = EventChannel('tuya_pairing_events');
  static const EventChannel _qrStatusChannel = EventChannel('qr_device_pairing_status');

  StreamSubscription? _nativePairingSubscription;
  StreamSubscription? _qrStatusSubscription;
  List<SetupStep> _buildSteps(S localizations) {
    return [
      SetupStep(icon: Icons.phone_android, label: localizations.device_setup, duration: 1),
      SetupStep(icon: Icons.wifi, label: localizations.wifi_connecting, duration: 1),
      SetupStep(icon: Icons.check_circle_outline, label: localizations.connect_success, duration: 1),
    ];
  }

  // Device addition flow parameters
  String? _deviceId;
  String? _deviceName;
  String? _iconUrl;
  // State variables
  int _currentStep = 0;
  int _remainingSeconds = 180; // 3 phút = 180 giây để đợi pairing
  String _statusMessage = '';
  bool _isCompleted = false;
  bool _hasError = false;
  bool _isPairingInProgress = false; // Flag để track pairing process

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _rotationController = AnimationController(duration: const Duration(seconds: 2), vsync: this);

    // Progress controller sẽ được set duration khi bắt đầu pairing (3 phút)
    _progressController = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _getArguments();
  }

  void _getArguments() {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      final isFromBeepConfirmation = args['fromBeepConfirmation'] as bool? ?? false;

      if (isFromBeepConfirmation) {
        // ✅ LUỒNG MỚI: Từ QR screen bấm "Nghe thấy tiếng Bíp"
        final qrData = args['qrData'] as String?;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _startListeningForPairing(qrData);
        });
      } else {
        // ✅ LUỒNG CŨ: Đã có thông tin device từ pairing success
        _deviceId = args['deviceId'] as String?;
        _deviceName = args['deviceName'] as String?;
        _iconUrl = args['iconUrl'] as String? ?? '';

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showCompletionAnimation();
        });
      }
    } else {
      // ❌ Không có arguments - show error
      final localizations = S.of(context)!;
      _handleError(localizations.missing_device_info);
    }
  }

  /// ✅ BẮT ĐẦU LẮNG NGHE PAIRING PROCESS
  void _startListeningForPairing([String? qrData]) {
    // Khởi tạo DevicePairingBloc nếu chưa có
    _devicePairingBloc ??= sl<DevicePairingBloc>();

    // Nếu có QR data, process lại để start pairing
    if (qrData != null) {
      _devicePairingBloc!.add(ProcessQrDataEvent(rawQrData: qrData));
    }

    // Lắng nghe các trạng thái từ pairing bloc
    _pairingSubscription = _devicePairingBloc!.stream.listen((state) {
      if (mounted) {
        _handlePairingState(state);
      }
    });

    // ✅ THÊM: Lắng nghe pairing result từ native EventChannel
    _startListeningNativePairingResult();
    _startListeningQrStatus();
    // Bắt đầu rotation animation liên tục
    _rotationController.repeat();

    // Bắt đầu progress animation theo thời gian countdown (3 phút)
    _progressController.duration = const Duration(minutes: 3);
    _progressController.forward();

    // Set status ban đầu và bắt đầu countdown
    final localizations = S.of(context)!;
    setState(() {
      _statusMessage = localizations.waiting_device_connect;
      _isPairingInProgress = true;
    });

    // Bắt đầu countdown 3 phút
    _startCountdown();
  }

  /// ✅ LẮNG NGHE PAIRING RESULT TỪ NATIVE EVENT CHANNEL
  void _startListeningNativePairingResult() {
    _nativePairingSubscription = _pairingEventChannel.receiveBroadcastStream().listen(
      (data) {
        if (mounted) {
          _handleNativePairingResult(data);
        }
      },
      onError: (error) {},
      cancelOnError: false,
    );
  }

  void _startListeningQrStatus() {
    _qrStatusSubscription = _qrStatusChannel.receiveBroadcastStream().listen(
      (data) {
        if (mounted) {
          _handleQrStatusEvent(data);
        }
      },
      onError: (error) {
        // In case of stream-level error, mark as failure but keep UI consistent
        final localizations = S.of(context)!;
        _handleError(localizations.unknown_connection_error);
      },
      cancelOnError: false,
    );
  }

  void _handleQrStatusEvent(dynamic event) {
    if (event is! Map) return;

    final status = event["status"];
    if (status == "success") {
      // Native reports success; we update status and stop waiting, but
      // actual navigation is still handled by BLoC/native detailed result.
      final localizations = S.of(context)!;
      setState(() {
        _statusMessage = localizations.connect_success;
        _isCompleted = true;
        _isPairingInProgress = false;
        _hasError = false;
      });
      _stopAnimationsAndTimer();
    } else if (status == "error") {
      final rawMsg = event["message"] as String? ?? "";
      debugPrint("rawMsg ::::: $rawMsg");

      String errorMsg = "";
      String code = "";

      try {
        final decoded = json.decode(rawMsg); // 👈 Decode JSON string thành map
        code = decoded["errorCode"]?.toString() ?? "";
        errorMsg = ""; // 👈 LẤY TRỰC TIẾP errorMessage
      } catch (_) {
        errorMsg = rawMsg; // fallback
      }

      setState(() {
        _hasError = true;
        _isPairingInProgress = false;
        _statusMessage = '❌ $errorMsg';
      });

      _stopAnimationsAndTimer();
    }
  }

  /// Xử lý kết quả pairing từ native
  void _handleNativePairingResult(dynamic data) {
    if (data is Map<String, dynamic>) {
      final result = Map<String, dynamic>.from(data);

      if (result['success'] == true) {
        final deviceId = result['deviceId'] as String? ?? '';
        final deviceName = result['deviceName'] as String? ?? 'Camera Device';
        final iconUrl = result['iconUrl'] as String? ?? '';

        setState(() {
          _deviceId = deviceId;
          _deviceName = deviceName;
          _iconUrl = iconUrl;
          _isCompleted = true;
          _isPairingInProgress = false;
          _statusMessage = 'connected...';
        });

        _rotationController.stop();
        _progressController.stop();
        _autoNavigateTimer?.cancel();

        // Hiển thị animation hoàn thành và navigate
        _showSuccessAnimation();
      } else {
        final localizations = S.of(context)!;
        final errorMessage = result['error']['message'] as String? ?? localizations.unknown_connection_error;
        setState(() {
          _isPairingInProgress = false;
        });
        _rotationController.stop();
        _progressController.stop();
        _handleError('$errorMessage (${localizations.from_native})');
      }
    }
  }

  /// Xử lý các trạng thái pairing
  void _handlePairingState(DevicePairingState state) {
    final localizations = S.of(context)!;

    if (state is DevicePairingSuccess) {
      setState(() {
        _deviceId = state.deviceId;
        _deviceName = state.deviceName;
        _iconUrl = state.iconUrl;
        _isCompleted = true;
        _isPairingInProgress = false;
        _statusMessage = localizations.device_connected_success_bloc;
      });

      _rotationController.stop();
      _progressController.stop(); // Dừng progress animation
      _autoNavigateTimer?.cancel(); // Dừng countdown

      // Hiển thị animation hoàn thành và navigate ngay
      _showSuccessAnimation();
    } else if (state is DevicePairingFailure) {
      // ❌ Pairing thất bại từ BLOC
      setState(() {
        _isPairingInProgress = false;
      });
      _rotationController.stop();
      _progressController.stop(); // Dừng progress animation
      _handleError('${state.errorMessage} (${localizations.from_native})');
    } else if (state is DevicePairingInProgress) {
      // 🔄 Pairing đang tiến hành - cập nhật status
      setState(() {
        _isPairingInProgress = true;
        _statusMessage = localizations.connecting_device_status;
      });
    } else if (state is QrDataProcessed) {
      // 📱 QR đã được xử lý, bắt đầu pairing
      setState(() {
        _statusMessage = localizations.qr_scanned_start_connecting;
      });
    }
  }

  /// Bắt đầu countdown 3 phút
  void _startCountdown() {
    _autoNavigateTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0 && _isPairingInProgress) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        if (_isPairingInProgress) {
          // Timeout - chưa pairing thành công sau 3 phút
          _handleTimeout();
        }
      }
    });
  }

  /// Xử lý timeout sau 3 phút
  void _handleTimeout() {
    final localizations = S.of(context)!;
    setState(() {
      _isPairingInProgress = false;
      _hasError = true;
      _statusMessage = localizations.timeout_connection_3min;
    });
    _rotationController.stop();
    _progressController.stop(); // Dừng progress animation khi timeout
  }

  /// Hiển thị animation thành công và navigate
  void _showSuccessAnimation() {
    // Hiển thị các bước hoàn thành nhanh
    _animateStepsSuccess();

    // Navigate sau 2 giây
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _navigateToAddDeviceList();
      }
    });
  }

  /// Animation steps khi thành công (nhanh hơn)
  void _animateStepsSuccess() {
    final localizations = S.of(context)!;

    setState(() {
      _currentStep = 0;
      _statusMessage = localizations.device_setup;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _currentStep = 1;
          _statusMessage = localizations.wifi_connecting;
        });
      }
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _currentStep = 2;
          _statusMessage = localizations.connect_success;
        });
      }
    });
  }

  /// ✅ HIỂN THỊ ANIMATION HOÀN THÀNH VÀ AUTO NAVIGATE
  void _showCompletionAnimation() {
    // Bắt đầu animations cho luồng cũ (animation nhanh)
    _rotationController.repeat();

    // Luồng cũ: progress animation nhanh theo steps (khoảng 2-3 giây)
    _progressController.duration = const Duration(seconds: 3);
    _progressController.forward();

    // Hiển thị các bước hoàn thành
    _animateSteps();
  }

  void _animateSteps() {
    final localizations = S.of(context)!;

    // Step 1: Kết nối thiết bị
    setState(() {
      _currentStep = 0;
      _statusMessage = localizations.device_setup;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _currentStep = 1;
          _statusMessage = localizations.wifi_connecting;
        });
      }
    });

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() {
          _currentStep = 2;
          _statusMessage = localizations.connect_success;
          _isCompleted = true;
        });
        _rotationController.stop();

        // Navigate to device rename screen after animation completes
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            _navigateToAddDeviceList();
          }
        });
      }
    });
  }

  void _navigateToAddDeviceList() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder:
              (context) => DeviceSetupSuccessScreen(
                deviceId: _deviceId ?? '',
                deviceName: _deviceName ?? 'Unknown Device',
                iconUrl: _iconUrl ?? '',
              ),
        ),
      );
    }
  }

  void _handleError(String error) {
    setState(() {
      _hasError = true;
      _statusMessage = '❌ $error';
    });
    _stopAnimationsAndTimer();
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   if (mounted) {
    //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ $error'), backgroundColor: Colors.red));
    //   }
    // });
  }

  void _stopAnimationsAndTimer() {
    _autoNavigateTimer?.cancel();
    _rotationController.stop();
    _progressController.stop(); // Dừng cả progress animation
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    final steps = _buildSteps(localizations);
    return Scaffold(
      appBar: CustomAppBar(
        onBackPressed: () => Navigator.pop(context),
        title: _isCompleted ? localizations.complete_eatablish : localizations.eatablish,
      ),
      body: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          children: [
            SizedBox(height: 60.h),

            // Animation hoàn thành
            SetupCompleteAnimation(
              progressController: _progressController,
              rotationController: _rotationController,
              isCompleted: _isCompleted,
              hasError: _hasError,
            ),

            SizedBox(height: 40.h),

            // Status message
            StatusMessageWidget(message: _statusMessage, isCompleted: _isCompleted, hasError: _hasError),

            SizedBox(height: 20.h),

            // Countdown timer (chỉ hiển thị khi đang pairing)
            if (_isPairingInProgress) _buildCountdownWidget(),

            SizedBox(height: 40.h),

            // Progress steps
            SetupStepIndicator(steps: steps, currentStep: _currentStep, hasError: _hasError),

            const Spacer(),

            // // Manual navigation button
            // CustomBottom(
            //   title: _isCompleted ? "Tiếp tục ngay" : "Đang xử lý...",
            //   onPressed: _isCompleted ? _navigateToAddDeviceList : null,
            //   type: CustomButtonType.gradient,
            // ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _progressController.dispose();
    _autoNavigateTimer?.cancel();
    _pairingSubscription?.cancel();
    _qrStatusSubscription?.cancel(); // Cancel QR status subscription
    _nativePairingSubscription?.cancel(); // Cancel native pairing subscription
    _devicePairingBloc?.close();
    super.dispose();
  }

  /// Widget hiển thị countdown timer
  Widget _buildCountdownWidget() {
    final localizations = S.of(context)!;
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeString = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    // Tính % progress cho progress animation (180s = 100%, remainingSeconds = %)
    final progressPercent = ((180 - _remainingSeconds) / 180 * 100).toInt();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer, color: Colors.blue.shade600, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                '${localizations.waiting_time_label}$timeString',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500, color: Colors.blue.shade700),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            '${localizations.progress_label}$progressPercent%',
            style: TextStyle(fontSize: 12.sp, color: Colors.blue.shade600),
          ),
        ],
      ),
    );
  }
}
