//
//  TuyaPlaybackStateManager.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 30/6/25.
//

import Foundation

/// Quản lý state của playback cho từng device
class TuyaPlaybackStateManager: NSObject {

  // MARK: - Properties

  /// State structure cho playback
  struct PlaybackState {
    var isPlaying: Bool = false
    var isPaused: Bool = false
    var currentTimeSlices: [[AnyHashable: Any]] = []
    var currentTimeSliceIndex: Int = 0
    var currentPlaybackTime: Int = 0
    var totalDuration: Int = 0
  }

  private var playbackStates: [String: PlaybackState] = [:]

  // MARK: - Public Methods

  /// Lấy playback state cho device
  func getPlaybackState(deviceId: String) -> PlaybackState {
    return playbackStates[deviceId] ?? PlaybackState()
  }

  /// Update playback state
  func updatePlaybackState(deviceId: String, isPlaying: Bool? = nil, isPaused: Bool? = nil) {
    var state = playbackStates[deviceId] ?? PlaybackState()

    if let isPlaying = isPlaying {
      state.isPlaying = isPlaying
    }

    if let isPaused = isPaused {
      state.isPaused = isPaused
    }

    playbackStates[deviceId] = state

    print(
      "📊 [StateManager] Updated state for \(deviceId): playing=\(state.isPlaying), paused=\(state.isPaused)"
    )
  }

  /// Update time slices cho device
  func updateTimeSlices(deviceId: String, timeSlices: [[AnyHashable: Any]]) {
    var state = playbackStates[deviceId] ?? PlaybackState()
    state.currentTimeSlices = timeSlices
    state.currentTimeSliceIndex = 0
    playbackStates[deviceId] = state

    print("📊 [StateManager] Updated time slices for \(deviceId): \(timeSlices.count) slices")
  }

  /// Update current time slice index
  func updateCurrentTimeSliceIndex(deviceId: String, index: Int) {
    var state = playbackStates[deviceId] ?? PlaybackState()
    state.currentTimeSliceIndex = index
    playbackStates[deviceId] = state

    print("📊 [StateManager] Updated time slice index for \(deviceId): \(index)")
  }

  /// Update playback time
  func updatePlaybackTime(deviceId: String, time: Int) {
    var state = playbackStates[deviceId] ?? PlaybackState()
    state.currentPlaybackTime = time
    playbackStates[deviceId] = state
  }

  /// Update total duration
  func updateTotalDuration(deviceId: String, duration: Int) {
    var state = playbackStates[deviceId] ?? PlaybackState()
    state.totalDuration = duration
    playbackStates[deviceId] = state
  }

  /// Reset state cho device
  func resetState(deviceId: String) {
    playbackStates[deviceId] = PlaybackState()
    print("🔄 [StateManager] Reset state for \(deviceId)")
  }

  /// Cleanup tất cả states
  func cleanupAllStates() {
    playbackStates.removeAll()
    print("🧹 [StateManager] Cleaned up all states")
  }

  /// Kiểm tra device có đang playback không
  func isDevicePlaying(deviceId: String) -> Bool {
    return playbackStates[deviceId]?.isPlaying ?? false
  }

  /// Kiểm tra device có đang pause không
  func isDevicePaused(deviceId: String) -> Bool {
    return playbackStates[deviceId]?.isPaused ?? false
  }

  /// Lấy current time slice cho device
  func getCurrentTimeSlice(deviceId: String) -> [AnyHashable: Any]? {
    let state = playbackStates[deviceId] ?? PlaybackState()
    let index = state.currentTimeSliceIndex

    guard index >= 0 && index < state.currentTimeSlices.count else {
      return nil
    }

    return state.currentTimeSlices[index]
  }

  /// Lấy next time slice cho device
  func getNextTimeSlice(deviceId: String) -> [AnyHashable: Any]? {
    let state = playbackStates[deviceId] ?? PlaybackState()
    let nextIndex = state.currentTimeSliceIndex + 1

    guard nextIndex < state.currentTimeSlices.count else {
      return nil
    }

    return state.currentTimeSlices[nextIndex]
  }

  /// Lấy previous time slice cho device
  func getPreviousTimeSlice(deviceId: String) -> [AnyHashable: Any]? {
    let state = playbackStates[deviceId] ?? PlaybackState()
    let prevIndex = state.currentTimeSliceIndex - 1

    guard prevIndex >= 0 else {
      return nil
    }

    return state.currentTimeSlices[prevIndex]
  }
}
