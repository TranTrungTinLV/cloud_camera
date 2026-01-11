import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/blocs/theme_bloc.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/user_profile/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class DarkModeScreen extends StatefulWidget {
  const DarkModeScreen({super.key});

  @override
  State<DarkModeScreen> createState() => _DarkModeScreenState();
}

class _DarkModeScreenState extends State<DarkModeScreen> {
  late bool isDark;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    isDark = context.read<ThemeBloc>().state.isDark;
  }

  /// Lấy index theo ThemeMode
  int getSelectedIndex(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 0;
      case ThemeMode.dark:
        return 1;
      default:
        return 2; // system
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final localization = S.of(context)!;
    String? title = args?['title'];
    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: SafeArea(
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, state) {
            final currentMode = state.mode;
            final selectedIndex = getSelectedIndex(currentMode);
            return Column(
              spacing: 16.sp,
              children: [
                SizedBox(height: 60.sp),
                Expanded(
                  flex: 4,
                  child: Row(
                    children: List.generate(darkmodeItem.sublist(0, 2).length, (index) {
                      final isSelected = selectedIndex == index;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            ThemeMode newMode;
                            if (index == 0) {
                              newMode = ThemeMode.light;
                            } else {
                              newMode = ThemeMode.dark;
                            }
                            context.read<ThemeBloc>().add(SetThemeModeEvent(newMode));

                            setState(() {
                              for (var i = 0; i < 2; i++) {
                                darkmodeItem[i].isSwitch = i == index;
                              }
                            });
                          },
                          child: Column(
                            spacing: 12.sp,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeInOut,
                                padding: EdgeInsets.all(isSelected ? 0 : 4.sp), // co viền nhẹ khi chưa chọn
                                child: AnimatedScale(
                                  duration: const Duration(milliseconds: 200),
                                  scale: isSelected ? 1.1 : 1.0, // 🔹 scale khi chọn
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Image.asset(darkmodeItem[index].img!, fit: BoxFit.cover),
                                  ),
                                ),
                              ),

                              Column(
                                children: [
                                  Checkbox(
                                    shape: CircleBorder(),
                                    value: isSelected,
                                    onChanged: (_) {
                                      ThemeMode newMode = index == 0 ? ThemeMode.light : ThemeMode.dark;
                                      context.read<ThemeBloc>().add(SetThemeModeEvent(newMode));
                                      setState(() {
                                        for (var i = 0; i < 2; i++) {
                                          darkmodeItem[i].isSwitch = i == index;
                                        }
                                      });
                                    },
                                  ),
                                  Text(
                                    localization.getTranslation(darkmodeItem[index].titleKey),
                                    style: GoogleFonts.inter(fontSize: 16.sp),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.sp),
                    height: 100.h,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), spreadRadius: 2, blurRadius: 5)],
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              localization.getTranslation(darkmodeItem[2].titleKey),
                              style: GoogleFonts.inter(fontSize: 16.sp),
                            ),
                            SizedBox(
                              width: 320.w,
                              child: Text(
                                localization.getTranslation(darkmodeItem[2].label!),
                                style: GoogleFonts.inter(fontSize: 12.sp),
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Switch(
                            value: selectedIndex == 2, // bật khi đang system mode
                            onChanged: (value) {
                              if (value) {
                                // 🔹 Chọn theo hệ thống
                                context.read<ThemeBloc>().add(SetThemeModeEvent(ThemeMode.system));
                                setState(() {
                                  darkmodeItem[2].isSwitch = true;
                                  // Bỏ chọn 2 checkbox
                                  for (var i = 0; i < 2; i++) {
                                    darkmodeItem[i].isSwitch = false;
                                  }
                                });
                              } else {
                                // 🔹 Tắt theo hệ thống -> default về Light
                                context.read<ThemeBloc>().add(SetThemeModeEvent(ThemeMode.light));
                                setState(() {
                                  darkmodeItem[2].isSwitch = false;
                                  darkmodeItem[0].isSwitch = true; // chọn Light
                                  darkmodeItem[1].isSwitch = false;
                                });
                              }
                            },
                            activeColor: AppTheme.lightSecondButtonColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
