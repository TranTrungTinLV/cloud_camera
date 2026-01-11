enum MotionAction { showBottomSheet, none }

class MotionTrackingItem {
  final String titleKey;
  final String title;
  final String description;
  final String? descriptionKey;
  final bool isSwitch;
  final MotionAction action;
  final bool switchValue;

  const MotionTrackingItem({
    required this.titleKey,
    required this.title,
    required this.description,
    this.descriptionKey,
    this.isSwitch = false,
    this.action = MotionAction.none,
    this.switchValue = false,
  });
}
