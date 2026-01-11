import 'dart:io';
import 'dart:math' as math;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/services/wifi_service.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/features/add_device_camera/di/bluetooth_di.dart';
import 'package:camera_app/src/features/add_device_camera/domain/entities/ble_device.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/ble_device/ble_device_bloc.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/ble_device/ble_device_event.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/ble_device/ble_device_state.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/device_setup_success_screen.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/radar_device/radar_painter.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/device_card_widget.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/widgets.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/wifi_setup/wifi_credentials_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' hide ServiceStatus;
import 'package:wifi_iot/wifi_iot.dart';

class BlEDeviceScreen extends StatelessWidget {
  const BlEDeviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BluetoothDI.provideBleDeviceBloc()..add(StartScanBleDevices()),
      child: const _BlEDeviceScreenBody(),
    );
  }
}

class _BlEDeviceScreenBody extends StatefulWidget {
  const _BlEDeviceScreenBody();

  @override
  State<_BlEDeviceScreenBody> createState() => _BlEDeviceScreenBodyState();
}

class _BlEDeviceScreenBodyState extends State<_BlEDeviceScreenBody>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  String _ssid = '';
  String _password = '';

  /// Danh sách mạng WiFi được quét (chỉ cho Android)
  List<WifiNetwork> _wifiList = [];

  /// Trạng thái đang quét WiFi
  bool _isScanning = false;

  /// SSID được chọn (cho Android)
  String? _selectedSSID;
  // Animation controllers
  late AnimationController _radarController;
  late AnimationController _deviceAppearController;
  late Animation<double> _radarRotation;
  late Animation<double> deviceScale;
  late Animation<double> deviceOpacity;

  bool _isRadarActive = true;
  bool _permissionsChecked = false;
  bool _hasScannedOnce = false; // Track if initial scan happened

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_permissionsChecked) {
      _permissionsChecked = true;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // ✅ CRITICAL: Restart scan when user returns from settings
    if (state == AppLifecycleState.resumed && mounted && Platform.isAndroid) {
      _checkPermissionsAndRestartScan(context);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initAnimations();
    _getCurrentWifiSSID();
    _scanWiFi();
    if (Platform.isAndroid) {
      // ✅ Check permissions after first frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkPermissionsAndRestartScan(context);
      });
    }
  }

  /// Lấy SSID của WiFi mà điện thoại đang kết nối
  Future<void> _getCurrentWifiSSID() async {
    final ssid = await WiFiService.getCurrentWifiSSID();

    if (ssid != null && ssid.isNotEmpty) {
      setState(() {
        _ssid = ssid;
        if (Platform.isAndroid) {
          _selectedSSID = ssid;
        }
      });
    }
  }

  /// ✅ Check services (location/bluetooth), request permissions, restart scan
  Future<void> _checkPermissionsAndRestartScan(BuildContext context) async {
    final localization = S.of(context)!;
    if (!mounted) return;

    try {
      // ✅ STEP 1: Check if Location Service is ENABLED
      bool locationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!locationServiceEnabled) {
        _showServiceDialog(
          title: localization.location_not_enabled,
          message: localization.location_service_prompt,
          isLocation: true,
          onEnable: () async {
            await Geolocator.openLocationSettings();
          },
        );
        return;
      }

      // ✅ STEP 2: Check if Bluetooth is ENABLED
      if (Platform.isAndroid) {
        try {
          final adapterState = await FlutterBluePlus.adapterState.first;
          if (adapterState != BluetoothAdapterState.on) {
            _showServiceDialog(
              title: localization.bluetooth_not_enabled,
              message: localization.bluetooth_enable_prompt,
              isLocation: false,
              onEnable: () async {
                if (Platform.isAndroid) {
                  await FlutterBluePlus.turnOn();
                }
              },
            );
            return;
          }
        } catch (e) {
          debugPrint('❌ [BLE] Error checking Bluetooth state: $e');
        }
      }

      bool bluetoothGranted = false;
      bool locationGranted = false;

      // ✅ STEP 3: Request Location Permission (CRITICAL for BLE scanning)
      var locationStatus = await Permission.location.status;
      if (!locationStatus.isGranted) {
        locationStatus = await Permission.location.request();

        if (locationStatus.isDenied) {
          _showPermissionDialog(
            title: localization.location_access_required,
            message: localization.location_access_required_2,
            isLocation: true,
          );
          return;
        } else if (locationStatus.isPermanentlyDenied) {
          _showPermissionDialog(
            title: localization.location_permission_denied,
            message: localization.location_permission_denied_message,
            isLocation: true,
            openSettings: true,
          );
          return;
        }
      }
      locationGranted = locationStatus.isGranted;

      // ✅ STEP 4: Request Bluetooth Permission (Android 12+: BLUETOOTH_SCAN)
      if (Platform.isAndroid) {
        var bluetoothScanStatus = await Permission.bluetoothScan.status;
        var bluetoothConnectStatus = await Permission.bluetoothConnect.status;

        if (!bluetoothScanStatus.isGranted || !bluetoothConnectStatus.isGranted) {
          final Map<Permission, PermissionStatus> statuses =
              await [Permission.bluetoothScan, Permission.bluetoothConnect].request();

          bluetoothScanStatus = statuses[Permission.bluetoothScan]!;
          bluetoothConnectStatus = statuses[Permission.bluetoothConnect]!;

          if (bluetoothScanStatus.isDenied || bluetoothConnectStatus.isDenied) {
            _showPermissionDialog(
              title: localization.bluetooth_required,
              message: localization.bluetooth_permission_required,
              isLocation: false,
            );
            return;
          } else if (bluetoothScanStatus.isPermanentlyDenied || bluetoothConnectStatus.isPermanentlyDenied) {
            _showPermissionDialog(
              title: localization.bluetooth_permission_denied,
              message: localization.bluetooth_permission_denied_message,
              isLocation: false,
              openSettings: true,
            );
            return;
          }
        }

        bluetoothGranted = bluetoothScanStatus.isGranted && bluetoothConnectStatus.isGranted;
      } else {
        // iOS: Bluetooth permission is handled automatically
        bluetoothGranted = true;
      }
      // ✅ STEP 5: If all permissions granted, restart scan
      if (bluetoothGranted && locationGranted) {
        final currentState = context.read<BleDeviceBloc>().state;

        // Chỉ restart scan nếu:
        // 1. Chưa scan lần nào (!_hasScannedOnce)
        // 2. Hoặc đang ở trạng thái Initial
        // 3. Hoặc đang scan nhưng list rỗng
        // KHÔNG restart nếu đã có devices (để tránh mất devices đã tìm thấy)
        final shouldRestartScan = !_hasScannedOnce ||
            currentState is BleDeviceInitial ||
            (currentState is BleDeviceScanSuccess && currentState.devices.isEmpty);

        if (shouldRestartScan) {
          _hasScannedOnce = true;

          // Reset radar
          if (!_isRadarActive) {
            setState(() {
              _isRadarActive = true;
            });
            _radarController.repeat();
          }

          // Restart scan
          context.read<BleDeviceBloc>().add(StopScanBleDevices());
          await Future.delayed(const Duration(milliseconds: 300));
          if (mounted) {
            context.read<BleDeviceBloc>().add(StartScanBleDevices());
          }
        }

        // ✅ CRITICAL: Scan WiFi after permissions are granted (for Android)
        if (Platform.isAndroid && _wifiList.isEmpty) {
          await _scanWiFi();
        }
      } else {
        debugPrint('⚠️ [BLE] Permissions not granted');
      }
    } catch (e) {
      debugPrint('❌ [BLE] Error checking permissions: $e');
    }
  }

  /// Show dialog to enable Location or Bluetooth service
  void _showServiceDialog({
    required String title,
    required String message,
    required bool isLocation,
    required Future<void> Function() onEnable,
  }) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final localization = S.of(context)!;
        return AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Row(
            children: [
              Icon(isLocation ? Icons.location_off : Icons.bluetooth_disabled, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(title, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          content: Text(message, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(localization.cancel, style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await onEnable();
                // Wait a bit then check again
                await Future.delayed(const Duration(milliseconds: 500));
                if (mounted && Platform.isAndroid) {
                  _checkPermissionsAndRestartScan(context);
                }
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.red.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                isLocation ? '${localization.turn_on} ${localization.location}' : '${localization.turn_on} Bluetooth',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Show permission dialog with option to open settings
  void _showPermissionDialog({
    required String title,
    required String message,
    required bool isLocation,

    bool openSettings = false,
  }) {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final localization = S.of(context)!;
        return AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Row(
            children: [
              Icon(openSettings ? Icons.settings : Icons.warning, color: Colors.orange, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(title, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          content: Text(message, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          actions: [
            if (!openSettings)
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(localization.cancel, style: TextStyle(color: Colors.grey)),
              ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                if (openSettings) {
                  // Open app settings
                  await openAppSettings();
                } else {
                  // Request permission again
                  await Future.delayed(const Duration(milliseconds: 300));
                  if (mounted && Platform.isAndroid) {
                    _checkPermissionsAndRestartScan(context);
                  }
                }
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.orange.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                openSettings ? '${localization.open} ${localization.setting}' : localization.retry,
                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _radarController.dispose();
    _deviceAppearController.dispose();
    super.dispose();
  }

  Future<void> _scanWiFi() async {
    // 🚫 iOS không hỗ trợ quét WiFi, người dùng phải nhập tay
    if (!Platform.isAndroid) return;

    setState(() => _isScanning = true);

    // 📍 Yêu cầu quyền truy cập vị trí (cần thiết để quét WiFi)
    final status = await Permission.location.request();
    if (!status.isGranted) {
      setState(() => _isScanning = false);
      return;
    }
    try {
      // 🔍 Thực hiện quét WiFi
      final wifiList = await WiFiForIoTPlugin.loadWifiList();

      // 📶 Sắp xếp theo cường độ sóng (từ mạnh nhất)
      wifiList.sort((a, b) => (b.level ?? -100).compareTo(a.level ?? -100));

      final distinctWifiList = <String, WifiNetwork>{};

      for (final wifi in wifiList) {
        if (wifi.ssid != null && wifi.ssid!.isNotEmpty) {
          distinctWifiList[wifi.ssid!] = wifi; // giữ lại SSID duy nhất
        }
      }

      setState(() {
        _wifiList = distinctWifiList.values.toList();
        _isScanning = false;
      });
    } catch (e) {
      setState(() => _isScanning = false);
      // debugPrint('❌ Lỗi quét WiFi: $e');
    }
  }

  void _initAnimations() {
    // Radar animation - made smoother with longer duration
    _radarController = AnimationController(
      duration: const Duration(seconds: 3), // Increased duration for smoother animation
      vsync: this,
    );
    _radarRotation = Tween<double>(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(
        parent: _radarController,
        curve: Curves.linear, // Linear curve for consistent speed
      ),
    );

    // Device appearance animation
    _deviceAppearController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    deviceScale = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _deviceAppearController, curve: Curves.elasticOut));
    deviceOpacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _deviceAppearController, curve: Curves.easeIn));

    _radarController.repeat();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text(
          localizations?.bluetooth_device ?? 'Thêm thiết bị',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: BlocConsumer<BleDeviceBloc, BleDeviceState>(
        listener: (context, state) async {
          if (state is BleDeviceConnectSuccess) {
            // Handled in builder
          } else if (state is BleDeviceConnectFailure) {
            // Dùng error_handler.dart để dịch lỗi từ errorCode
            final rawMessage = state.errorCode != null
                ? 'ble_error_${state.errorCode}'
                : state.message;
            debugPrint("rawMessage $rawMessage");
            final message = mapErrorToDisplayMessage(context, rawMessage) ?? '';
            _showResultDialog(
              context,
              localizations?.connect_failed ?? "Kết nối thất bại",
              message,
              false,
            );
          } else if (state is BleDeviceScanSuccess && state.devices.isNotEmpty) {
            // Stop radar when devices are found
            if (_isRadarActive) {
              setState(() {
                _isRadarActive = false;
              });
              _radarController.stop();
              _deviceAppearController.forward();
            }
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              // Status section with improved layout
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status indicator
                    Container(
                      margin: EdgeInsets.only(top: 2.h),
                      width: 8.w,
                      height: 8.h,
                      decoration: BoxDecoration(color: _getStatusColor(state), shape: BoxShape.circle),
                    ),
                    SizedBox(width: 12.w),
                    // Status text with proper wrapping
                    Expanded(
                      child: Text(
                        _getStatusText(state, context),
                        style: TextStyle(
                          color: const Color(0xFFE85A2B),
                          fontSize: 14.sp,
                          height: 1.4, // Line height for better readability
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // Main content area
              Expanded(child: _buildMainContent(context, state)),
            ],
          );
        },
      ),
    );
  }

  Color _getStatusColor(BleDeviceState state) {
    if (state is BleDeviceScanning || _isRadarActive) {
      return const Color(0xFFE85A2B);
    } else if (state is BleDeviceScanSuccess && state.devices.isNotEmpty) {
      return Colors.green;
    } else if (state is BleDeviceConnecting) {
      return Colors.orange;
    }
    return const Color(0xFFE85A2B);
  }

  String _getStatusText(BleDeviceState state, BuildContext context) {
    final localizations = S.of(context);
    if (state is BleDeviceScanning || _isRadarActive) {
      return localizations!.search_nearby_device;
    } else if (state is BleDeviceScanSuccess && state.devices.isNotEmpty) {
      return '${localizations!.founded} ${state.devices.length} ${localizations.device}';
    } else if (state is BleDeviceConnecting) {
      return localizations!.connect_device;
    }
    return localizations!.search_nearby_device;
  }

  Widget _buildMainContent(BuildContext context, BleDeviceState state) {
    if (state is BleDeviceScanning || (state is BleDeviceScanSuccess && state.devices.isEmpty)) {
      return Center(child: RadarWidget());
    } else if (state is BleDeviceScanSuccess && state.devices.isNotEmpty) {
      return _buildDeviceList(context, state.devices);
    } else if (state is BleDeviceConnecting) {
      return Stack(
        children: [
          _buildDeviceList(context, [state.device]),
          _buildLoadingOverlay(context),
        ],
      );
    } else if (state is BleDeviceConnectSuccess) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;

        try {
          final result = state.result;

          // ignore: use_build_context_synchronously
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder:
                  (context) => DeviceSetupSuccessScreen(
                    deviceId: result['deviceId']?.toString() ?? '',
                    deviceName: result['deviceName']?.toString() ?? 'Unknown Device',
                    iconUrl: result['iconUrl']?.toString() ?? '',
                  ),
            ),
          );
        } catch (e) {
          Future.delayed(const Duration(milliseconds: 500), () {
            Navigator.pushNamedAndRemoveUntil(context, '/bottomNavigation', (route) => false);
          });
        }
      });
      return _buildDeviceList(context, []);
    } else if (state is BleDeviceScanFailure) {
      return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
    }
    return Center(child: RadarWidget());
  }

  Widget _buildDeviceList(BuildContext context, List devices) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      itemCount: devices.length,
      itemBuilder: (context, index) {
        final device = devices[index];
        return Container(
          margin: EdgeInsets.only(bottom: 16.h),
          child: DeviceCardWidget(device: device, connectToDevice: (d) => _onConnectToDevice(context, d)),
        );
      },
    );
  }

  void _onConnectToDevice(BuildContext context, BleDevice device) async {
    final ssidController = TextEditingController(text: _ssid);
    final localization = S.of(context)!;
    if (Platform.isAndroid) {
      // ✅ If WiFi list is empty, scan again before showing error
      if (_wifiList.isEmpty) {
        await _scanWiFi();
        // If still empty after scan, show error
        if (_wifiList.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localization.wifi_empty)));
          return;
        }
      }
    }
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return WiFiCredentialsDialog(
            initialSsid: _ssid,
            initialPassword: _password,
            externalSsidController: ssidController,
            onCredentialsSubmitted: (ssid, password) {
              setState(() {
                _ssid = ssid;
                _password = password;
              });

              final params = {
                'uuid': device.uuid,
                'mac': device.mac,
                'productId': device.productId,
                'deviceType': device.deviceType,
                'configType': device.configType,
                'address': device.address,
                'flag': device.flag,  // Thêm flag
                'ssid': _ssid,
                'password': _password,
              };

              debugPrint("🔗 Connecting device: $params");

              // Sử dụng context từ widget chính, không phải dialogContext
              if (mounted) {
                context.read<BleDeviceBloc>().add(ConnectToBleDevice(device, params));
              }
            },
            childAndroidWifi: StatefulBuilder(
              builder: (context, setInnerState) {
                return WiFiDropdownWidget(
                  wifiList: _wifiList,
                  isScanning: _isScanning,
                  selectedSSID: _selectedSSID,
                  colourText: Colors.white,
                  onChanged: (ssid) {
                    setInnerState(() {
                      _selectedSSID = ssid;
                      ssidController.text = ssid ?? '';
                    });
                  },
                  onRefresh: _scanWiFi,
                );
              },
            ),
          );
        },
      );
    } catch (e) {
      debugPrint("DEBUG: Error in _onConnectToDevice: $e"); // Debug log
    }
  }

  Widget _buildLoadingOverlay(BuildContext context) {
    final localizations = S.of(context);
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(color: const Color(0xFF2A2A2A), borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40.w,
                height: 40.w,
                child: const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE85A2B)),
                  strokeWidth: 3,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                localizations!.connect_device,
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8.h),
              Text(localizations.waiting_for_device, style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  void _showResultDialog(BuildContext context, String title, String message, bool isSuccess) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final localizations = S.of(context);
        return AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess ? Colors.green : Colors.red,
                size: 24.w,
              ),
              SizedBox(width: 8.w),
              Text(title, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(message, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                backgroundColor: isSuccess ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                isSuccess ? localizations!.complete_title : localizations!.try_again,
                style: TextStyle(color: isSuccess ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}
