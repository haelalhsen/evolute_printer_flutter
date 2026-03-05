package com.cassparking.evolute_printer_flutter

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.IBinder
import android.util.Log
import com.evolute.printservice.AidlPrint
import com.evolute.sdkservice.ESDKConstant
import io.flutter.plugin.common.MethodChannel

/**
 * Manages the AIDL connection to the Evolute SDK printer service and
 * exposes all printer operations as simple Kotlin functions.
 *
 * Lifecycle:
 *  - Call [bind] when the Flutter view becomes active (connect()).
 *  - Call [unbind] when the Flutter view is disposed (disconnect()).
 *
 * The Evolute service details:
 *  - Action  : com.evolute.service.printservice
 *  - Package : com.evolute.sdkservice
 *
 * ESDKConstant type reference (from decompiled source):
 *  - FontSize        → Java enum   → Kotlin: ESDKConstant.FontSize
 *  - TextAlignment   → Java enum   → Kotlin: ESDKConstant.TextAlignment
 *  - ImageWidth      → inner class with Int constants → Kotlin: Int
 *  - ImageAlignment  → inner class with Int constants → Kotlin: Int
 */
internal class PrinterManager(private val context: Context) {

    companion object {
        private const val TAG = "EvolutePrinterManager"

        private const val SERVICE_ACTION  = "com.evolute.service.printservice"
        private const val SERVICE_PACKAGE = "com.evolute.sdkservice"
    }

    private var mPrint: AidlPrint? = null
    private var isServiceBound = false
    private var pendingConnectResult: MethodChannel.Result? = null

    // -------------------------------------------------------------------------
    // Service connection
    // -------------------------------------------------------------------------

    private val serviceConnection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, service: IBinder) {
            Log.i(TAG, "Evolute printer service connected")
            mPrint = AidlPrint.Stub.asInterface(service)
            isServiceBound = true
            pendingConnectResult?.success(null)
            pendingConnectResult = null
        }

        override fun onServiceDisconnected(name: ComponentName) {
            Log.w(TAG, "Evolute printer service disconnected")
            mPrint = null
            isServiceBound = false
        }
    }

    // -------------------------------------------------------------------------
    // Lifecycle
    // -------------------------------------------------------------------------

    fun bind(result: MethodChannel.Result) {
        if (isServiceBound && mPrint != null) {
            result.success(null)
            return
        }
        try {
            pendingConnectResult = result
            val intent = Intent().apply {
                action = SERVICE_ACTION
                setPackage(SERVICE_PACKAGE)
            }
            val bound = context.bindService(intent, serviceConnection, Context.BIND_AUTO_CREATE)
            if (!bound) {
                pendingConnectResult = null
                result.error(
                    "SERVICE_NOT_FOUND",
                    "Could not bind to Evolute printer service. " +
                            "Ensure this is an Evolute handheld and the SDK service is installed.",
                    null
                )
            }
        } catch (e: Exception) {
            pendingConnectResult = null
            Log.e(TAG, "bind() failed: ${e.message}", e)
            result.error("BIND_ERROR", e.message, null)
        }
    }

    fun unbind(result: MethodChannel.Result) {
        try {
            if (isServiceBound) {
                context.unbindService(serviceConnection)
                isServiceBound = false
                mPrint = null
            }
            result.success(null)
        } catch (e: Exception) {
            Log.e(TAG, "unbind() failed: ${e.message}", e)
            result.error("UNBIND_ERROR", e.message, null)
        }
    }

    // -------------------------------------------------------------------------
    // Printer operations
    // -------------------------------------------------------------------------

    fun setProperties(fontSizeKey: String, alignmentKey: String, result: MethodChannel.Result) {
        withPrinter(result) {
            // FontSize  → Java enum  → pass ESDKConstant.FontSize directly
            // TextAlignment → Java enum → pass ESDKConstant.TextAlignment directly
            val fontSize  = PrintFontSizeMapper.toSdk(fontSizeKey)
            val alignment = PrintAlignmentMapper.toSdk(alignmentKey)
            it.iSetPrinterProperties(fontSize, alignment)
            result.success(null)
        }
    }

    fun appendText(text: String, result: MethodChannel.Result) {
        withPrinter(result) {
            it.iUpdateBuffer(text)
            result.success(null)
        }
    }

    fun flushBuffer(result: MethodChannel.Result) {
        withPrinter(result) {
            it.iFlushBuffer()
            result.success(null)
        }
    }

    fun startPrinting(result: MethodChannel.Result) {
        withPrinter(result) {
            it.iStartPrinting()
            result.success(null)
        }
    }

    fun printImage(imageBytes: ByteArray, result: MethodChannel.Result) {
        withPrinter(result) {
            val bitmap: Bitmap? = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size)
            if (bitmap == null) {
                result.error("INVALID_IMAGE", "Failed to decode image bytes into a Bitmap", null)
                return@withPrinter
            }
            it.printImg(bitmap)
            result.success(null)
        }
    }

    fun printQRCode(
        data: String,
        widthKey: String,
        alignmentKey: String,
        result: MethodChannel.Result
    ) {
        withPrinter(result) {
            // ImageWidth    → inner class Int constants → pass as Int
            // ImageAlignment → inner class Int constants → pass as Int
            val width     = QRWidthMapper.toSdk(widthKey)
            val alignment = QRAlignmentMapper.toSdk(alignmentKey)
            it.printQRCode(data, width, alignment)
            result.success(null)
        }
    }

    fun feedLines(lines: Int, result: MethodChannel.Result) {
        withPrinter(result) {
            it.printLine(lines)
            result.success(null)
        }
    }

    fun getStatus(result: MethodChannel.Result) {
        withPrinter(result) {
            val statusCode = it.iGetPrinterStatus()
            result.success(statusCode)
        }
    }

    // -------------------------------------------------------------------------
    // Private helpers
    // -------------------------------------------------------------------------

    private fun withPrinter(result: MethodChannel.Result, block: (AidlPrint) -> Unit) {
        val printer = mPrint
        if (!isServiceBound || printer == null) {
            result.error(
                "NOT_CONNECTED",
                "Printer service is not connected. Call connect() first.",
                null
            )
            return
        }
        try {
            block(printer)
        } catch (e: Exception) {
            Log.e(TAG, "Printer operation failed: ${e.message}", e)
            result.error("PRINTER_ERROR", e.message, null)
        }
    }
}

