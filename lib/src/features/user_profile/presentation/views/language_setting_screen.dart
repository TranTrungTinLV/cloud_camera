/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/user_profile/presentation/views/language_setting_screen.dart
///
/// ✅ Mục đích:
/// Màn hình thay đổi ngôn ngữ ứng dụng.
///
/// ✅ Flow:
/// 1. Hiển thị danh sách ngôn ngữ.
/// 2. Khi chọn → cập nhật locale trong LanguageBloc.
/// 3. Reload lại app ở màn Home (Tab index 3).
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/blocs/languages/language_bloc.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/tabbottom/presentation/views/bottomNavigator.dart';
import 'package:camera_app/src/features/user_profile/data/mocks/setting_user_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LanguageSetingScreen extends StatefulWidget {
  const LanguageSetingScreen({super.key});

  @override
  State<LanguageSetingScreen> createState() => _LanguageSetingScreenState();
}

class _LanguageSetingScreenState extends State<LanguageSetingScreen> {
  Locale? selectedLang;
  @override
  void initState() {
    super.initState();
    final langState = context.read<LanguageBloc>().state;
    if (langState is LanguageChanged) {
      selectedLang = langState.locale;
    } else {
      selectedLang = const Locale('vi'); //! fallback mặc định là tiếng Việt
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    String? title = args?['title'];
    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: Container(
        margin: EdgeInsets.only(top: 10.sp, left: 16.sp, right: 16.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          // spacing: 5.sp,
          children: [
            Text(localizations!.select_language),
            ...List.generate(languaguesItem.length, (index) {
              final lang = languaguesItem[index];
              final isSelected = selectedLang?.languageCode == lang.titleKey;
              return GestureDetector(
                onTap: () async {
                  await setItem(KeyStorage.languageKey, lang.titleKey); // lưu lại languageCode

                  context.read<LanguageBloc>().add(ChangeLanguage(lang.titleKey));

                  setState(() {
                    selectedLang = Locale(lang.titleKey);
                  });
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => BottomTabNavigationScreen(initialIndex: 2)),
                    (route) => false,
                  );
                },
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 10.sp),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r)),
                  child: Row(
                    spacing: 10.sp,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        spacing: 10.sp,
                        children: [
                          Container(
                            width: 24.sp,
                            height: 24.sp,
                            decoration: BoxDecoration(image: DecorationImage(image: AssetImage(lang.img!))),
                          ),
                          Text(
                            localizations.getTranslation(lang.titleKey) ?? lang.titleKey,
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                          ),
                        ],
                      ),
                      if (isSelected) Icon(Icons.check, color: AppTheme.lightPrimaryColor),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
