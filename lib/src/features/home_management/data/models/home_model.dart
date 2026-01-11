import '../../domain/entities/home_entity.dart';

class HomeModel {
  final int homeId;
  final String name;
  final String geoName;
  final double latitude;
  final double longitude;

  HomeModel({
    required this.homeId,
    required this.name,
    required this.geoName,
    required this.latitude,
    required this.longitude,
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) => HomeModel(
    homeId: json['homeId'] is int ? json['homeId'] : int.tryParse(json['homeId'].toString()) ?? 0,
    name: json['name'] ?? '',
    geoName: json['geoName'] ?? '',
    latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
    longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
  );

  HomeEntity toEntity() =>
      HomeEntity(homeId: homeId, name: name, geoName: geoName, latitude: latitude, longitude: longitude);
}
