import 'package:flutter/material.dart';

Future<void> CustomModalButtomSheet({
  required BuildContext context,
  
  required Widget child,
}) async {
  await showModalBottomSheet(
    context: context,
    sheetAnimationStyle: AnimationStyle(duration: Duration(milliseconds: 900)),
    builder: (context) {
      return child;
    },
  );
}
