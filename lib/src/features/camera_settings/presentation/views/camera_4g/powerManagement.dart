import 'dart:ui';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

class CameraPowerManagementScreen extends StatefulWidget {
  const CameraPowerManagementScreen({super.key});

  @override
  _CameraPowerManagementScreenState createState() => _CameraPowerManagementScreenState();
}

class _CameraPowerManagementScreenState extends State<CameraPowerManagementScreen> with SingleTickerProviderStateMixin {
  static const int _dpDelayMs = 600;

  // Device
  String? deviceId;
  late TuyaCameraEntity device;

  // DP codes
  static const String dpWirelessElectricity = '145'; //Điện lượng
  static const String dpWirelessPowermode = '146'; //Cung cấp điện
  static const String dpWirelessLowpower = '147'; //Cảnh báo pin yếu
  static const String dpWirelessAwake = '149'; //Trạng thái thiết bị

  // Server states (nullable -> chưa load)
  double? wirelessElectricity; // 0..100
  int? wirelessPowermode; // 0 = Pin, 1 = AC
  double? wirelessLowpower; // 10..50
  bool? wirelessAwake; // true/false

  // UI/flow
  String? _currentDpCode;
  bool _isLoading = false;
  bool _isProcessingAction = false;
  bool _hasInitialized = false;

