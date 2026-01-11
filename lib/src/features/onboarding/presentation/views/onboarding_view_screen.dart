import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/onboarding/data/mock/onboarding_screens.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnBoardingScreen> {
  int currentIndex = 0;
  late PageController _pageController;
  final Map<int, bool> _agreedTermsByIndex = {};

  @override
  void initState() {
    _pageController = PageController(initialPage: 0);
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  _storeOnBoarInfor() async {
    int isViewed = 0;
    await setItem(KeyStorage.onBoard, isViewed.toString());
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(image: AssetImage('assets/images/background.png'), fit: BoxFit.cover),
              gradient: LinearGradient(colors: [AppTheme.lightTextColor, AppTheme.lightTextColor]),
            ),
          ),
          SafeArea(
            child: Container(
              margin: EdgeInsets.only(top: 80.h),
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (int index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemCount: onboardingScreens.length,
                physics: NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      Container(
                        child: Column(
                          children: <Widget>[
                            SizedBox(height: 20.h),
                            if (onboardingScreens[index].img?.isNotEmpty ?? false)
                              Container(
                                width: 61.w,
                                height: 61.h,
                                margin: EdgeInsets.only(bottom: 10.h),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20.0.sp),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.lightTextColor.withOpacity(0.2),
                                      spreadRadius: 0,
                                      blurRadius: 21,
                                      offset: Offset(0, 14),
                                    ),
                                  ],
                                  image: DecorationImage(
                                    image: AssetImage(onboardingScreens[index].img!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.0),
                              child: Column(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      if (onboardingScreens[index].title?.isNotEmpty ?? false)
                                        Text(
                                          localizations.getTranslation(onboardingScreens[index].title!),
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.inter(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.lightTextColor,
                                          ),
                                        ),
                                      Container(
                                        margin: EdgeInsets.only(top: 18.h, bottom: 18.h),
                                        child: Text(
                                          localizations.getTranslation(onboardingScreens[index].description),
                                          style: GoogleFonts.inter(
                                            fontSize: 16.sp,
                                            color: AppTheme.lightTextColor,
                                            fontWeight: FontWeight.w200,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(
                                    width: double.infinity,
                                    child: Column(
                                      spacing: 10.h,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.pushNamed(
                                              context,
                                              AppRoutes.privacyPolicy,
                                              arguments: {'title': localizations.privacy_policy},
                                            );
                                          },
                                          child: Text(
                                            '${localizations.privacy_policy} 4SGen',
                                            style: GoogleFonts.inter(
                                              fontSize: 16.sp,
                                              color: AppTheme.lightPrimaryColor,
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.pushNamed(
                                              context,
                                              AppRoutes.support,
                                              arguments: {'title': localizations.terms_of_service},
                                            );
                                          },
                                          child: Text(
                                            '${localizations.terms_of_service} 4SGen',
                                            style: GoogleFonts.inter(
                                              fontSize: 16.sp,
                                              color: AppTheme.lightPrimaryColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                side: BorderSide(color: Colors.black),
                                value: _agreedTermsByIndex[currentIndex] ?? false,
                                onChanged: (value) {
                                  setState(() {
                                    _agreedTermsByIndex[currentIndex] = value ?? false;
                                  });
                                },
                                activeColor: AppTheme.lightPrimaryColor,
                                checkColor: AppTheme.lightBackgroundColor,
                              ),
                              Expanded(
                                child: Text(
                                  localizations.i_agree_to_terms,
                                  style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    color: AppTheme.lightTextColor,
                                    fontWeight: FontWeight.w200,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          Opacity(
                            opacity: (_agreedTermsByIndex[currentIndex] ?? false) ? 1.0 : 0.5,
                            child: CustomBottom(
                              onPressed: () async {
                                if (!(_agreedTermsByIndex[currentIndex] ?? false)) {
                                  handleError(context, localizations.please_accept_terms);
                                  return;
                                }
                                await _storeOnBoarInfor();
                                if (currentIndex == onboardingScreens.length - 1) {
                                  Navigator.pushReplacementNamed(context, AppRoutes.welcomecomeAuth);
                                } else {
                                  _pageController.nextPage(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                }
                              },
                              title: localizations.onboarding_next ?? "",
                              colour: AppTheme.lightBackgroundColor,
                              horizontal: 13.w,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
