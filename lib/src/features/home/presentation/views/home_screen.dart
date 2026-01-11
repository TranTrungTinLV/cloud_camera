import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/features/customize/presentation/cubit/customize_cubit.dart';
import 'package:camera_app/src/features/home/presentation/widgets/build_stats_section_widget.dart';
import 'package:camera_app/src/features/home/presentation/widgets/devices_section_widget.dart';
import 'package:camera_app/src/features/home/presentation/widgets/error_view_widget.dart';
import 'package:camera_app/src/features/home/presentation/widgets/home_header_widget.dart';
import 'package:camera_app/src/features/home/presentation/widgets/rooms_header_widget.dart';
import 'package:camera_app/src/features/home_management/presentation/bloc/room_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  List<TuyaCameraModel> _devices = [];
  List<TuyaCameraModel> _filteredDevices = [];
  bool isLoadding = false;
  final GlobalKey _devicesSectionKey = GlobalKey();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  void _loadDevices() {
    context.read<TuyaCameraBloc>().add(GetAllDevicesEvent());
  }

  void _forceRefresh() {
    context.read<TuyaCameraBloc>().add(RefreshDevicesEvent());
  }

  void _onDevicesFiltered(List<TuyaCameraModel> filteredDevices) {
    setState(() {
      _filteredDevices = filteredDevices;
    });
  }

  void _toggleDisplayMode() {
    // Toggle qua cubit thay vì local state
    final cubit = context.read<CustomizeHomeLayOutCubit>();
    cubit.toggleGrid(!cubit.state.isGrid);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final localization = S.of(context)!;

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) {
              _loadDevices();
              context.read<RoomBloc>().add(RoomRequested());
            }
          },
        ),
      ],
      child: RefreshIndicator(
        onRefresh: () async {
          _forceRefresh();
          context.read<RoomBloc>().add(RoomRequested());
          await Future.delayed(Duration(milliseconds: 500));
        },
        child: BlocConsumer<TuyaCameraBloc, TuyaCameraState>(
            listener: (context, state) {
              if (state is TuyaCameraLoaded) {
                debugPrint("state.devices:::: ${state.devices}");
                setState(() {
                  isLoadding = false;
                  _devices = List.from(state.devices);
                  _filteredDevices = List.from(state.devices);
                });
              }
              if (state is DeviceUpdated) {
                final idx = _devices.indexWhere((d) => d.devId == state.device.devId);
                if (idx != -1) {
                  setState(() {
                    _devices[idx] = state.device;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localization.rename_success)));
                }
              }
              if (state is GroupBizOperationInProgress) {
                final overlayContext = _devicesSectionKey.currentContext;
                if (overlayContext != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    LoaddingIndicator.show(overlayContext);
                  });
                }
              }
              if (state is GroupBizOperationSuccess) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  LoaddingIndicator.hide(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localization.add_success)));
                });
              }
              if (state is TuyaCameraLoading && _devices.isEmpty) {
                setState(() {
                  isLoadding = true;
                });
              }
              if (state is GroupBizOperationFailure) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  LoaddingIndicator.hide(context);
                  final message = localization.failed_with_message(state.message);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                });
              }
            },
          builder: (context, state) {
            if (state is TuyaCameraError && _devices.isEmpty) {
              return ErrorViewWidget(message: state.message, onRetry: _forceRefresh);
            }
            return _buildBody(localization);
          },
        ),
      ),
    );
  }

  Widget _buildBody(S localization) {
    final onlineDevices = _filteredDevices.where((device) => device.isOnline == true).length;
    final offlineDevices = _filteredDevices.where((device) => device.isOnline == false).length;

    return BlocBuilder<CustomizeHomeLayOutCubit, CustomizeHomeLayOutState>(
      builder: (context, customizeState) {
        final showWeather = customizeState.switches.isNotEmpty && customizeState.switches[0];
        final showStatus = customizeState.switches.length > 1 && customizeState.switches[1];
        // isGrid = true trong cubit nghĩa là "dạng cột" = hiển thị list (không phải grid)
        // isGrid = false trong cubit nghĩa là "dạng lưới" = hiển thị grid
        final showAsGrid = !customizeState.isGrid;

        return SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // Weather Widget with Animation
              _AnimatedWidget(
                isVisible: showWeather,
                child: HomeHeaderWidget(localization: localization, devices: _devices),
              ),

              // Status Widget with Animation
              _AnimatedWidget(
                isVisible: showStatus,
                child: BuildStatsSectionWidget(online: onlineDevices, offline: offlineDevices),
              ),

              // NotificationBannerWidget(localization: localization),
              RoomsHeaderWidget(
                localization: localization,
                allDevices: _devices,
                onDevicesFiltered: _onDevicesFiltered,
                onGridModeToggle: _toggleDisplayMode,
                isGridMode: showAsGrid,
              ),
              SizedBox(height: 16),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0),
                child:
                    (isLoadding)
                        ? Container(
                          alignment: Alignment.center,
                          height: MediaQuery.of(context).size.height * 0.40,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(),
                                SizedBox(height: 16.h),
                                DefaultTextStyle(
                                  style: TextStyle(fontSize: 14.sp),
                                  child: AnimatedTextKit(
                                    animatedTexts: [
                                      TyperAnimatedText(
                                        localization.loading_home_info,
                                        textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          fontSize: 14.sp,
                                          color: AppTheme.getTextColor(context),
                                        ),
                                      ),
                                    ],
                                    repeatForever: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        : AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          switchInCurve: Curves.easeInOut,
                          switchOutCurve: Curves.easeInOut,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SizeTransition(sizeFactor: animation, child: child),
                            );
                          },
                          child: DevicesSectionWidget(
                            key: ValueKey('devices_$showAsGrid'),
                            devices: _filteredDevices,
                            localization: localization,
                            isGridMode: showAsGrid,
                          ),
                        ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Animated wrapper widget for showing/hiding widgets with smooth transitions
class _AnimatedWidget extends StatelessWidget {
  final bool isVisible;
  final Widget child;
  final Duration duration;

  const _AnimatedWidget({
    required this.isVisible,
    required this.child,
    this.duration = const Duration(milliseconds: 350),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(sizeFactor: animation, axisAlignment: -1.0, child: child),
        );
      },
      child: isVisible ? child : const SizedBox.shrink(key: ValueKey('empty')),
    );
  }
}
