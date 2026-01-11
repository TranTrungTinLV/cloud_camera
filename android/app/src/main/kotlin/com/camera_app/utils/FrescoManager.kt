package com.camera_app.utils

import android.content.Context
import android.os.StatFs
import com.facebook.cache.disk.DiskCacheConfig
import com.facebook.drawee.backends.pipeline.Fresco
import com.facebook.imagepipeline.core.ExecutorSupplier
import com.facebook.imagepipeline.core.ImagePipelineConfig
import com.facebook.imagepipeline.listener.RequestListener
import com.thingclips.imagepipeline.okhttp3.OkHttpImagePipelineConfigFactory
import com.thingclips.smart.android.common.task.ThingExecutor
import okhttp3.Cache
import okhttp3.OkHttpClient
import java.io.File
import java.util.concurrent.Executor
import java.util.concurrent.ScheduledExecutorService
import java.util.concurrent.TimeUnit

object FrescoManager {

    fun initFresco(context: Context) {
        val defaultConfig = getDefaultConfig(context, null, null)
        initFresco(context, defaultConfig)
    }

    fun initFresco(context: Context, config: ImagePipelineConfig) {
        Fresco.initialize(context, config)
    }

    private fun getDefaultConfig(
        context: Context,
        listener: RequestListener? = null,
        diskCacheConfig: DiskCacheConfig? = null
    ): ImagePipelineConfig {
        val requestListeners = hashSetOf<RequestListener>()
        listener?.let { requestListeners.add(it) }

        val cacheDir = File(context.cacheDir, "okhttp3")
        val size = calculateDiskCacheSize(cacheDir)

        val okHttpClient = OkHttpClient.Builder()
            .cache(Cache(cacheDir, size))
            .connectTimeout(0, TimeUnit.MILLISECONDS)
            .readTimeout(0, TimeUnit.MILLISECONDS)
            .writeTimeout(0, TimeUnit.MILLISECONDS)
            .build()

        val builder = OkHttpImagePipelineConfigFactory.newBuilder(
            context.applicationContext, okHttpClient
        )
            .setDownsampleEnabled(false)
            .setRequestListeners(requestListeners)

        diskCacheConfig?.let {
            builder.setMainDiskCacheConfig(it)
        }

        builder.setExecutorSupplier(object : ExecutorSupplier {
            override fun forLocalStorageRead(): Executor =
                ThingExecutor.getInstance().thingExecutorService

            override fun forLocalStorageWrite(): Executor =
                ThingExecutor.getInstance().thingExecutorService

            override fun forDecode(): Executor =
                ThingExecutor.getInstance().thingExecutorService

            override fun forBackgroundTasks(): Executor =
                ThingExecutor.getInstance().thingExecutorService

            override fun scheduledExecutorServiceForBackgroundTasks(): ScheduledExecutorService? =
                null

            override fun forLightweightBackgroundTasks(): Executor =
                ThingExecutor.getInstance().thingExecutorService

            override fun forThumbnailProducer(): Executor =
                ThingExecutor.getInstance().thingExecutorService
        })

        return builder.build()
    }

    private const val MIN_DISK_CACHE_SIZE = 5 * 1024 * 1024L  // 5MB
    private const val MAX_DISK_CACHE_SIZE = 50 * 1024 * 1024L // 50MB

    private fun calculateDiskCacheSize(dir: File): Long {
        var size = MIN_DISK_CACHE_SIZE
        try {
            val statFs = StatFs(dir.absolutePath)
            val available = statFs.blockCountLong * statFs.blockSizeLong
            size = available / 50 // target 2% of total space
        } catch (ignored: IllegalArgumentException) {
        }
        return size.coerceIn(MIN_DISK_CACHE_SIZE, MAX_DISK_CACHE_SIZE)
    }
}