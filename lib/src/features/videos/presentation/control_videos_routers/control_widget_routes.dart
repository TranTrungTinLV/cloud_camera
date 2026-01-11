import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:camera_app/src/features/videos/domain/entities/video_entities.dart';
// import 'package:camera_app/src/features/videos/presentation/views/remember_location_scr.dart';
import 'package:flutter/widgets.dart';

class FeatureContext {
  final VoidCallback onBack;
  final TuyaCameraEntity? device;

  FeatureContext({required this.onBack, this.device});
}

typedef WidgetBuilderCallback = Widget Function(BuildContext, FeatureContext);

// ! Live View Feature Types
enum FeatureType {
  unknown,
  capture,
  record,
  mic,
  audio,
  ptz,
  humanoid_filter,
  remember_location,
  private,
  customize_ai,
  alarm,
  live_view,
  playback_view,
  HD,
  CruiseStatus,

  flash,
  nightVision,
  motionDetection,
  speed,
  cloud,
  fast_reward,
  fast_forward,
  zoom_in,
  zoom_out,
  motion_tracking,
  download,
}

// ➤ Giữ lại map Widget Live View
// final Map<FeatureType, WidgetBuilderCallback> featureWidgetMap = {
//   FeatureType.remember_location: (context, featureCtx) {
//     return BlocProvider(
//       create: (_) => sl<PTZPresetBloc>(param1: featureCtx.device!.devId, param2: 0),
//       child: RemmeberLocationScreen(
//         onBack: featureCtx.onBack,
//         title: featureCtx.device!.devId,
//         devId: featureCtx.device!.devId,
//       ),
//     );
//   },
// };

// ➤ Giữ lại map Widget Play Back

// ➤ Không còn featureUseCaseMap nữa

extension FeatureMapper on VideoEntity {
  FeatureType? toFeatureType() {
    switch (labelTitleKey ?? label) {
      case 'unknown':
        return FeatureType.unknown;
      case 'capture':
        return FeatureType.capture;
      case 'record':
        return FeatureType.record;
      case 'use_microphone':
        return FeatureType.mic;
      case 'listen_audio':
        return FeatureType.audio;
      case 'remember_location':
        return FeatureType.remember_location;
      case 'private':
        return FeatureType.private;
      case 'customize_ai':
        return FeatureType.customize_ai;
      case 'humanoid_filter':
        return FeatureType.humanoid_filter;
      case 'alarm':
        return FeatureType.alarm;
      case 'live_view':
        return FeatureType.live_view;
      case 'video_resolution':
        return FeatureType.HD;
      case 'cruise_status':
        return FeatureType.CruiseStatus;
      case 'PTZ':
        return FeatureType.ptz;
      case 'playback_view':
        return FeatureType.playback_view;
      case 'flash':
      case 'floodlight':
        return FeatureType.flash;
      case 'night_vision':
      case 'nightVision':
        return FeatureType.nightVision;
      case 'motionDetection':
        return FeatureType.motionDetection;
      case 'light':
        return FeatureType.flash;
      case 'motion_tracking':
        return FeatureType.motion_tracking;
      case 'bluetooth':
        return FeatureType.cloud; // hoặc FeatureType.bluetooth nếu có enum riêng
      default:
        return null;
    }
  }
}

// !PlayBack Control Feature Types
extension FeaturePlayBackMapper on PlaybackControlEntity {
  FeatureType? toFeatureType() {
    switch (labelPlayBack) {
      case 'capture':
        return FeatureType.capture;
      case 'record':
        return FeatureType.record;
      case 'cloud':
        return FeatureType.cloud;
      case 'listen_audio':
        return FeatureType.audio;
      case 'speed':
        return FeatureType.speed; // Assuming HD is used for speed control in playback
      case 'fast_reward':
        return FeatureType.fast_reward;
      case 'fast_forward':
        return FeatureType.fast_forward;
      case 'zoom_in':
        return FeatureType.zoom_in;
      case 'zoom_out':
        return FeatureType.zoom_out;
      case 'download':
        return FeatureType.download;
      default:
        return null;
    }
  }
}
