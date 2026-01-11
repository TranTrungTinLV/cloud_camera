import 'package:camera_app/src/features/onboarding/data/models/onboarding_model.dart';

List<OnboardingModel> onboardingScreens = [
  OnboardingModel(
    img: 'assets/images/icons/appIcon.png',
    title: 'onboarding_1_title',
    description: 'onboarding_1_desc',
    buttonText: 'onboarding_next',
  ),
  // OnboardingModel(
  //   description: 'onboarding_2_desc',
  //   features: [
  //     FeatureIcon(icon: Icons.person, label: 'onboarding_2_feature_1'),
  //     FeatureIcon(icon: Icons.graphic_eq, label: 'onboarding_2_feature_2'),
  //     FeatureIcon(icon: Icons.motion_photos_on, label: 'onboarding_2_feature_3'),
  //   ],
  //   buttonText: 'onboarding_next',
  // ),
];
