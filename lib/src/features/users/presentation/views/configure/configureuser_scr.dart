import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/user_profile/data/mocks/setting_user_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConfigureUserScreen extends StatefulWidget {
  const ConfigureUserScreen({super.key});

  @override
  State<ConfigureUserScreen> createState() => _ConfigureUserScreenState();
}

class _ConfigureUserScreenState extends State<ConfigureUserScreen> {
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final localization = S.of(context)!;
    String? title = args?['title'];
    final settingUser = settingUserItem[0];
    final darkMode = settingUserItem[1];
    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.sp),
        child: Column(
          spacing: 5.sp,
          children: [
            SizedBox(height: 16.sp),
            GestureDetector(
              onTap: () {
                final route = settingUser.routes;
                final titleKey = settingUser.titleKey;
                final title = localization.getTranslation(titleKey) ?? titleKey;
                if (route != null && route.trim().isNotEmpty) {
                  debugPrint("Navigating to: $route");
                  Navigator.pushNamed(context, route, arguments: {'title': title});
                }
              },
              child: Container(
                padding: EdgeInsets.all(16.sp),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(5.r)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.getTranslation(settingUser.titleKey) ?? settingUser.titleKey,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                    ),
                    Icon(Icons.arrow_forward_ios, color: AppTheme.lightSecondButtonColor, size: 24.sp),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                final route = darkMode.routes;
                final titleKey = darkMode.titleKey;
                final title = localization.getTranslation(titleKey) ?? titleKey;
                if (route != null && route.trim().isNotEmpty) {
                  debugPrint("Navigating to: $route");
                  Navigator.pushNamed(context, route, arguments: {'title': title});
                }
              },
              child: Container(
                padding: EdgeInsets.all(16.sp),
                decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(5.r)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      localization.getTranslation(darkMode.titleKey) ?? darkMode.titleKey,
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                    ),
                    Icon(Icons.arrow_forward_ios, color: AppTheme.lightSecondButtonColor, size: 24.sp),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
