import 'package:flutter/material.dart';

Color _mapAlertColor(String msgCode) {
  if (msgCode.contains("human") || msgCode.contains("cat")) return Colors.orange;
  if (msgCode.contains("motion")) return Colors.red;
  return Colors.grey;
}
