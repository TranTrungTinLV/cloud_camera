import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/check_info_device.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/customize/data/mock/costomize_home_screen_mock.dart';
import 'package:camera_app/src/features/customize/presentation/cubit/customize_cubit.dart';
import 'package:camera_app/src/features/home/presentation/widgets/build_stats_section_widget.dart';
import 'package:camera_app/src/features/home/presentation/widgets/home_header_widget.dart';
import 'package:camera_app/src/features/home/presentation/widgets/rooms_header_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/videos/view_video_column.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/videos/view_video_row.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:camera_app/src/widgets/deviceStatus/statusDevice.dart';
import 'package:device_frame/device_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomizePhoneScreen extends StatefulWidget {
  const CustomizePhoneScreen({super.key});

  @override
  State<CustomizePhoneScreen> createState() => _CustomizePhoneScreenState();
}

class _CustomizePhoneScreenState extends State<CustomizePhoneScreen> with SingleTickerProviderStateMixin {
  String? deviceModel;
  DeviceInfo? selectedDevice;
  late bool isGrid = true;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    checkInfoDevice();
    loadInfoDevice();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadInfoDevice() async {
    final model = await getItem(KeyStorage.infoDevice);
    setState(() {
      deviceModel = model;
      selectedDevice = mapModelToDevice(model);
    });
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    final state = context.watch<CustomizeHomeLayOutCubit>().state;

    final customizeWidgets = <Widget>[];

    if (state.switches[0]) customizeWidgets.add(_buildWeatherWidget());
    if (state.switches[1]) customizeWidgets.add(_buildStatusDeviceWidget(localization));
    customizeWidgets.add(_buildVideoSection(state));
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        title: Text(
          localization.customize_interface,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 24.sp),
                    child: DeviceFrame(
                      device:
                          selectedDevice ??
                          (Platform.isAndroid ? Devices.android.samsungGalaxyA50 : Devices.ios.iPhone13),
                      isFrameVisible: true,
                      orientation: Orientation.portrait,
                      screen: MaterialApp(
                        localizationsDelegates: S.localizationsDelegates,
                        supportedLocales: S.supportedLocales,
                        theme:
                            Theme.of(context).brightness == Brightness.dark ? AppTheme.darkTheme : AppTheme.lightTheme,
                        debugShowCheckedModeBanner: false,
                        home: Scaffold(
                          body: SafeArea(
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  // Weather Widget with Animation
                                  _AnimatedPreviewWidget(
                                    isVisible: state.switches[0],
                                    child: HomeHeaderWidget(localization: localization, showHome: false, devices: []),
                                  ),
                                  // Status Widget with Animation
                                  _AnimatedPreviewWidget(
                                    isVisible: state.switches[1],
                                    child: BuildStatsSectionWidget(online: 0, offline: 1),
                                  ),
                                  // NotificationBannerWidget(localization: localization),
                                  RoomsHeaderWidget(
                                    localization: localization,
                                    allDevices: [],
                                    onDevicesFiltered: (_) {},
                                    onGridModeToggle: () {},
                                    isGridMode: !state.isGrid,
                                    isCustomize: false,
                                  ),
                                  SizedBox(height: 16),
                                  // Hiển thị theo grid hoặc list dựa trên state.isGrid
                                  // isGrid = true -> dạng cột (list), isGrid = false -> dạng lưới (grid)
                                  if (!state.isGrid)
                                    _buildPreviewGridView(localization)
                                  else
                                    ..._buildPreviewListView(localization),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            _buildCustomizePanel(localization, state),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherWidget() {
    return Container(
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(8.r)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.cloudy_snowing, color: AppTheme.lightTextSecondaryColor),
          SizedBox(width: 20.w),
          Container(width: 30.w, height: 10.h, color: AppTheme.lightTextSecondaryColor),
          Container(width: 2.w, height: 10.h, color: AppTheme.lightTextColor),
          Container(width: 30, height: 10, color: AppTheme.lightTextSecondaryColor),
        ],
      ),
    );
  }

  Widget _buildStatusDeviceWidget(S? localization) {
    return Container(
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(8.r)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            spacing: 10.w,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              statusDevice(colour: AppTheme.lightErrorColor, titleStatus: "Offline"),
              statusDevice(colour: Colors.green, titleStatus: "Online"),
            ],
          ),
          Text(
            localization?.all ?? "Tất cả",
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppTheme.lightSecondaryColor, fontSize: 15.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSection(CustomizeHomeLayOutState state) {
    return state.isGrid
        ? Column(
          children: List.generate(
            6,
            (index) =>
                Padding(padding: EdgeInsets.only(bottom: 10.h), child: ViewVideoColsItem(isShow: !state.switches[2])),
          ),
        )
        : GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 3 / 4,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          children: [
            ...List.generate(6, (index) => GestureDetector(onTap: () {}, child: ViewVideoRowItem(isOnline: true))),
          ],
        );
  }

  // Build grid view cho preview trong DeviceFrame
  Widget _buildPreviewGridView(S localization) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.h,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), color: AppTheme.lightSurfaceColor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(topLeft: Radius.circular(12.r), topRight: Radius.circular(12.r)),
                      color: Colors.grey[300],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 4.h,
                          left: 4.w,
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: index % 2 == 0 ? Colors.green : Colors.red,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              index % 2 == 0 ? 'Online' : 'Offline',
                              style: TextStyle(color: Colors.white, fontSize: 8.sp),
                            ),
                          ),
                        ),
                        if (index % 2 == 0)
                          Positioned.fill(
                            child: Center(
                              child: Container(
                                width: 30.w,
                                height: 30.h,
                                decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                                child: Icon(Icons.play_arrow, color: Colors.white, size: 16.sp),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    child: Text(
                      'Device ${index + 1}',
                      style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w600, color: AppTheme.lightTextColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Build list view cho preview trong DeviceFrame
  List<Widget> _buildPreviewListView(S localization) {
    return List.generate(
      4,
      (index) => Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(color: AppTheme.lightSurfaceColor, borderRadius: BorderRadius.circular(12.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), color: AppTheme.lightSurfaceColor),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${localization.device} ${index + 1}',
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500, color: AppTheme.lightTextColor),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 10.w,
                          height: 10.h,
                          decoration: BoxDecoration(
                            color: index % 2 == 0 ? Colors.green : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Icon(Icons.cloud, color: Colors.orange, size: 24.sp),
                        SizedBox(width: 16.w),
                        IconButton(
                          icon: Icon(Icons.menu_open, color: const Color.fromARGB(255, 135, 127, 116), size: 24.sp),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              height: 220.h,
              padding: EdgeInsets.all(2.0),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r), color: Colors.grey[300]),
              child: Stack(
                children: [
                  Positioned(
                    top: 12.h,
                    left: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6.w,
                            height: 6.h,
                            decoration: BoxDecoration(
                              color: index % 2 == 0 ? Colors.green : Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            index % 2 == 0 ? 'Online' : (localization.offline ?? "Offline"),
                            style: TextStyle(color: Colors.white, fontSize: 12.sp),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (index % 2 == 0)
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          width: 60.w,
                          height: 60.h,
                          decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                          child: Icon(Icons.play_arrow, color: Colors.white, size: 30.sp),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomizePanel(S? localization, CustomizeHomeLayOutState state) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Theme.of(context).cardColor,
        height: 350.sp,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.sp, horizontal: 16.w),
                child: Text(
                  localization!.view_mode,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 10.sp, horizontal: 12.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                ),
                padding: EdgeInsets.symmetric(vertical: 11.h, horizontal: 20.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          localization.column_format,
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                        ),
                        IconButton(
                          onPressed: () {
                            context.read<CustomizeHomeLayOutCubit>().toggleGrid(true); // Bật dạng cột
                          },
                          icon: Icon(Icons.table_rows_rounded, size: 40.sp),
                          color: state.isGrid ? AppTheme.lightSecondButtonColor : null,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          localization.grid_format,
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                        ),
                        IconButton(
                          onPressed: () {
                            context.read<CustomizeHomeLayOutCubit>().toggleGrid(false); // Bật dạng lưới
                          },
                          icon: Icon(Icons.grid_on_sharp, size: 30.sp),
                          color: !state.isGrid ? AppTheme.lightSecondButtonColor : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                ),
                child: Column(
                  children: List.generate(
                    optionCostomize.take(3).length,
                    (index) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          localization.getTranslation(localization.getTranslation(optionCostomize[index].title)),
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                        ),
                        CustomSwitch(
                          value: state.switches[index],
                          height: 40.h,
                          onChanged: (value) {
                            setState(() {
                              context.read<CustomizeHomeLayOutCubit>().toggleSwitch(index, value);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                ),
                child: Column(
                  children: List.generate(
                    optionCostomize.sublist(3).length,
                    (index) => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          localization.getTranslation(optionCostomize.sublist(3)[index].title),
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                        ),
                        CustomSwitch(
                          height: 40.h,
                          value: optionCostomize.sublist(3)[index].switchValue,
                          onChanged: (value) {
                            setState(() {
                              optionCostomize.sublist(3)[index].switchValue = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated wrapper for preview widgets in customize screen
class _AnimatedPreviewWidget extends StatelessWidget {
  final bool isVisible;
  final Widget child;
  final Duration duration;

  const _AnimatedPreviewWidget({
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
          child: SizeTransition(
            sizeFactor: animation,
            axisAlignment: -1.0,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.3),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
              child: child,
            ),
          ),
        );
      },
      child:
          isVisible
              ? KeyedSubtree(key: ValueKey('visible_${child.hashCode}'), child: child)
              : const SizedBox.shrink(key: ValueKey('empty')),
    );
  }
}
