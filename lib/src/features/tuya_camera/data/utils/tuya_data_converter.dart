import 'dart:convert';

import 'package:flutter/cupertino.dart';

/// Utility class để xử lý chuyển đổi dữ liệu từ Tuya SDK một cách an toàn
abstract class TuyaDataConverter {
  /// Chuyển đổi Map<Object?, Object?> thành Map<String, dynamic> an toàn
  static Map<String, dynamic> safeMapConversion(Map<dynamic, dynamic> rawMap) {
    final Map<String, dynamic> result = <String, dynamic>{};
    rawMap.forEach((key, value) {
      if (key != null) {
        result[key.toString()] = value;
      }
    });
    return result;
  }

  /// Xử lý dps và dpCodes một cách an toàn
  static Map<String, dynamic> safeDpsConversion(dynamic rawDps) {
    if (rawDps is Map) {
      return safeMapConversion(rawDps);
    }
    return <String, dynamic>{};
  }

  /// Xử lý schema một cách an toàn
  static List<Map<String, dynamic>> safeSchemaConversion(dynamic rawSchema) {
    if (rawSchema is String) {
      try {
        final decoded = jsonDecode(rawSchema) as List<dynamic>;
        return decoded.map(_mapFromDynamic).toList();
      } catch (e) {
        debugPrint('⚠️ [TuyaDataConverter] Error parsing schema string: $e');
        return <Map<String, dynamic>>[];
      }
    } else if (rawSchema is List) {
      try {
        return rawSchema.map(_mapFromDynamic).toList();
      } catch (e) {
        debugPrint('⚠️ [TuyaDataConverter] Error processing schema list: $e');
        return <Map<String, dynamic>>[];
      }
    }
    return <Map<String, dynamic>>[];
  }

  static Map<String, dynamic> _mapFromDynamic(dynamic e) {
    if (e is Map) {
      return safeMapConversion(e);
    }
    return <String, dynamic>{};
  }

  /// Chuyển đổi giá trị sang String
  static String? safeStringConversion(dynamic value) {
    return value?.toString();
  }

  /// Xác định private mode
  static bool safePrivateModeConversion(Map<String, dynamic> dps) {
    final privateModeValue = dps['105'];
    return privateModeValue == true || privateModeValue == 1;
  }

  /// Chuyển đổi giá trị sang bool an toàn
  static bool? safeBoolConversion(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return null;
  }

  /// Chuyển đổi giá trị sang int an toàn
  static int? safeIntConversion(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is double) return value.toInt();
    return null;
  }
}
