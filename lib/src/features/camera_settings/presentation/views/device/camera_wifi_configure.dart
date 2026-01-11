/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/camera/presentation/views/device/wifi_signal_strength_screen.dart
///
/// ✅ Mục đích:
/// Màn hình kiểm tra cường độ tín hiệu WiFi với giao diện hiện đại
/// Hiển thị thông tin chi tiết về kết nối WiFi và cường độ tín hiệu
///
/// ✅ Tính năng:
/// - Hiển thị cường độ tín hiệu WiFi realtime
/// - Danh sách các mạng WiFi khả dụng
/// - Thông tin chi tiết về kết nối hiện tại
/// - Tự động refresh và scan mạng
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:math';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WiFiSignalStrengthScreen extends StatefulWidget {
  const WiFiSignalStrengthScreen({super.key});

  @override
  State<WiFiSignalStrengthScreen> createState() => _WiFiSignalStrengthScreenState();
}

class _WiFiSignalStrengthScreenState extends State<WiFiSignalStrengthScreen> with TickerProviderStateMixin {
  // Animation controllers
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;
  bool _hasInitialized = false; // Flag để tránh load nhiều lần
  // Timer for signal updates
  Timer? _signalTimer;

  // Current WiFi status
  int _currentSignalStrength = -45; // dBm
  String _connectedSSID = "Unknown";
  final String _frequency = "2.4 GHz";
  final String _ipAddress = "192.168.1.100";
  bool _isLoadingSignal = false;
  String? deviceId;
  late TuyaCameraEntity device;
  // Available networks list

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ Chỉ load data 1 lần khi lần đầu vào màn hình
    if (!_hasInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        device = args['device'];
        deviceId = device.devId;
        _hasInitialized = true;
        // ✅ Load data ngay khi có deviceId
        _fetchWifiSignalStrength();
      }
    }
  }

  void _fetchWifiSignalStrength() {
    context.read<TuyaCameraBloc>().add(GetWifiSignalStrengthEvent(deviceId: deviceId ?? ""));
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(duration: const Duration(seconds: 2), vsync: this)..repeat(reverse: true);

    _waveController = AnimationController(duration: const Duration(seconds: 3), vsync: this)..repeat();

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _waveAnimation = Tween<double>(begin: 0.0, end: 2 * pi).animate(_waveController);
  }

  Color _getSignalColor() {
    if (_currentSignalStrength >= -30) return Colors.green;
    if (_currentSignalStrength >= -50) return Colors.lightGreen;
    if (_currentSignalStrength >= -60) return Colors.orange;
    if (_currentSignalStrength >= -70) return Colors.deepOrange;
    return Colors.red;
  }

  int _getSignalBars() {
    if (_currentSignalStrength >= -30) return 5;
    if (_currentSignalStrength >= -50) return 4;
    if (_currentSignalStrength >= -60) return 3;
    if (_currentSignalStrength >= -70) return 2;
    return 1;
  }

  Widget _buildSignalStrengthIndicator() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 200.w,
            height: 200.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [_getSignalColor().withOpacity(0.3), _getSignalColor().withOpacity(0.1), Colors.transparent],
              ),
            ),
            child: Center(
              child:
                  _isLoadingSignal
                      ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: _getSignalColor()),
                          SizedBox(height: 12.h),
                          Text(
                            S.of(context)!.loading_data,
                            style: TextStyle(fontSize: 16.sp, color: _getSignalColor()),
                          ),
                        ],
                      )
                      : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.wifi, size: 60.sp, color: _getSignalColor()),
                          SizedBox(height: 12.h),
                          Text(
                            '$_currentSignalStrength dBm',
                            style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold, color: _getSignalColor()),
                          ),
                          SizedBox(height: 4.h),
                          // Text(_getSignalQuality(), style: TextStyle(fontSize: 16.sp, color: _getSignalColor())),
                        ],
                      ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSignalBars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 2.w),
          width: 8.w,
          height: 20.h + (index * 8.h),
          decoration: BoxDecoration(
            color: index < _getSignalBars() ? _getSignalColor() : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(2.r),
          ),
        );
      }),
    );
  }

  Widget _buildConnectionInfo(S? localizations) {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                localizations?.current_connection_info ?? "",
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildInfoRow(localizations?.network_name ?? "Tên mạng", _connectedSSID, Icons.wifi),
          _buildInfoRow(localizations?.network_frequency ?? "Tần số", _frequency, Icons.radio),
          _buildInfoRow(localizations?.ip_address ?? "Địa chỉ IP", _ipAddress, Icons.location_on),
          _buildInfoRow(
            localizations?.network_signal_strength ?? "Cường độ",
            '$_currentSignalStrength dBm ',
            Icons.signal_wifi_4_bar,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, size: 20.sp, color: Colors.grey.shade600),
          SizedBox(width: 12.w),
          SizedBox(width: 100.w, child: Text(label, style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  /// Cập nhật cường độ tín hiệu từ bloc
  void _updateSignalFromBloc(String signalStrength) {
    try {
      // Parse signal strength từ bloc (có thể là String)
      int parsedSignal = int.tryParse(signalStrength.replaceAll(RegExp(r'[^-\d]'), '')) ?? _currentSignalStrength;
      setState(() {
        _currentSignalStrength = parsedSignal;
        _isLoadingSignal = false;
      });
    } catch (e) {
      // Nếu parse lỗi, giữ nguyên giá trị hiện tại
      setState(() {
        _isLoadingSignal = false;
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _signalTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.getBackgroundColor(context),

        elevation: 0,
        title: Text(localizations?.check_signal_strength ?? "", style: Theme.of(context).textTheme.headlineMedium),
        iconTheme: IconThemeData(color: AppTheme.getPrimaryColor(context)),
        centerTitle: true,
      ),
      body: BlocConsumer<TuyaCameraBloc, TuyaCameraState>(
        listener: (context, state) {
          if (state is WifiSignalStrengthLoaded) {
            _connectedSSID = (state.ssid?.isNotEmpty == true) ? state.ssid! : "Unknown";
            _updateSignalFromBloc(state.signalStrength);
          } else if (state is WifiSignalStrengthError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
          } else if (state is TuyaCameraLoading) {
            setState(() {
              _isLoadingSignal = true;
            });
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 20.h),
                _buildSignalStrengthIndicator(),
                SizedBox(height: 16.h),
                _buildSignalBars(),
                _buildConnectionInfo(localizations),
                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }
}

class WiFiNetwork {
  final String ssid;
  int signalStrength;
  final bool isConnected;
  final String security;
  final String frequency;

  WiFiNetwork(this.ssid, this.signalStrength, this.isConnected, this.security, this.frequency);
}
