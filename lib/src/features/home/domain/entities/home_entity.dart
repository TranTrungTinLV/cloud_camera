/// -------------------------------------------------------------------------
/// 📁 File: home_entity.dart
///
/// ✅ Mục đích:
/// Định nghĩa cấu trúc dữ liệu home cơ bản - Version đơn giản
///
/// ✅ Flow tổng thể:
/// - HomeEntity chỉ chứa thông tin cơ bản: id, name, địa chỉ, tọa độ
/// -------------------------------------------------------------------------
library;

/// Entity cho Home cơ bản
class HomeEntity {
  final int homeId;
  final String name;
  final String geoName;
  final double latitude;
  final double longitude;
  final bool admin;

  const HomeEntity({
    required this.homeId,
    required this.name,
    required this.geoName,
    required this.latitude,
    required this.longitude,
    required this.admin,
  });

  /// Copy with method để tạo instance mới với một số field được thay đổi
  HomeEntity copyWith({int? homeId, String? name, String? geoName, double? latitude, double? longitude, bool? admin}) {
    return HomeEntity(
      homeId: homeId ?? this.homeId,
      name: name ?? this.name,
      geoName: geoName ?? this.geoName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      admin: admin ?? this.admin,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeEntity && other.homeId == homeId;
  }

  @override
  int get hashCode => homeId.hashCode;

  @override
  String toString() {
    return 'HomeEntity(homeId: $homeId, name: $name, geoName: $geoName)';
  }
}


/// Entity cho Weather của Home
class WeatherEntity {
  final String condition;
  final String iconUrl;
  final String inIconUrl;
  final int temp;

  const WeatherEntity({required this.condition, required this.iconUrl, required this.inIconUrl, required this.temp});

  WeatherEntity copyWith({String? condition, String? iconUrl, String? inIconUrl, int? temp}) {
    return WeatherEntity(
      condition: condition ?? this.condition,
      iconUrl: iconUrl ?? this.iconUrl,
      inIconUrl: inIconUrl ?? this.inIconUrl,
      temp: temp ?? this.temp,
    );
  }

  @override
  String toString() {
    return 'WeatherEntity(condition: $condition, temp: $temp°C)';
  }
}

/// Entity cho Weather Detail của Home
class WeatherDetailEntity {
  final String icon;
  final String name;
  final String unit;
  final String value;

  const WeatherDetailEntity({required this.icon, required this.name, required this.unit, required this.value});

  WeatherDetailEntity copyWith({String? icon, String? name, String? unit, String? value}) {
    return WeatherDetailEntity(
      icon: icon ?? this.icon,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      value: value ?? this.value,
    );
  }

  @override
  String toString() {
    return 'WeatherDetailEntity(name: $name, value: $value $unit)';
  }
}