  // Animation controller for glowing effect
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _glowAnimation = CurvedAnimation(parent: _glowController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        device = args['device'];
        deviceId = device.devId;
        _hasInitialized = true;
        _loadPowerData();
      }
    }
  }

  void _loadPowerData() {
    if (deviceId == null) return;
    setState(() {
      _isLoading = true;
    });
    _getDpValue(dpWirelessElectricity);
  }

  void _getDpValue(String dpCode) {
    if (deviceId == null) return;
    _currentDpCode = dpCode;
    context.read<TuyaCameraBloc>().add(GetDpJsonValueEvent(devId: deviceId!, dpCode: dpCode));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    final awake = wirelessAwake ?? false;
    final disabled = _isLoading || _isProcessingAction || wirelessAwake == null;
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(title: localizations.power_management),
      body: SafeArea(
        child: BlocListener<TuyaCameraBloc, TuyaCameraState>(
          listener: (context, state) {
            if (state is DpJsonValueLoaded) {
              if (state.dpCode == _currentDpCode) {
                _handleDpValueLoaded(state.value);
              }
            } else if (state is TuyaCameraJsonSetSuccess) {
              _handleActionSuccess();
            } else if (state is TuyaCameraError) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                  _isProcessingAction = false;
                });
              }
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
            }
          },
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // !Circle
                Expanded(
                  flex: 1,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Animated glowing background
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) {
                          final double glowSize = 240.r + (_glowAnimation.value * 40.r);
                          final double glowOpacity = 0.3 + (_glowAnimation.value * 0.5); // 0.3 → 0.8
                          return Container(
                            width: glowSize,
                            height: glowSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFF45E00).withOpacity(glowOpacity),
                                  blurRadius: 90 + (_glowAnimation.value * 40),
                                  spreadRadius: 10 + (_glowAnimation.value * 10),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      Container(
                        padding: EdgeInsets.all(50.sp),
                        child: CircleAvatar(radius: 80.r, backgroundColor: Color(0xffFFC19E)),
                      ),
                      BackdropFilter(filter: ImageFilter.blur(sigmaX: 100.0, sigmaY: 100.0), child: Container()),
                      Container(
                        padding: EdgeInsets.all(20.sp),
                        decoration: BoxDecoration(
                          border: Border.all(color: Color(0xffFFC19E), width: 1.w),
                          shape: BoxShape.circle,
                        ),
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Color(0xffFFC19E), width: 12.w),
                                shape: BoxShape.circle,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFF45E00).withOpacity(0.33),
                                      offset: const Offset(4.15, 3.32),
                                      blurRadius: 119.43.sp,
                                      spreadRadius: 0.sp,
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 100.r,
                                  backgroundColor: Color(0xff0C1615),
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 30.h),
                                    child: Column(
                                      children: [
                                        SvgPicture.asset('assets/images/thunder.svg', width: 10.w, height: 20.h),
                                        AnimatedSwitcher(
                                          duration: Duration(milliseconds: 500),
                                          transitionBuilder:
                                              (child, animation) => FadeTransition(opacity: animation, child: child),
                                          child: Text(
                                            '${(wirelessElectricity ?? 100).toInt()}%',
                                            key: ValueKey<int>((wirelessElectricity ?? 100).toInt()),
                                            style: GoogleFonts.inter(
                                              color: AppTheme.lightTextFieldColor,
                                              fontSize: 45.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            _getBatteryStatusText(),
                                            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w500,
                                              color: AppTheme.getSecondaryTextColor(context),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // !!!
                Expanded(
                  flex: 2,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    // spacing: 30.w, // Remove spacing property, use SizedBox for spacing
                    children: [
                      // ! Cảnh bảo pin yếu
                      _buildLowPowerCard(),
                      SizedBox(width: 30.w),

                      // ! buildStatusCard
                      _buildDeviceStatusCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleDpValueLoaded(String value) {
    if (_currentDpCode == null) return;
    setState(() {
      switch (_currentDpCode) {
        case dpWirelessElectricity:
          wirelessElectricity = _parseDouble(value);
          _getDpValue(dpWirelessPowermode);
          break;
        case dpWirelessPowermode:
          wirelessPowermode = _parseInt(value);
          _getDpValue(dpWirelessAwake);
          break;
        case dpWirelessAwake:
          wirelessAwake = _parseBool(value);
          _getDpValue(dpWirelessLowpower);
          break;
        case dpWirelessLowpower:
          wirelessLowpower = _parseDouble(value);
          _currentDpCode = null;
          _isLoading = false;
          break;
      }
    });
  }

  void _handleActionSuccess() {
    if (mounted) {
      setState(() {
        _isProcessingAction = false;
        _isLoading = false;
      });
    }
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted && !_isProcessingAction) {
        _loadPowerData();
      }
    });
  }

  Widget _buildPowerModeCard() {
    final mode = wirelessPowermode ?? 0;
    final disabled = _isLoading || _isProcessingAction || wirelessPowermode == null;
    return _AnimatedCard(
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 5)],
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
          child: Column(
            // spacing: 10.h,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.of(context)!.power_supply_source),
              SizedBox(height: 10.h),
              Column(
                children: [
                  Container(
                    width: 200.w,
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5.r),
                      color: mode == 0 ? AppTheme.lightPrimaryColor : Color(0xffD9D9D9),
                    ),
                    child: Text(
                      'Pin',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: mode == 0 ? AppTheme.lightTextFieldColor : Colors.black),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    width: 200.w,
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5.r),
                      color: mode == 1 ? AppTheme.lightPrimaryColor : Color(0xffD9D9D9),
                    ),
                    child: Text(
                      S.of(context)!.ac_power,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: mode == 1 ? AppTheme.lightTextFieldColor : Colors.black),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceStatusCard() {
    final awake = wirelessAwake ?? false;
    final disabled = _isLoading || _isProcessingAction || wirelessAwake == null;
    return Expanded(
      child: Column(
        // spacing: 20.h,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ! build _buildPowerModeCard
          _buildPowerModeCard(),
          SizedBox(height: 20.h),
          _AnimatedCard(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 5)],
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Container(
                child: Column(
                  // spacing: 10.h,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
                      child: SizedBox(width: double.infinity, child: Text(S.of(context)!.device_status)),
                    ),
                    SvgPicture.asset(
                      'assets/images/camera-1-filled.svg',
                      width: 90.w,
                      height: 90.h,
                      color: AppTheme.getTextColor(context),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 18.h, horizontal: 14.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            child: Text(
                              '${S.of(context)!.device_is}: ${(wirelessAwake ?? false) ? {S.of(context)!.device_on} : S.of(context)!.off}',
                              style: GoogleFonts.inter(fontSize: 12.sp),
                            ),
                          ),
                          Expanded(
                            child: SizedBox(
                              height: 24.h,
                              child: Transform.scale(
                                scale: 0.6.sp,
                                child: Switch(
                                  padding: EdgeInsets.all(0.sp),
                                  value: awake,
                                  onChanged:
                                      disabled
                                          ? null
                                          : (value) {
                                            setState(() {
                                              wirelessAwake = value;
                                              _isProcessingAction = true;
                                              _isLoading = true;
                                            });
                                            _setDpWithDelay({dpWirelessAwake: value});
                                          },
                                  activeColor: AppTheme.getSwitchColor(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLowPowerCard() {
    final percent = (wirelessElectricity ?? 0).clamp(0, 100);
    final threshold = (wirelessLowpower ?? 20).clamp(10, 50);
    final isLowBattery = percent <= threshold;
    final disabled = _isLoading || _isProcessingAction || wirelessLowpower == null;
    // For vertical bar: height from 0..177.h, proportional to (wirelessLowpower ?? 20)/50
    final double barMaxHeight = 177.h;
    final double thresholdValue = (wirelessLowpower ?? 20).clamp(10, 50);
    final double barHeight = (thresholdValue / 50.0) * barMaxHeight;

    // Compute opacity factor or blend intensity for gradient
    final double opacityFactor = ((wirelessLowpower ?? 20) / 50.0).clamp(0.0, 1.0);

    return Expanded(
      child: _AnimatedCard(
        child: Container(
          height: 300.h,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 5)],
            borderRadius: BorderRadius.circular(10.r),
          ),
          padding: EdgeInsets.only(left: 22.w, right: 30.w, top: 20.h, bottom: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context)!.weak_warning,
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(fontSize: 20.sp, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    S.of(context)!.low_battery_threshold,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(fontSize: 10.sp, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Stack(
                      children: [
                        // Positioned(
                        //   top: 0,
                        //   right: 0,
                        //   left: 0,
                        //   child: Center(
                        //     child: Container(
                        //       width: 43.w,
                        //       padding: EdgeInsets.all(10.sp),
                        //       decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xffF1874C)),
                        //     ),
                        //   ),
                        // ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                          child: Container(
                            key: ValueKey<int>((wirelessLowpower ?? 20).toInt()),
                            width: 100.w,
                            height: 177.h,
                            decoration: BoxDecoration(
                              border: Border.all(color: Color(0xff2E2E2E), width: 0.2),
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Gradient background at the bottom
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 400),
                                    curve: Curves.easeOut,
                                    height: (wirelessLowpower ?? 20) / 50 * 177.h,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [Color(0xffF1874C), Color(0xffFF9D8A)],
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                      ),
                                      borderRadius: BorderRadius.circular(15.r),
                                    ),
                                    child: Center(
                                      child: Builder(
                                        builder: (context) {
                                          // Dynamically compute font size based on the orange bar height
                                          final double barValue = (wirelessLowpower ?? 20).toDouble();
                                          final double dynamicFontSize = ((barValue / 50) * 40.sp).clamp(18.sp, 40.sp);
                                          return Text(
                                            '${barValue.toInt()}%',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: dynamicFontSize,
                                              fontWeight: FontWeight.bold,
                                              shadows: [
                                                Shadow(
                                                  color: Colors.black.withOpacity(0.3),
                                                  blurRadius: 6,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                // Percentage text overlayed on top of the gradient
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: 20.w),
                    Expanded(
                      child: RotatedBox(
                        quarterTurns: -1,
                        child: Slider(
                          value: (wirelessLowpower ?? 20).toDouble(),
                          min: 10,
                          max: 50,
                          divisions: 40,
                          activeColor: const Color(0xffF1874C),
                          inactiveColor: const Color(0xffF1874C).withOpacity(0.3),
                          onChanged: (value) {
                            if (disabled) return; // tự chặn, không disable widget
                            setState(() {
                              wirelessLowpower = value;
                            });
                          },
                          onChangeEnd: (value) {
                            if (disabled) return;

                            // Đừng đổi state “loading” ngay trong lúc Slider vẫn đang kết thúc gesture
                            setState(() {
                              _isProcessingAction = true;
                              _isLoading = true;
                            });

                            // Gọi set DP sau frame hiện tại cho an toàn
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _setDpWithDelay({dpWirelessLowpower: value.toInt()});
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helpers
  double _parseDouble(dynamic v) {
    final s = v.toString().trim();
    final d = double.tryParse(s);
    if (d != null) return d;
    // đôi khi firmware trả "60%"
    final cleaned = s.replaceAll('%', '').trim();
    return double.tryParse(cleaned) ?? 0.0;
  }

  int _parseInt(dynamic v) {
    final s = v.toString().trim();
    final i = int.tryParse(s);
    if (i != null) return i;
    if (s.toLowerCase() == 'ac') return 1;
    if (s.toLowerCase() == 'battery' || s.toLowerCase() == 'pin') return 0;
    return 0;
  }

  bool _parseBool(dynamic v) {
    final s = v.toString().trim().toLowerCase();
    return s == '1' || s == 'true' || s == 'on';
  }

  Future<void> _setDpWithDelay(Map<String, dynamic> dps) async {
    if (deviceId == null) return;
    setState(() {
      _isProcessingAction = true;
      _isLoading = true;
    });
    await Future.delayed(const Duration(milliseconds: _dpDelayMs));
    if (!mounted) return;
    context.read<TuyaCameraBloc>().add(SetDpJsonValueEvent(deviceId: deviceId!, dps: dps));
  }

  String _getBatteryStatusText() {
    if (wirelessPowermode == 1) {
      return S.of(context)!.charging_from_ac;
    }
    final percent = wirelessElectricity ?? 0;
    if (percent > 60) {
      return S.of(context)!.battery_full;
    } else if (percent > 30) {
      return S.of(context)!.battery_good;
    } else if (percent > 15) {
      return S.of(context)!.battery_low;
    } else {
      return S.of(context)!.battery_very_low;
    }
  }
}

class DeviceStatusWidget extends StatelessWidget {
  final bool isDeviceOn;
  final ValueChanged<bool> onToggle;

  const DeviceStatusWidget({super.key, required this.isDeviceOn, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.of(context)!.device_status,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey[100]),
                child: const Icon(Icons.videocam, size: 40, color: Colors.black87),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${S.of(context)!.device_is}: ${S.of(context)!.off}',
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 8),
                    Switch(value: isDeviceOn, onChanged: onToggle, activeColor: const Color(0xFFFF9E80)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Animated card effect with scale and shadow on tap/hover
class _AnimatedCard extends StatefulWidget {
  final Widget child;
  const _AnimatedCard({super.key, required this.child});
  @override
  State<_AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<_AnimatedCard> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: Duration(milliseconds: 180),
        curve: Curves.ease,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 250),
          curve: Curves.ease,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_pressed ? 0.09 : 0.13),
                blurRadius: _pressed ? 7 : 16,
                offset: Offset(0, _pressed ? 2 : 8),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
