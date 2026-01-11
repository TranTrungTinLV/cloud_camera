import 'package:flutter/material.dart';

int getSelectedIndex(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.light:
      return 0;
    case ThemeMode.dark:
      return 1;
    case ThemeMode.system:
    default:
      return 2;
  }
}
