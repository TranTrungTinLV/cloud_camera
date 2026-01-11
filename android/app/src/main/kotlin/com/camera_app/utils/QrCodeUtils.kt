package com.camera_app.utils

import android.graphics.Bitmap
import android.graphics.Color
import android.util.Base64
import com.google.zxing.BarcodeFormat
import com.google.zxing.EncodeHintType
import com.google.zxing.MultiFormatWriter
import com.google.zxing.common.BitMatrix
import com.google.zxing.WriterException
import java.io.ByteArrayOutputStream

object QrCodeUtils {
    fun createQRCodeBase64(content: String, size: Int = 512): String {
        val hints = hashMapOf<EncodeHintType, Any>(
            EncodeHintType.CHARACTER_SET to "utf-8",
            EncodeHintType.MARGIN to 0
        )

        val matrix: BitMatrix = MultiFormatWriter().encode(
            content, BarcodeFormat.QR_CODE, size, size, hints
        )

        val width = matrix.width
        val height = matrix.height
        val pixels = IntArray(width * height) { i ->
            val x = i % width
            val y = i / width
            if (matrix[x, y]) Color.BLACK else Color.WHITE
        }

        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        bitmap.setPixels(pixels, 0, width, 0, 0, width, height)

        val outputStream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, outputStream)
        val byteArray = outputStream.toByteArray()
        return Base64.encodeToString(byteArray, Base64.NO_WRAP)
    }
}