import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<String?> getItem(key) async {
  final prefs = await SharedPreferences.getInstance();
  String? item = prefs.getString(key);

  return item ?? "";
}

Future<bool> setItem(String key, String? value) async {
  final prefs = await SharedPreferences.getInstance();
  if (value == null) {
    debugPrint("setItem: value is null for key: $key");
    await prefs.remove(key);
    return false;
  }
  return prefs.setString(key, value);
}

Future<bool> setList(key, value) async {
  final prefs = await SharedPreferences.getInstance();
  bool item = await prefs.setStringList(key, value);
  return item;
}

Future<bool> delItem(key) async {
  final prefs = await SharedPreferences.getInstance();

  return await prefs.remove(key);
}
