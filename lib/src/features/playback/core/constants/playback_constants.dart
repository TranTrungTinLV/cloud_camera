/// Constants for Playback feature
class PlaybackConstants {
  // Time constants
  static const int secondsPerDay = 86400;
  static const int millisecondsDelay = 500;
  static const int seekDebounceMillis = 500;
  static const int p2pRecoveryDelaySeconds = 2;
  static const int minAutoJumpIntervalSeconds = 2;
  
  // Timeline constants  
  static const int defaultTimelineUnitMode = 60; // 1 minute
  static const int ignoreTicks = 2;
  static const double timelineHeight = 100;
  
  // Video constants
  static const int defaultVideoWidth = 1920;
  static const int defaultVideoHeight = 1080;
  static const int defaultChannel = 0;
  
  // Download constants
  static const int minDownloadDuration = 10; // seconds
  static const int maxDownloadDuration = 300; // seconds
  
  // Method channel
  static const String methodChannelName = 'tuya_playback';
  
  // Event types
  static const String eventDateChangeLoading = 'date_change_loading';
  static const String eventPlaybackSegments = 'onPlaybackSegments';
  static const String eventPlaybackPaused = 'playback_paused';
  static const String eventPlaybackFailed = 'playback_failed';
  static const String eventPlaybackResumed = 'playback_resumed';
  static const String eventPlaybackTick = 'onPlaybackTick';
  static const String eventFirstFrameRendered = 'first_frame_rendered';
  static const String eventPlaybackSpeedChanged = 'playback_speed_changed';
  static const String eventDownloadProgress = 'download_progress';
  static const String eventDownloadCompleted = 'download_completed';
  static const String eventDownloadFailed = 'download_failed';
  static const String eventPlaybackFinished = 'playback_finished';
  static const String eventP2PRecoveryNeeded = 'p2p_recovery_needed';
  static const String eventPlaybackTimeout = 'playback_timeout';
  static const String eventContinuousPlayLimitReached = 'continuous_play_limit_reached';
  
  // Definition modes
  static const int claritySD = 2;
  static const int clarityHD = 4;
  static const int clarityUltraHD = 8;
  static const int clarityAudioOnly = 0xFFFF;
}
