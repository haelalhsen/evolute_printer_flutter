package com.cassparking.evolute_printer_flutter

import android.content.Context
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/**
 * [EvolutePrinterPlugin] is the Flutter plugin entry point.
 *
 * Registers the [MethodChannel] `evolute_printer_flutter` and routes
 * all incoming method calls to [PrinterManager].
 *
 * Supported MethodChannel methods:
 * | Method         | Arguments                               | Returns     |
 * |----------------|-----------------------------------------|-------------|
 * | connect        | —                                       | null        |
 * | disconnect     | —                                       | null        |
 * | setProperties  | alignment: String, fontSize: String     | null        |
 * | appendText     | text: String                            | null        |
 * | flushBuffer    | —                                       | null        |
 * | startPrinting  | —                                       | null        |
 * | printImage     | imageBytes: ByteArray                   | null        |
 * | printQRCode    | data: String, width: String,            | null        |
 * |                | alignment: String                       |             |
 * | feedLines      | lines: Int                              | null        |
 * | getStatus      | —                                       | Int         |
 */
class EvolutePrinterPlugin : FlutterPlugin, MethodCallHandler {

    private lateinit var channel: MethodChannel
    private lateinit var printerManager: PrinterManager
    private lateinit var context: Context

    // -------------------------------------------------------------------------
    // FlutterPlugin lifecycle
    // -------------------------------------------------------------------------

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        printerManager = PrinterManager(context)

        channel = MethodChannel(
            flutterPluginBinding.binaryMessenger,
            "evolute_printer_flutter"
        )
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    // -------------------------------------------------------------------------
    // MethodCallHandler
    // -------------------------------------------------------------------------

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {

            // -- Lifecycle --
            "connect" -> {
                printerManager.bind(result)
            }

            "disconnect" -> {
                printerManager.unbind(result)
            }

            // -- Buffer management --
            "setProperties" -> {
                val alignment = call.argument<String>("alignment") ?: "Center"
                val fontSize = call.argument<String>("fontSize") ?: "Width_x_Height_1x1"
                printerManager.setProperties(fontSize, alignment, result)
            }

            "appendText" -> {
                val text = call.argument<String>("text")
                if (text == null) {
                    result.error("INVALID_ARGS", "'text' argument is required", null)
                    return
                }
                printerManager.appendText(text, result)
            }

            "flushBuffer" -> {
                printerManager.flushBuffer(result)
            }

            "startPrinting" -> {
                printerManager.startPrinting(result)
            }

            // -- Rich content --
            "printImage" -> {
                val imageBytes = call.argument<ByteArray>("imageBytes")
                if (imageBytes == null) {
                    result.error("INVALID_ARGS", "'imageBytes' argument is required", null)
                    return
                }
                printerManager.printImage(imageBytes, result)
            }

            "printQRCode" -> {
                val data = call.argument<String>("data")
                if (data == null) {
                    result.error("INVALID_ARGS", "'data' argument is required", null)
                    return
                }
                val width = call.argument<String>("width") ?: "Inch_2"
                val alignment = call.argument<String>("alignment") ?: "Center"
                printerManager.printQRCode(data, width, alignment, result)
            }

            "feedLines" -> {
                val lines = call.argument<Int>("lines") ?: 5
                printerManager.feedLines(lines, result)
            }

            // -- Status --
            "getStatus" -> {
                printerManager.getStatus(result)
            }

            else -> {
                result.notImplemented()
            }
        }
    }
}
