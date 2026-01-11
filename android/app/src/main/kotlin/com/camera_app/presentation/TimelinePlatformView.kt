// /android/app/src/main/kotlin/com/camera_app/presentation/TimelinePlatformView.kt

package com.camera_app.presentation

import android.content.Context
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Shader
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.LayoutInflater
import android.view.View
import com.thingclips.smart.android.camera.timeline.*
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.util.Calendar
import java.util.TimeZone
import androidx.core.graphics.toColorInt
import com.foursgen.cameraiot.R

/**
 * Timeline Component Platform View - Improved to match iOS implementation
 *
 * Key improvements:
 * - Better segment rendering with discrete colored bars (like iOS)
 * - Accurate time conversion between absolute and relative timestamps
 * - Improved synchronization with playback
 * - Event handling matching iOS delegate pattern
 */
class TimelinePlatformView(
    private val context: Context,
    messenger: BinaryMessenger,
    id: Int,
    creationParams: Map<String, Any>?
) : PlatformView {

    companion object {
        private const val TAG = "TimelinePlatformView"
        private const val DEFAULT_SPACE_PER_UNIT = 120
        private const val DEFAULT_MIN_SELECTION = 10L
        private const val DEFAULT_MAX_SELECTION = 300L
    }

    val inflater = LayoutInflater.from(context)
    val root = inflater.inflate(R.layout.timeline_view, null)
    val timelineView = root.findViewById<ThingTimelineView>(R.id.timelineNative)
    private val methodChannel = MethodChannel(messenger, "tuya_timeline_view_$id")
    private val eventChannel = EventChannel(messenger, "timeline_events_$id")
    private var eventSink: EventChannel.EventSink? = null

    // Timeline state
    private var selectedStartTime: Long = -1L
    private var selectedEndTime: Long = -1L
    private val deviceId: String? = creationParams?.get("deviceId") as? String
    private var selectedDate: Date = Date()  // Track selected date like iOS
    private var currentTimeZone: TimeZone = TimeZone.getDefault()
    private var currentUnitMode: TimelineUnitMode = TimelineUnitMode.Mode_60
    private var isSelectionModeEnabled = false

    // Timeline data - Store segments like iOS
    private var currentSegments: List<TimeBean>? = null
    private var isAutoPlayEnabled = true

    // Handler for UI updates
    private val mainHandler = Handler(Looper.getMainLooper())

    // Helper class to track date
    data class Date(
        val year: Int = Calendar.getInstance().get(Calendar.YEAR),
        val month: Int = Calendar.getInstance().get(Calendar.MONTH) + 1,
        val day: Int = Calendar.getInstance().get(Calendar.DAY_OF_MONTH)
    )

    init {
        Log.d(TAG, "🔧 Initializing Timeline View for id: $id")
        setupTimeline(creationParams)
        setupEventChannel()
        setupMethodChannel()
        registerWithRegistry()
        // ✅ FIX: Force layout and initial positioning after view is ready
        timelineView.post {
            timelineView.requestLayout()
            timelineView.invalidate()
        }
    }

    private fun registerWithRegistry() {
        deviceId?.let {
            TuyaCameraPlatformViewRegistry.registerTimeline(it, this)
            Log.d(TAG, "📝 Registered timeline for deviceId: $it")
        } ?: Log.w(TAG, "⚠️ No deviceId provided, timeline not registered")
    }

    private fun setupTimeline(creationParams: Map<String, Any>?) {
        // Initialize basic timeline properties
        initializeTimelineProperties()

        // Setup callbacks matching iOS delegate pattern
        setupTimelineCallbacks()

        // Apply initial configuration
        applyInitialConfig(creationParams)
    }

    private fun initializeTimelineProperties() {
        timelineView.apply {
            // Set time zone
            setTimeZone(currentTimeZone)

            // Set AM/PM strings for 12-hour format
            setTimeAmPmString("AM", "PM")

            // Enable bubble text when dragging
            setShowBubbleWhenDrag(true)

            // Set default unit mode with appropriate spacing (matching iOS)
            setUnitMode(currentUnitMode)
            setSpacePerUnit(getSpaceForUnitMode(currentUnitMode))

            // Enable auto-play by default
            setQueryNewVideoData(isAutoPlayEnabled)
            setCanQueryData()

            // Show time text and short marks by default
            setShowTimeText(true)
            setShowShortMark(true)

            // Apply color theme matching iOS (orange for segments)
            applyColorTheme()
            Log.d(TAG, "✅ Timeline properties initialized")
        }
    }

    private fun applyColorTheme() {
        try {
            // Match iOS orange theme for segments
            timelineView.apply {
                setLinesColor(Color.parseColor("#999999"))  // Gray tick marks
                setSelectCenterColor(Color.parseColor("#FF0000"))  // Red center line

                // Apply gradient shader for segments (orange gradient like iOS)
                val shader = LinearGradient(
                    0f, 0f, 0f, 100f,
                    Color.parseColor("#F4B06A"),  // System orange
                    Color.parseColor("#F4B06A"), // System orange with alpha
                    Shader.TileMode.CLAMP
                )
                setContentShader(shader)
            }
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ Failed to apply color theme: ${e.message}")
        }
    }

    private fun getSpaceForUnitMode(mode: TimelineUnitMode): Int {
        return when (mode) {
            TimelineUnitMode.Mode_60 -> 70   // Match iOS spacing
            TimelineUnitMode.Mode_600 -> 50
            TimelineUnitMode.Mode_3600 -> 35
            else -> DEFAULT_SPACE_PER_UNIT
        }
    }

    private fun setupTimelineCallbacks() {
        // Setup timeline move callbacks
        timelineView.setOnBarMoveListener(object : OnBarMoveListener {
            override fun onBarActionDown() {
                handleBarActionDown()
            }
            override fun onBarMove(
                screenLeftTime: Long,
                screenRightTime: Long,
                currentTime: Long
            ) {
                handleBarMove(screenLeftTime, screenRightTime, currentTime)
            }
            override fun onBarMoveFinish(
                startTime: Long,
                endTime: Long,
                currentTime: Long
            ) {
                handleBarMoveFinish(startTime, endTime, currentTime)
            }
        })

        // Setup selection mode callbacks
        timelineView.setOnSelectedTimeListener(object : OnSelectedTimeListener {
            override fun onDragging(selectStartTime: Long, selectEndTime: Long) {
                handleTimeSelection(selectStartTime, selectEndTime)
            }
        })
    }

    private fun handleBarActionDown() {
        Log.d(TAG, "📌 Timeline drag started")
        methodChannel.invokeMethod("onDragStart", null)
    }

    private fun handleBarMove(
        screenLeftTime: Long,
        screenRightTime: Long,
        currentTime: Long
    ) {
        // Convert to seconds from start of day for consistency with iOS
        val secondsFromStartOfDay = getSecondsFromStartOfDay(currentTime)

        // Use methodChannel.invokeMethod for onScroll like Flutter expects
        methodChannel.invokeMethod("onScroll", mapOf(
            "timeInterval" to secondsFromStartOfDay.toDouble()
        ))

        // Log occasionally to avoid spam
        if (secondsFromStartOfDay % 30 == 0L) {
            val hours = secondsFromStartOfDay.toInt() / 3600
            val minutes = (secondsFromStartOfDay.toInt() % 3600) / 60
            val seconds = secondsFromStartOfDay.toInt() % 60
            Log.d(TAG, "📍 Timeline moving: ${String.format("%02d:%02d:%02d", hours, minutes, seconds)}")
        }
    }

    /**
     * Convert absolute timestamp to seconds from start of selected day
     * This matches iOS implementation for consistency
     */
    private fun getSecondsFromStartOfDay(timestampSeconds: Long): Long {
        val calendar = Calendar.getInstance().apply {
            set(Calendar.YEAR, selectedDate.year)
            set(Calendar.MONTH, selectedDate.month - 1)
            set(Calendar.DAY_OF_MONTH, selectedDate.day)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val startOfDay = calendar.timeInMillis / 1000
        return timestampSeconds - startOfDay
    }

    private fun handleBarMoveFinish(
        startTime: Long,
        endTime: Long,
        currentTime: Long
    ) {
        val currentTimeMs = currentTime * 1000
        val startTimeMs = startTime * 1000
        val endTimeMs = endTime * 1000

        Log.d(TAG, "⏸️ Timeline drag finished:")
        Log.d(TAG, "  - Current: ${currentTime}s (${currentTimeMs}ms)")
        Log.d(TAG, "  - Range: ${startTime}s to ${endTime}s")

        // Call both onDragEnd and onScrollEnd for Flutter
        methodChannel.invokeMethod("onDragEnd", null)

        // Call onScrollEnd with timeInterval
        val secondsFromStartOfDay = getSecondsFromStartOfDay(currentTime)
        methodChannel.invokeMethod("onScrollEnd", mapOf(
            "timeInterval" to secondsFromStartOfDay.toDouble()
        ))

        // Disable auto-query after manual drag
        timelineView.setQueryNewVideoData(false)

        // Update timeline position
        if (startTime != -1L && endTime != -1L) {
            updateTimelinePosition(currentTime * 1000L)
            triggerPlaybackSeek(currentTime)
        }
    }

    private fun handleTimeSelection(selectStartTime: Long, selectEndTime: Long) {
        selectedStartTime = selectStartTime * 1000
        selectedEndTime = selectEndTime * 1000

        sendEventToFlutter(
            mapOf(
                "event" to "selectRange",
                "selectStartTime" to selectedStartTime,
                "selectEndTime" to selectedEndTime
            )
        )

        Log.d(TAG, "🎯 Time selection: ${selectStartTime}s-${selectEndTime}s")
    }

    private fun updateTimelinePosition(timeInMillis: Long) {
        timelineView.setCurrentTimeConfig(timeInMillis)
        timelineView.setCurrentTimeInMillisecond(timeInMillis)
        Log.d(TAG, "📍 Timeline position updated to ${timeInMillis}ms")
    }

    private fun triggerPlaybackSeek(currentTime: Long) {
        val playbackView = TuyaCameraPlatformViewRegistry.getPlaybackView(deviceId ?: "")
        playbackView?.let { view ->
            try {
                Log.d(TAG, "🎯 Triggering playback seek to ${currentTime}s")
                Log.w(TAG, "⚠️ playback view found for deviceId: $deviceId - $playbackView")
                view.seekToAbsoluteTimestamp(currentTime, object : MethodChannel.Result {
                    override fun success(result: Any?) {
                        Log.d(TAG, "✅ Playback seek success")
                    }
                    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                        Log.e(TAG, "❌ Playback seek failed: $errorCode - $errorMessage")
                    }
                    override fun notImplemented() {
                        Log.w(TAG, "⚠️ Playback seek not implemented")
                    }
                })
            } catch (e: Exception) {
                Log.w(TAG, "⚠️ Failed to trigger playback: ${e.message}")
            }
        } ?: Log.w(TAG, "⚠️ No playback view found for deviceId: $deviceId - $playbackView")
    }

    private fun applyInitialConfig(creationParams: Map<String, Any>?) {
        // Apply custom config from Flutter
        val config = creationParams?.get("config") as? Map<String, Any>
        config?.let { applyConfig(it) }

        // Set initial date
        val dateTimestamp = (creationParams?.get("date") as? Number)?.toLong()?.times(1000)
        dateTimestamp?.let {
            val calendar = Calendar.getInstance().apply { timeInMillis = it }
            currentTimeZone = calendar.timeZone
            timelineView.setTimeZone(currentTimeZone)
            Log.d(TAG, "📅 Date set to ${calendar.time}")
        }
    }

    private fun applyConfig(config: Map<String, Any>) {
        try {
            // Space per unit
            (config["spacePerUnit"] as? Number)?.toInt()?.let {
                timelineView.setSpacePerUnit(it)
                Log.d(TAG, "✅ Space per unit set to $it")
            }



            // Colors configuration
            (config["tickMarkColor"] as? String)?.let { colorStr ->
                try {
                    val color = Color.parseColor(colorStr)
                    timelineView.setLinesColor(color)
                } catch (e: Exception) {
                    Log.w(TAG, "⚠️ Invalid tickMarkColor: $colorStr")
                }
            }
            (config["midLineColor"] as? String)?.let { colorStr ->
                Log.d("MIDDLECOLOR","midLineColor $colorStr")
                try {
                    val color = Color.parseColor(colorStr)
                    Handler(Looper.getMainLooper()).postDelayed({
                        timelineView.setSelectCenterColor(color)
                        timelineView.invalidate()
                    }, 100)
                } catch (e: Exception) {
                    Log.w(TAG, "⚠️ Invalid midLineColor: $colorStr")
                }
            }

            // Note: Some properties might be XML-only attributes
            // Log them for reference but don't call non-existent methods
            (config["bubbleColor"] as? String)?.let { colorStr ->
                Log.d(TAG, "📝 bubbleColor requested: $colorStr (XML attribute only)")
            }

            (config["bubbleTextColor"] as? String)?.let { colorStr ->
                Log.d(TAG, "📝 bubbleTextColor requested: $colorStr (XML attribute only)")
            }

            (config["timeScaleColor"] as? String)?.let { colorStr ->
                Log.d(TAG, "📝 timeScaleColor requested: $colorStr (XML attribute only)")
            }

            // Display configuration
            (config["showTimeText"] as? Boolean)?.let {
                timelineView.setShowTimeText(it)
            }

            (config["showShortMark"] as? Boolean)?.let {
                timelineView.setShowShortMark(it)
            }

            (config["showBubbleWhenDrag"] as? Boolean)?.let {
                timelineView.setShowBubbleWhenDrag(it)
            }

            // Margins - Note: These might be XML-only attributes
            (config["topTextMargin"] as? Number)?.toInt()?.let {
                Log.d(TAG, "📝 topTextMargin requested: ${it}px (XML attribute only)")
            }

            (config["bottomTextMargin"] as? Number)?.toInt()?.let {
                Log.d(TAG, "📝 bottomTextMargin requested: ${it}px (XML attribute only)")
            }

            (config["smallRulerHeight"] as? Number)?.toInt()?.let {
                Log.d(TAG, "📝 smallRulerHeight requested: ${it}px (XML attribute only)")
            }

        } catch (e: Exception) {
            Log.e(TAG, "❌ Error applying config: ${e.message}", e)
        }
    }

    private fun setupEventChannel() {
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
                eventSink = sink
                Log.d(TAG, "✅ Event channel listener attached")
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
                Log.d(TAG, "🔌 Event channel listener cancelled")
            }
        })
    }

    private fun sendEventToFlutter(event: Map<String, Any>) {
        // ✅ Only send if EventSink is attached
        if (eventSink == null) {
            // This is normal during initialization before Flutter listens to EventChannel
            return
        }

        Handler(Looper.getMainLooper()).post {
            try {
                eventSink?.success(event)
            } catch (e: Exception) {
                Log.w(TAG, "⚠️ Failed to send event: ${e.message}")
            }
        }
    }

    private fun setupMethodChannel() {
        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "setClips", "updateSegments" -> handleUpdateSegments(call, result)
                "setDate" -> handleSetDate(call, result)
                "setCurrentTime" -> handleSetCurrentTime(call, result)
                "setUnitMode" -> handleSetUnitMode(call, result)
                "enableSelectionMode" -> handleEnableSelectionMode(call, result)
                "disableSelectionMode" -> handleDisableSelectionMode(result)
                "finishSelection" -> handleFinishSelection(result)
                "updateConfig" -> handleUpdateConfig(call, result)
                else -> result.notImplemented()
            }
        }
    }

    private fun handleUpdateSegments(call: MethodCall, result: MethodChannel.Result) {
        val segments = (call.argument<List<Map<String, Any>>>("segments") ?: emptyList())
        Log.d(TAG, "🔍 [handleUpdateSegments] Received ${segments.size} segments from Flutter")

        if (segments.isEmpty()) {
            // ✅ Force render empty timeline (match iOS behavior)
            timelineView.invalidate()
            Log.d(TAG, "🟡 No segments → cleared timeline but kept visible")
            result.success(null)
            return
        }

        if(segments.isNotEmpty()){
            val timeBeans = segments.map {
                TimeBean().apply {
                    val start = (it["startTime"] as Number).toLong()
                    val end = (it["endTime"] as Number).toLong()
                    startTime = start.coerceAtMost(Int.MAX_VALUE.toLong()).toInt()
                    endTime = end.coerceAtMost(Int.MAX_VALUE.toLong()).toInt()
                }
            }
            val isFirstLoad = currentSegments.isNullOrEmpty()
            currentSegments = timeBeans

            // Update timeline with improved segment rendering
            updateTimelineWithSegments(timeBeans,isFirstLoad)

            Log.d(TAG, "✅ Updated ${segments.size} segments with improved rendering")
            timeBeans.take(3).forEachIndexed { i, it ->
                Log.d(TAG, "   ▪️ Segment[$i]: ${it.startTime}s - ${it.endTime}s")
            }
        }


        result.success(true)
    }

    private fun updateTimelineWithSegments(
        segments: List<TimeBean>,
        isFirstLoad: Boolean
    ) {
        val firstClipStart = segments.first().startTime * 1000L

        mainHandler.post {
            try {
                // 1) Disable auto query trước khi set time
                timelineView.setQueryNewVideoData(false)

                // 2) Set zeroClock
                updateTimeConfigForSegments(firstClipStart)

                // 3) Set segment data
                timelineView.setRecordDataExistTimeClipsList(segments)

                // 4) Set currentTime ngay sau khi layout có data
                timelineView.setCurrentTimeInMillisecond(firstClipStart)

                // 5) Re-enable auto query
                timelineView.setCanQueryData()
                timelineView.setQueryNewVideoData(false)
                timelineView.invalidate()

            } catch (e: Exception) {
                Log.e(TAG, "timeline update error: ${e.message}")
            }
        }
    }

    private fun updateTimeConfigForSegments(firstClipStart: Long) {
        val calendar = Calendar.getInstance().apply {
            timeInMillis = firstClipStart
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val zeroClockMs = calendar.timeInMillis
        timelineView.setCurrentTimeConfig(zeroClockMs)
        Log.d(TAG, "⚙️ Time config updated: zeroClockMs=$zeroClockMs")
    }

    private fun clearTimelineSegments() {
        mainHandler.post {
            currentSegments = null
            timelineView.setRecordDataExistTimeClipsList(emptyList())
            timelineView.invalidate()
            Log.d(TAG, "🧹 Timeline segments cleared")
        }
    }

    private fun handleSetDate(call: MethodCall, result: MethodChannel.Result) {
        val timestamp = (call.argument<Double>("timestamp") ?: 0.0).toLong() * 1000
        val calendar = Calendar.getInstance().apply { timeInMillis = timestamp }

        // Update selected date
        selectedDate = Date(
            calendar.get(Calendar.YEAR),
            calendar.get(Calendar.MONTH) + 1,
            calendar.get(Calendar.DAY_OF_MONTH)
        )

        currentTimeZone = calendar.timeZone
        timelineView.setTimeZone(currentTimeZone)

        mainHandler.postDelayed({
            timelineView.setCanQueryData()
            timelineView.invalidate()
            Log.d(TAG, "📅 Date updated to ${selectedDate.year}-${selectedDate.month}-${selectedDate.day}")
        }, 150)

        result.success(true)
    }

    private fun handleSetCurrentTime(call: MethodCall, result: MethodChannel.Result) {
        val timeInterval = (call.argument<Double>("timeInterval") ?: 0.0).toLong()

        // Convert seconds from start of day to absolute timestamp (like iOS)
        val calendar = Calendar.getInstance().apply {
            set(Calendar.YEAR, selectedDate.year)
            set(Calendar.MONTH, selectedDate.month - 1)
            set(Calendar.DAY_OF_MONTH, selectedDate.day)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val startOfDay = calendar.timeInMillis
        val absoluteTimestamp = startOfDay + (timeInterval * 1000)

        mainHandler.post {
            timelineView.setCurrentTimeInMillisecond(absoluteTimestamp)
            timelineView.setCanQueryData()
            timelineView.invalidate()

            // Log occasionally to avoid spam (like iOS)
            if (timeInterval.toInt() % 30 == 0) {
                val hours = timeInterval.toInt() / 3600
                val minutes = (timeInterval.toInt() % 3600) / 60
                val seconds = timeInterval.toInt() % 60
                Log.d(TAG, "🟢 Timeline position: ${String.format("%02d:%02d:%02d", hours, minutes, seconds)}")
            }
        }

        result.success("ok")
    }

    private fun handleSetUnitMode(call: MethodCall, result: MethodChannel.Result) {
        val unitMode = call.argument<Int>("unitMode") ?: 60

        // Map unit mode to SDK enum
        currentUnitMode = when (unitMode) {
            60 -> TimelineUnitMode.Mode_60
            600 -> TimelineUnitMode.Mode_600
            3600 -> TimelineUnitMode.Mode_3600
            else -> TimelineUnitMode.Mode_60
        }

        // Apply mode
        timelineView.setUnitMode(currentUnitMode)

        // Set appropriate spacing based on unit mode
        val space = when (unitMode) {
            60 -> 120   // 1 minute = 120px
            600 -> 100  // 10 minutes = 100px
            3600 -> 80  // 1 hour = 80px
            else -> DEFAULT_SPACE_PER_UNIT
        }
        timelineView.setSpacePerUnit(space)

        // Force redraw
        Handler(Looper.getMainLooper()).postDelayed({
            timelineView.invalidate()
            Log.d(TAG, "🔄 Unit mode changed to $unitMode (space: ${space}px)")

            // Notify Flutter about scale change
            methodChannel.invokeMethod("onScaleChange", mapOf(
                "unitMode" to unitMode
            ))
        }, 100)

        result.success(null)
    }

    private fun handleEnableSelectionMode(call: MethodCall, result: MethodChannel.Result) {
        val minLength = call.argument<Int>("minLength")?.toLong() ?: DEFAULT_MIN_SELECTION
        val maxLength = call.argument<Int>("maxLength")?.toLong() ?: DEFAULT_MAX_SELECTION
        timelineView.showSelectTimeArea(true)
        timelineView.setSelectTimeAreaRange(minLength, maxLength)
        isSelectionModeEnabled = true
        Log.d(TAG, "✅ Selection mode enabled (${minLength}s - ${maxLength}s)")
        result.success(true)
    }

    private fun handleDisableSelectionMode(result: MethodChannel.Result) {
        timelineView.showSelectTimeArea(false)
        isSelectionModeEnabled = false
        selectedStartTime = -1L
        selectedEndTime = -1L

        Log.d(TAG, "🔌 Selection mode disabled")
        result.success(true)
    }

    private fun handleFinishSelection(result: MethodChannel.Result) {
        val hasValidSelection = selectedStartTime != -1L && selectedEndTime != -1L

        if (hasValidSelection) {
            val startTime = selectedStartTime / 1000
            val endTime = selectedEndTime / 1000
            val duration = endTime - startTime

            result.success(
                mapOf(
                    "success" to true,
                    "startTime" to startTime,
                    "endTime" to endTime,
                    "duration" to duration.toInt()
                )
            )

            Log.d(TAG, "✅ Selection finished: ${startTime}s - ${endTime}s (${duration}s)")
        } else {
            result.success(
                mapOf(
                    "success" to false,
                    "startTime" to 0L,
                    "endTime" to 0L,
                    "duration" to 0
                )
            )

            Log.d(TAG, "⚠️ No valid selection to finish")
        }
    }

    private fun handleUpdateConfig(call: MethodCall, result: MethodChannel.Result) {
        val config = call.argument<Map<String, Any>>("config")
        if (config != null) {
            applyConfig(config)
            result.success(true)
            Log.d(TAG, "✅ Configuration updated")
        } else {
            result.error("INVALID_CONFIG", "Missing config parameter", null)
        }
    }

    override fun getView(): View = root

    override fun dispose() {
        try {
            // Clean up event channel
            eventSink = null

            // Unregister from registry
            deviceId?.let {
                TuyaCameraPlatformViewRegistry.unregisterTimeline(it)
                Log.d(TAG, "🗑️ Timeline unregistered for deviceId: $it")
            }

            // Clear data
            currentSegments = null
            selectedStartTime = -1L
            selectedEndTime = -1L

            Log.d(TAG, "✅ Timeline view disposed")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error during dispose: ${e.message}", e)
        }
    }

    /**
     * Public method to update timeline from external source (playback view)
     * This maintains synchronization between timeline and video playback
     */
    fun updateCurrentTime(timeInMilliseconds: Long) {
        mainHandler.post {
            try {
                timelineView.setCurrentTimeInMillisecond(timeInMilliseconds)
                timelineView.setCanQueryData()

                // Only log significant changes to reduce spam
                if (timeInMilliseconds % 5000 == 0L) {
                    Log.d(TAG, "📍 Timeline synchronized to ${timeInMilliseconds}ms")
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Error updating timeline position: ${e.message}")
            }
        }
    }

    /**
     * Check if timeline has valid segments
     */
    fun hasSegments(): Boolean {
        return !currentSegments.isNullOrEmpty()
    }
}