// =============================================================================
// SDK Constant Mappers  (verified against decompiled ESDKConstant.class)
// =============================================================================

/**
 * FontSize is a Java enum in the SDK.
 * Full value set from decompiled source:
 *   1x1(1), 1x2(18), 1x3(19), 1x4(20),
 *   2x1(33), 2x2(34), 2x3(35), 2x4(36),
 *   3x1(49), 3x2(50), 3x3(51), 3x4(52),
 *   4x1(65), 4x2(66), 4x3(67), 4x4(68),
 *   16x16_Small_24(0), 8x16_Small_42(6)
 */
internal object PrintFontSizeMapper {
    fun toSdk(key: String): ESDKConstant.FontSize = when (key) {
        "Width_x_Height_1x1" -> ESDKConstant.FontSize.Width_x_Height_1x1
        "Width_x_Height_1x2" -> ESDKConstant.FontSize.Width_x_Height_1x2
        "Width_x_Height_1x3" -> ESDKConstant.FontSize.Width_x_Height_1x3
        "Width_x_Height_1x4" -> ESDKConstant.FontSize.Width_x_Height_1x4
        "Width_x_Height_2x1" -> ESDKConstant.FontSize.Width_x_Height_2x1
        "Width_x_Height_2x2" -> ESDKConstant.FontSize.Width_x_Height_2x2
        "Width_x_Height_2x3" -> ESDKConstant.FontSize.Width_x_Height_2x3
        "Width_x_Height_2x4" -> ESDKConstant.FontSize.Width_x_Height_2x4
        "Width_x_Height_3x1" -> ESDKConstant.FontSize.Width_x_Height_3x1
        "Width_x_Height_3x2" -> ESDKConstant.FontSize.Width_x_Height_3x2
        "Width_x_Height_3x3" -> ESDKConstant.FontSize.Width_x_Height_3x3
        "Width_x_Height_3x4" -> ESDKConstant.FontSize.Width_x_Height_3x4
        "Width_x_Height_4x1" -> ESDKConstant.FontSize.Width_x_Height_4x1
        "Width_x_Height_4x2" -> ESDKConstant.FontSize.Width_x_Height_4x2
        "Width_x_Height_4x3" -> ESDKConstant.FontSize.Width_x_Height_4x3
        "Width_x_Height_4x4" -> ESDKConstant.FontSize.Width_x_Height_4x4
        else                 -> ESDKConstant.FontSize.Width_x_Height_1x1
    }
}

/**
 * TextAlignment is a Java enum in the SDK.
 * Values: Left(0), Center(1), Right(2)
 */
internal object PrintAlignmentMapper {
    fun toSdk(key: String): ESDKConstant.TextAlignment = when (key) {
        "Center" -> ESDKConstant.TextAlignment.Center
        "Right"  -> ESDKConstant.TextAlignment.Right
        else     -> ESDKConstant.TextAlignment.Left
    }
}

/**
 * ImageWidth is an inner class with Int constants.
 * Values: Inch_1 = 1, Inch_2 = 2
 */
internal object QRWidthMapper {
    fun toSdk(key: String): Int = when (key) {
        "Inch_1" -> ESDKConstant.ImageWidth.Inch_1
        else     -> ESDKConstant.ImageWidth.Inch_2
    }
}

/**
 * ImageAlignment is an inner class with Int constants.
 * Values: ALIGN_CENTER = 0, ALIGN_LEFT = 1, ALIGN_RIGHT = 2
 */
internal object QRAlignmentMapper {
    fun toSdk(key: String): Int = when (key) {
        "Left"  -> ESDKConstant.ImageAlignment.ALIGN_LEFT
        "Right" -> ESDKConstant.ImageAlignment.ALIGN_RIGHT
        else    -> ESDKConstant.ImageAlignment.ALIGN_CENTER
    }
}