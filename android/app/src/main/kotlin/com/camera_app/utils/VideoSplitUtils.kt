package com.camera_app.utils

import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk

/**
 * Utility class for video splitting/multi-lens support
 * Centralized helper for checking and getting video segmentation info from Tuya SDK
 *
 * ✅ Based on Tuya documentation for Multi-Lens IPC
 */
object VideoSplitUtils {
    private const val TAG = "VideoSplitUtils"

    /**
     * Video alignment types from Tuya SDK documentation
     */
    object AlignType {
        const val DUAL_VERTICAL = 20    // Two windows up and down for dual-lens
        const val DUAL_HORIZONTAL = 21  // Two windows side by side for dual-lens
        const val TRIPLE_VERTICAL = 30  // Three windows up and down (not supported)
        const val TRIPLE_TOP_BOTTOM = 31 // One top, two bottom for three-lens
        const val TRIPLE_BOTTOM_TOP = 32 // Two top, one bottom for three-lens
    }

    /**
     * Lens types from Tuya SDK documentation
     */
    object LensType {
        const val SINGLE_CHANNEL = -1  // Single channel stream
        const val ALL_CHANNELS = 0     // All channels (before splitting)
        const val PTZ_CAMERA = 1       // PTZ camera
        const val BULLET_CAMERA = 2    // Bullet camera
    }

    /**
     * Data class to hold video split info
     */
    data class VideoSplitInfo(
        val supported: Boolean,
        val totalLensCount: Int,
        val splitInfoList: List<LensSplitInfo>,
        val alignType: Int,
        val alignGroup: List<Any>?,
        val localizerGroup: List<Int>?
    ) {
        /**
         * Check if layout should be vertical (top-bottom)
         */
        fun isVerticalLayout(): Boolean {
            return alignType == AlignType.DUAL_VERTICAL ||
                   alignType == AlignType.TRIPLE_VERTICAL ||
                   alignType == AlignType.TRIPLE_TOP_BOTTOM ||
                   alignType == AlignType.TRIPLE_BOTTOM_TOP
        }

        /**
         * Check if layout should be horizontal (side-by-side)
         */
        fun isHorizontalLayout(): Boolean {
            return alignType == AlignType.DUAL_HORIZONTAL
        }
    }

    data class LensSplitInfo(
        val index: Int,     // Camera ID from split_info.index
        val type: Int,      // Lens type (1=PTZ, 2=Bullet, etc.)
        val resPos: List<List<Int>>? // Resolution positions
    )

    /**
     * Check if device supports video splitting (multi-lens)
     * Uses isSupportVideoSegmentation() from Tuya SDK
     *
     * @param deviceId Device ID to check
     * @return true if device supports multi-lens video splitting
     */
    fun isSupportVideoSegmentation(deviceId: String): Boolean {
        return try {
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            if (cameraInstance == null) {
                Log.w(TAG, "⚠️ [$deviceId] ThingIPCSdk.getCameraInstance() is null")
                return false
            }

            val config = cameraInstance.getCameraConfig(deviceId)
            val isSupported = config?.isSupportVideoSegmentation ?: false

            Log.d(TAG, "📊 [$deviceId] isSupportVideoSegmentation: $isSupported")
            isSupported
        } catch (e: Exception) {
            Log.e(TAG, "❌ [$deviceId] isSupportVideoSegmentation exception: ${e.message}")
            false
        }
    }

    /**
     * Get video split info from SDK
     * Returns null if device doesn't support video splitting
     *
     * @param deviceId Device ID
     * @return VideoSplitInfo or null if not supported
     */
    fun getVideoSplitInfo(deviceId: String): VideoSplitInfo? {
        return try {
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            if (cameraInstance == null) {
                Log.w(TAG, "⚠️ [$deviceId] ThingIPCSdk.getCameraInstance() is null")
                return null
            }

            val config = cameraInstance.getCameraConfig(deviceId)
            if (config == null) {
                Log.w(TAG, "⚠️ [$deviceId] getCameraConfig returned null")
                return null
            }

            if (!config.isSupportVideoSegmentation) {
                Log.d(TAG, "📊 [$deviceId] Video segmentation not supported")
                return null
            }

            val model = config.cameraVideoSegmentationModel
            if (model == null) {
                Log.w(TAG, "⚠️ [$deviceId] cameraVideoSegmentationModel is null")
                return null
            }

            // Parse split_info
            val splitInfoList = model.split_info?.map { info ->
                @Suppress("UNCHECKED_CAST")
                LensSplitInfo(
                    index = info.index,
                    type = info.type,
                    resPos = info.res_pos as? List<List<Int>>
                )
            } ?: emptyList()

            // Parse align_info
            val alignInfo = model.align_info
            val alignType = alignInfo?.align_type ?: AlignType.DUAL_VERTICAL

            @Suppress("UNCHECKED_CAST")
            val videoSplitInfo = VideoSplitInfo(
                supported = true,
                totalLensCount = model.total_split_num ?: splitInfoList.size,
                splitInfoList = splitInfoList,
                alignType = alignType,
                alignGroup = alignInfo?.align_group as? List<Any>,
                localizerGroup = alignInfo?.localizer_group as? List<Int>
            )

            Log.i(TAG, "✅ [$deviceId] VideoSplitInfo loaded:")
            Log.d(TAG, "   ├── totalLensCount: ${videoSplitInfo.totalLensCount}")
            Log.d(TAG, "   ├── alignType: ${videoSplitInfo.alignType} (${getAlignTypeName(alignType)})")
            Log.d(TAG, "   └── splitInfoList: ${splitInfoList.size} items")

            videoSplitInfo
        } catch (e: Exception) {
            Log.e(TAG, "❌ [$deviceId] getVideoSplitInfo exception: ${e.message}")
            null
        }
    }

    /**
     * Get human-readable name for align type
     */
    fun getAlignTypeName(alignType: Int): String {
        return when (alignType) {
            AlignType.DUAL_VERTICAL -> "Dual-Vertical"
            AlignType.DUAL_HORIZONTAL -> "Dual-Horizontal"
            AlignType.TRIPLE_VERTICAL -> "Triple-Vertical"
            AlignType.TRIPLE_TOP_BOTTOM -> "Triple-TopBottom"
            AlignType.TRIPLE_BOTTOM_TOP -> "Triple-BottomTop"
            else -> "Unknown($alignType)"
        }
    }

    /**
     * Get lens type name for logging
     */
    fun getLensTypeName(lensType: Int): String {
        return when (lensType) {
            LensType.SINGLE_CHANNEL -> "Single"
            LensType.ALL_CHANNELS -> "All"
            LensType.PTZ_CAMERA -> "PTZ"
            LensType.BULLET_CAMERA -> "Bullet"
            else -> "Unknown($lensType)"
        }
    }
}
