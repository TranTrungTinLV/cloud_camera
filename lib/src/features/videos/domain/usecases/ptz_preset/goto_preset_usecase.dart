import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';
import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';
import 'package:flutter/material.dart';

class GotoPresetUseCase {
  final PTZPresetRepository repository;

  GotoPresetUseCase(this.repository);

  Future<void> call(String did, int channel, PresetItem item) {
    debugPrint('📍 [GotoPresetUseCase] Called with did=$did, channel=$channel, item=${item.name}');
    final result = repository.gotoPreset(did, channel, item);
    debugPrint('📍 [GotoPresetUseCase] Repository call initiated');
    return result;
  }
}
