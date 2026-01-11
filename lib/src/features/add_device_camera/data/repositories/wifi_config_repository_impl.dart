/// -------------------------------------------------------------------------
/// 📁 wifi_config_repository_impl.dart
///
/// ✅ Mục đích:
/// Repository implementation thực hiện WiFiConfigRepository interface.
/// Kết nối domain layer với data layer.
///
/// ✅ Chức năng:
/// - Implement các method từ repository interface
/// - Delegate calls đến remote data source
/// - Handle error và convert models
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/add_device_camera/data/datasources/wifi_config_remote_data_source.dart';
import 'package:camera_app/src/features/add_device_camera/data/models/udp_response_model.dart';
import 'package:camera_app/src/features/add_device_camera/data/models/wifi_config_model.dart';
import 'package:camera_app/src/features/add_device_camera/domain/entities/udp_response_entity.dart';
import 'package:camera_app/src/features/add_device_camera/domain/entities/wifi_config_entity.dart';
import 'package:camera_app/src/features/add_device_camera/domain/repositories/wifi_config_repository.dart';

class WiFiConfigRepositoryImpl implements WiFiConfigRepository {
  final WiFiConfigRemoteDataSource remoteDataSource;

  WiFiConfigRepositoryImpl({required this.remoteDataSource});

  @override
  Future<bool> configureWiFi(WiFiConfigEntity config) async {
    try {
      final model = WiFiConfigModel.fromEntity(config);
      return await remoteDataSource.configureWiFi(
        ssid: model.ssid,
        password: model.password,
        deviceId: model.deviceId,
        targetIP: model.targetIP,
        destPort: model.destPort,
        receivePort: model.receivePort,
        shakeData: model.shakeData,
      );
    } catch (e) {
      throw Exception('Repository error: ${e.toString()}');
    }
  }

  @override
  Future<void> startUdpMonitoring({
    required String targetIP,
    required int destPort,
    required int receivePort,
    required List<int> shakeData,
  }) async {
    try {
      await remoteDataSource.startUdpMonitoring(
        targetIP: targetIP,
        destPort: destPort,
        receivePort: receivePort,
        shakeData: shakeData,
      );
    } catch (e) {
      throw Exception('Repository error: ${e.toString()}');
    }
  }

  @override
  Future<void> stopUdpMonitoring() async {
    try {
      await remoteDataSource.stopUdpMonitoring();
    } catch (e) {
      throw Exception('Repository error: ${e.toString()}');
    }
  }

  @override
  UdpResponseEntity parseUdpResponse(List<int> responseData) {
    try {
      final model = UdpResponseModel.fromResponseData(responseData);
      return model.toEntity();
    } catch (e) {
      return UdpResponseEntity(
        sessionId: '',
        deviceId: '',
        did: '',
        deviceName: '',
        ipAddress: '',
        port: 0,
        timestamp: DateTime.now(),
        isSuccess: false,
        message: 'Parse error: ${e.toString()}',
      );
    }
  }

  @override
  Stream<UdpResponseEntity> get udpResponseStream {
    return remoteDataSource.udpResponseStream.map((model) => model.toEntity());
  }

  @override
  Future<int> addHomeWithName(String lat, String lon, String geoName) async {
    // TODO: implement addHomeWithName
    return await remoteDataSource.addHomeWithName(lat, lon, geoName);
  }

  @override
  Future<String> getToken(int homeId) async {
    return await remoteDataSource.getToken(homeId);
  }

  @override
  Future<String> startConfigWifi(String? ssid, String? password, String token, int timeout) async {
    // TODO: implement startConfigWifi
    return await remoteDataSource.startConfigWifi(ssid, password, token, timeout);
  }

  // @override

  // Stream<String> listenForDevicePairing() {
  //   return remoteDataSource.listenToPairingEvents();
  // }
}
