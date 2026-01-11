import 'package:camera_app/src/features/home/data/datasources/device_remote_data_source.dart';
import 'package:camera_app/src/features/home/domain/repositories/device_repository.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final DeviceRemoteDataSource remoteDataSource;

  DeviceRepositoryImpl({required this.remoteDataSource});

  @override
  Future<TuyaCameraEntity> getDeviceInfo(String did) {
    // TODO: implement getDeviceInfo
    throw UnimplementedError();
  }

  @override
  Future<List<TuyaCameraModel>> getDevices() {
    return remoteDataSource.getDevicesFromTuya();
  }

  @override
  Future<Map<String, dynamic>?> getDeviceById(String devId) {
    // TODO: implement getDeviceById
    return remoteDataSource.getDeviceById(devId);
  }

  
}
