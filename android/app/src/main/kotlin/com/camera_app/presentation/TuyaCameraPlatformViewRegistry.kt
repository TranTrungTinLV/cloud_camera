package com.camera_app.presentation
import android.util.Log
import java.util.concurrent.ConcurrentHashMap

object TuyaCameraPlatformViewRegistry {
    private val views = ConcurrentHashMap<String, BaseCameraPlatformView>()
    private val timelineViews = ConcurrentHashMap<String, TimelinePlatformView>()
    var lastLiveView: LiveCameraPlatformView? = null
    var lastPlaybackView: PlaybackCameraPlatformView? = null

    fun registerLive(devId: String, view: LiveCameraPlatformView) {
        Log.d("CameraRegistry", "📝 Registering LIVE view for devId: $devId")
        views[devId] = view
        lastLiveView = view
    }

    fun registerPlayback(devId: String, view: PlaybackCameraPlatformView) {
        Log.d("CameraRegistry", "📝 Registering PLAYBACK view for devId: $devId")
        views[devId] = view
        lastPlaybackView = view
    }

    fun registerTimeline(devId: String, view: TimelinePlatformView) {
        Log.d("CameraRegistry", "📝 Registering TIMELINE view for devId: $devId")
        timelineViews[devId] = view
    }

    fun unregisterTimeline(devId: String) {
        Log.d("CameraRegistry", "🗑️ Unregistering timeline view for devId: $devId")
        timelineViews.remove(devId)
    }

    fun unregister(devId: String) {
        Log.d("CameraRegistry", "🗑️ Unregistering camera view for devId: $devId")
        val removedView = views.remove(devId)
        if (removedView == lastLiveView) {
            lastLiveView = null
        }
        if (removedView == lastPlaybackView) {
            lastPlaybackView = null
        }
    }

    fun unregisterPlayback(devId: String) {
        Log.d("CameraRegistry", "🗑️ Unregistering PLAYBACK view for devId: $devId")
        val currentView = views[devId]
        if (currentView is PlaybackCameraPlatformView) {
            views.remove(devId)
        }
        if (lastPlaybackView?.devId == devId) {
            lastPlaybackView = null
        }
    }

    fun unregisterLive(devId: String) {
        Log.d("CameraRegistry", "🗑️ Unregistering LIVE view for devId: $devId")
        val currentView = views[devId]
        if (currentView is LiveCameraPlatformView) {
            views.remove(devId)
        }
        if (lastLiveView?.devId == devId) {
            lastLiveView = null
        }
    }

    fun getView(devId: String): BaseCameraPlatformView? = views[devId]

    fun getPlaybackView(devId: String): PlaybackCameraPlatformView? {
        return views[devId] as? PlaybackCameraPlatformView
    }

    fun getTimelineView(devId: String): TimelinePlatformView? = timelineViews[devId]

    fun clear() {
        Log.d("CameraRegistry", "🧹 Clearing all camera views")
        views.clear()
        timelineViews.clear()
        lastLiveView = null
        lastPlaybackView = null
    }
}