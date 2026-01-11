import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/services/wifi_service.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_bloc.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_event.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_state.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/widgets.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_iot/wifi_iot.dart';

class WiFiConnectionScreen extends StatefulWidget {
  const WiFiConnectionScreen({super.key});

  @override
  State<WiFiConnectionScreen> createState() => _WiFiConnectionScreenState();
}

class _WiFiConnectionScreenState extends State<WiFiConnectionScreen> {
  List<WifiNetwork> _wifiList = [];
  bool _isScanning = false;
  String? _selectedSSID;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _ssidController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Automatically get current WiFi SSID
    _getCurrentWifiSSID();
    _passwordController.text = "matkhaulagi.1";
    if (Platform.isAndroid) {
      Future.delayed(const Duration(milliseconds: 500), _scanWiFi);
    }
  }

  Future<void> _scanWiFi() async {
    if (!Platform.isAndroid) return;

    setState(() => _isScanning = true);

    final status = await Permission.location.request();
    if (!status.isGranted) {
      setState(() => _isScanning = false);
      return;
    }
    try {
      final wifiList = await WiFiForIoTPlugin.loadWifiList();
      wifiList.sort((a, b) => (b.level ?? -100).compareTo(a.level ?? -100));

      final distinctWifiList = <String, WifiNetwork>{};

      for (final wifi in wifiList) {
        if (wifi.ssid != null && wifi.ssid!.isNotEmpty) {
          distinctWifiList[wifi.ssid!] = wifi;
        }
      }

      setState(() {
        _wifiList = distinctWifiList.values.toList();
        _isScanning = false;
      });
    } catch (e) {
      setState(() => _isScanning = false);
    }
  }

  /// Lấy SSID của WiFi mà điện thoại đang kết nối
  Future<void> _getCurrentWifiSSID() async {
    final ssid = await WiFiService.getCurrentWifiSSID();

    if (ssid != null && ssid.isNotEmpty) {
      setState(() {
        _ssidController.text = ssid;
        if (Platform.isAndroid) {
          _selectedSSID = ssid;
        }
      });
    }
  }

  Widget _buildWiFiDropdown() {
    final localizations = S.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.android_select_from_scan,
          style: TextStyle(fontSize: 14.sp, color: Colors.grey[600], fontStyle: FontStyle.italic),
        ),
        SizedBox(height: 8.h),
        WiFiDropdownWidget(
          wifiList: _wifiList,
          isScanning: _isScanning,
          selectedSSID: _selectedSSID,
          colourText: Colors.black,
          onChanged: (value) {
            setState(() {
              _selectedSSID = value;
            });
          },
          onRefresh: _scanWiFi,
        ),
      ],
    );
  }

  void _startDeviceConfigurationFlow() {
    final ssid = Platform.isIOS ? _ssidController.text : _selectedSSID;
    final password = _passwordController.text;

    if (_isInputValid(ssid, password)) {
      _saveWiFiCredentials(ssid!, password);
      _executeConfigurationSteps();
    }
  }

  bool _isInputValid(String? ssid, String password) {
    final localizations = S.of(context)!;
    if (ssid == null || ssid.isEmpty) {
      _showErrorMessage(Platform.isIOS ? localizations.wifi_ssid_prompt_ios : localizations.wifi_ssid_prompt_android);
      return false;
    }

    if (password.isEmpty) {
      _showErrorMessage(localizations.wifi_password_required);
      return false;
    }

    return true;
  }

  void _saveWiFiCredentials(String ssid, String password) {
    final bloc = context.read<DeviceAdditionFlowBloc>();
    bloc.lastSsid = ssid;
    bloc.lastPassword = password;
  }

  void _executeConfigurationSteps() {
    final tuyaBloc = context.read<TuyaCameraBloc>();
    tuyaBloc.add(const GetCurrentHomeIdEvent());
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  // ===================================================================
  // 🎨 XÂY DỰNG GIAO DIỆN NGƯỜI DÙNG
  // ===================================================================
  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;

    return Scaffold(
      // 📱 App Bar
      appBar: CustomAppBar(
        onBackPressed: () => Navigator.pop(context),
        title: localizations.device_network_config,
      ),

      // 📱 Nội dung chính
      body: MultiBlocListener(
        listeners: [
          // Listener cho DeviceAdditionFlowBloc
          BlocListener<DeviceAdditionFlowBloc, DeviceAdditionFlowState>(
            listener: (context, state) {
              if (state is ConfigureWifiDeviceSuccess) {
                // Check if widget is still mounted and on current screen
                final currentRoute = ModalRoute.of(context);
                final isStillOnThisScreen = currentRoute?.isCurrent ?? false;

                if (!isStillOnThisScreen) {
                  return;
                }

                // Use pushReplacementNamed to remove this screen from stack
                // This prevents the listener from triggering again
                Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.qrCodeNetWorkAddDevice,
                  arguments: {'base64Qr': state.base64Qr},
                );
              }
            },
          ),
          // Listener cho TuyaCameraBloc
          BlocListener<TuyaCameraBloc, TuyaCameraState>(
            listener: (context, state) {
              if (state is CurrentHomeIdLoaded) {
                _onHomeIdReceived(state.homeId);
              }
            },
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 📋 Banner thông tin hướng dẫn
                const InfoBannerWidget(),
                SizedBox(height: 30.h),
                // 📡 BƯỚC 1: Nhập thông tin WiFi
                _buildWiFiInputSection(localizations),
                SizedBox(height: 16.h),

                // 🔑 Nhập mật khẩu WiFi
                _buildPasswordInputSection(localizations),
                const SizedBox(height: 20),

                // 🚀 BƯỚC 2: Nút tiếp tục
                _buildContinueButton(localizations),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Xử lý khi nhận được homeId từ TuyaCameraBloc
  void _onHomeIdReceived(int homeId) {
    // BƯỚC 2: Lấy token pairing
    final bloc = context.read<DeviceAdditionFlowBloc>();
    bloc.add(GetTokened(homeId));
  }

  /// Xây dựng phần nhập thông tin WiFi
  Widget _buildWiFiInputSection(S localizations) {
    if (Platform.isIOS) {
      return _buildManualSSIDInput(localizations);
    }

    return _buildWiFiDropdown(); // dùng dropdown cho Android
  }

  /// Input thủ công SSID cho iOS
  Widget _buildManualSSIDInput(S localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8.h),
        CustomTextFormField(
          label: localizations.wifi_ssid ?? "Tên WiFi (SSID)",
          controller: _ssidController,
          color: AppTheme.getTextColor(context),
          onSaved: (_) => setState(() {}),
        ),
      ],
    );
  }

  /// Xây dựng phần nhập mật khẩu
  Widget _buildPasswordInputSection(S localizations) {
    return CustomTextFormField(
      label: localizations.wifi_password ?? "Mật khẩu WiFi",
      isPassword: true,
      controller: _passwordController,
      onSaved: (_) => setState(() {}),
      color: AppTheme.lightTextSecondaryColor,
    );
  }

  Widget _buildContinueButton(S localizations) {
    return BlocBuilder<DeviceAdditionFlowBloc, DeviceAdditionFlowState>(
      builder: (context, deviceState) {
        return BlocBuilder<TuyaCameraBloc, TuyaCameraState>(
          builder: (context, tuyaState) {
            // Hiển thị loading khi đang xử lý
            final isLoading =
                deviceState is GetTokenLoading ||
                deviceState is ConfigureWifiDeviceLoading ||
                tuyaState is GettingCurrentHomeId;

            return CustomBottom(
              title: isLoading ? localizations.progress ?? "Đang xử lý..." : (localizations.cont ?? "Tiếp tục"),
              onPressed: isLoading ? null : _startDeviceConfigurationFlow,
              type: CustomButtonType.gradient,
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _ssidController.dispose();
    super.dispose();
  }
}
