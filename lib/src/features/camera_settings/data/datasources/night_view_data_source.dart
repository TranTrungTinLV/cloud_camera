// data/datasources/night_view_data_source.dart
import 'dart:convert';

import 'package:camera_app/src/features/camera_settings/domain/entities/anti_flicker_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class NightViewDataSource {
  Future<Map<String, dynamic>> getConfig(String deviceId, String channelId);
  Future<bool> updateConfig(String deviceId, String channelId, Map<String, dynamic> config);
  Future<AntiFlickerEntity> getAntiFlicker(String deviceId);
  Future<void> setAntiFlicker(String deviceId, String frequency);
}

class NightViewDataSourceImpl implements NightViewDataSource {
  static const MethodChannel _channel = MethodChannel('camera/view_mode');
  static const _prefKey = 'mock_night_view_config';
  String _currentFrequency = "50Hz";
  final Map<String, dynamic> _defaultConfig = {
    "deviceCode": "IntelligentNight",
    "enabled": true,
    "faceClarityEnabled": false,
  };

  @override
  Future<Map<String, dynamic>> getConfig(String deviceId, String channelId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_prefKey}_${deviceId}_$channelId';
    final jsonString = prefs.getString(key);
    debugPrint("GET CONFIG: $jsonString");
    return jsonString != null ? jsonDecode(jsonString) : _defaultConfig;
  }

  @override
  Future<bool> updateConfig(String deviceId, String channelId, Map<String, dynamic> config) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${_prefKey}_${deviceId}_$channelId';
    await prefs.setString(key, jsonEncode(config));
    return true;
  }

  //   @override
  //   Future<AntiFlickerEntity> getAntiFlicker(String deviceId) async {
  //     // SDK: DevicesManage.getInstance().cmd902(did, "GET /System/DeviceCap", "");
  //     // final response = await DevicesManage.getInstance().cmd902(deviceId, "GET /System/DeviceCap", "");
  //     // final xmlDoc = XmlDocument.parse(response);

  //     // final support =
  //     //     xmlDoc.findAllElements('PowerLineFrequencyStrength').first.findElements('Support').first.text == 'true';

  //     final current = "50Hz"; // mặc định hoặc parse thêm nếu SDK có trả về

  //     return AntiFlickerEntity(isSupported: support, currentFrequency: current);
  //   }

  //   @override
  //   Future<void> setAntiFlicker(String deviceId, String frequency) async {
  //     final configXml = '''
  // <?xml version="1.0" encoding="UTF-8"?>
  // <VideoConfig>
  //   <PowerLineFrequency>$frequency</PowerLineFrequency>
  // </VideoConfig>
  // ''';
  //     await DevicesManage.getInstance().cmd902(deviceId, "PUT /VideoConfig\r\n\r\n$configXml", "");
  //   }

  @override
  Future<void> setAntiFlicker(String deviceId, String frequency) async {
    await Future.delayed(Duration(milliseconds: 500));
    _currentFrequency = frequency; // gán giá trị mới
    debugPrint("⚡ Mock: setAntiFlicker called with $frequency");
  }

  @override
  Future<AntiFlickerEntity> getAntiFlicker(String deviceId) async {
    await Future.delayed(Duration(milliseconds: 500));
    final current = _currentFrequency; // trả về giá trị mới nhất hoặc mặc định
    return AntiFlickerEntity(isSupported: true, currentFrequency: current);
  }
}
