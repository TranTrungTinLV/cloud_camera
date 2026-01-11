import 'package:camera_app/src/features/videos/data/datasources/ptz_preset_remote_datasource.dart';
import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';
import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';

class PTZPresetRepositoryImpl implements PTZPresetRepository {
  final PTZPresetRemoteDataSource remote;

  PTZPresetRepositoryImpl(this.remote);

  @override
  Future<void> setPreset(String did, int channel, String name) {
    return remote.setPreset(did, channel, name);
  }

  @override
  Future<void> gotoPreset(String did, int channel, PresetItem item) {
    return remote.gotoPreset(did, channel, item);
  }

  @override
  Future<List<Map<String, dynamic>>> getPresetList(String did, int channel) async {
    return remote.getPresetList(did, channel);
  }

  @override
  Future<void> deletePreset(String did, List<PresetItem> items) {
    final result = remote.deletePreset(did, items);
    return result;
  }

  @override
  Future<void> stopCruise() {
    return remote.stopCruise();
  }

  @override
  Future<bool> isSupportCollectionPoint(String did) {
    return remote.isSupportCollectionPoint(did);
  }

  @override
  Future<void> renamePreset(String did, PresetItem item, String newName) {
    return remote.renamePreset(did: did, item: item, newName: newName);
  }
}
