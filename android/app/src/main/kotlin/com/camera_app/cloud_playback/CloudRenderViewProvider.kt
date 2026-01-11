package com.camera_app.cloud_playback

import android.content.Context
import android.view.View

/**
 * Tạo view implement IRegistorIOTCListener để truyền vào generateCloudCameraView(...)
 *
 * ⚠️ Tên class view SDK tùy phiên bản.
 * - Nếu project bạn có ThingCloudCameraView -> dùng luôn.
 * - Nếu không có -> đổi sang class view đúng của SDK bạn (IDE auto-complete sẽ ra).
 */
object CloudRenderViewProvider {

    fun create(context: Context): View {
        // ✅ Option 1: nếu bạn có class này (nhiều bản SDK có)
        // import com.thingclips.smart.camera.middleware.cloud.ThingCloudCameraView
        return try {
            val clazz = Class.forName("com.thingclips.smart.camera.middleware.cloud.ThingCloudCameraView")
            clazz.getConstructor(Context::class.java).newInstance(context) as View
        } catch (e: Throwable) {
            // ✅ Option 2: fallback — bạn đổi sang view khác của SDK bạn ở đây
            // Ví dụ (tùy SDK):
            // return com.thingclips.smart.camera.middleware.p2p.ThingCameraView(context)
            throw IllegalStateException(
                "Không tìm thấy ThingCloudCameraView trong SDK. " +
                        "Bạn mở External Libraries -> search 'IRegistorIOTCListener' xem view nào implement nó, " +
                        "rồi thay trong CloudRenderViewProvider.create().",
                e
            )
        }
    }
}