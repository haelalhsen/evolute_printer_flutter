import 'dart:typed_data';
import 'package:flutter/services.dart';

import 'print_alignment.dart';
import 'print_font_size.dart';
import 'printer_status.dart';
import 'qr_width.dart';
import 'models/printer_exception.dart';

export 'print_alignment.dart';
export 'print_font_size.dart';
export 'printer_status.dart';
export 'qr_width.dart';
export 'models/printer_exception.dart';

/// Flutter interface for the Evolute handheld device integrated thermal printer.
///
/// Uses a [MethodChannel] to communicate with the native Android AIDL service
/// (`com.evolute.service.printservice` in `com.evolute.sdkservice`).
///
/// ## Typical usage:
/// ```dart
/// final printer = EvolutePrinter();
///
/// await printer.connect();
///
/// await printer.setProperties(
///   alignment: PrintAlignment.center,
///   fontSize: PrintFontSize.normal,
/// );
/// await printer.appendText('\nHello World');
/// await printer.startPrinting();
///
/// await printer.feedLines(5);
/// await printer.disconnect();
/// ```
class EvolutePrinter {
  static const MethodChannel _channel =
  MethodChannel('evolute_printer_flutter');

  bool _isConnected = false;

  /// Whether the printer service is currently bound and ready.
  bool get isConnected => _isConnected;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Binds to the Evolute SDK printer service on the device.
  ///
  /// Must be called before any print operations. Typically called in
  /// [initState] or when the relevant screen becomes active.
  ///
  /// Throws [PrinterException] if the service cannot be bound.
  Future<void> connect() async {
    try {
      await _channel.invokeMethod('connect');
      _isConnected = true;
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  /// Unbinds from the Evolute SDK printer service.
  ///
  /// Should be called in [dispose] to avoid service leaks.
  Future<void> disconnect() async {
    try {
      await _channel.invokeMethod('disconnect');
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    } finally {
      _isConnected = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Buffer management
  // ---------------------------------------------------------------------------

  /// Sets the font size and text alignment for subsequent [appendText] calls.
  ///
  /// Must be called before [appendText] to apply the desired style.
  /// Each call to [setProperties] affects all text appended after it until
  /// the next [setProperties] call.
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<void> setProperties({
    PrintAlignment alignment = PrintAlignment.center,
    PrintFontSize fontSize = PrintFontSize.normal,
  }) async {
    _assertConnected();
    try {
      await _channel.invokeMethod('setProperties', {
        'alignment': alignment.sdkValue,
        'fontSize': fontSize.sdkValue,
      });
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  /// Appends [text] to the internal print buffer.
  ///
  /// Use `\n` for line breaks. Text is not printed until [startPrinting]
  /// is called. Call [setProperties] first to control alignment and font size.
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<void> appendText(String text) async {
    _assertConnected();
    try {
      await _channel.invokeMethod('appendText', {'text': text});
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  /// Flushes (clears) the internal print buffer without printing.
  ///
  /// Useful when starting a new print section with different properties,
  /// or to discard buffered content on error.
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<void> flushBuffer() async {
    _assertConnected();
    try {
      await _channel.invokeMethod('flushBuffer');
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  /// Sends the current buffer to the printer and starts printing.
  ///
  /// After calling this, the buffer is cleared. Typically called after
  /// one or more [appendText] calls within the same print section.
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<void> startPrinting() async {
    _assertConnected();
    try {
      await _channel.invokeMethod('startPrinting');
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  // ---------------------------------------------------------------------------
  // Rich content
  // ---------------------------------------------------------------------------

  /// Prints a bitmap image from raw bytes ([Uint8List]).
  ///
  /// The image should be loaded by your Flutter app (from assets, network,
  /// or file system) and passed as bytes. Example:
  ///
  /// ```dart
  /// final bytes = await rootBundle.load('assets/logo.png');
  /// await printer.printImage(bytes.buffer.asUint8List());
  /// ```
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<void> printImage(Uint8List imageBytes) async {
    _assertConnected();
    try {
      await _channel.invokeMethod('printImage', {'imageBytes': imageBytes});
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  /// Prints a QR code encoding the given [data] string.
  ///
  /// [width] controls the rendered size of the QR code on paper.
  /// [alignment] controls horizontal positioning.
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<void> printQRCode({
    required String data,
    QRWidth width = QRWidth.inch2,
    PrintAlignment alignment = PrintAlignment.center,
  }) async {
    _assertConnected();
    try {
      await _channel.invokeMethod('printQRCode', {
        'data': data,
        'width': width.sdkValue,
        'alignment': alignment.sdkValue,
      });
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  /// Advances the paper by [lines] lines (paper feed).
  ///
  /// Typically called at the end of a print job to push the receipt
  /// out of the printer for tearing. Common value is 5–9 lines.
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<void> feedLines(int lines) async {
    _assertConnected();
    try {
      await _channel.invokeMethod('feedLines', {'lines': lines});
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  // ---------------------------------------------------------------------------
  // Status
  // ---------------------------------------------------------------------------

  /// Queries the current hardware status of the printer.
  ///
  /// Returns a [PrinterStatus] enum value. Check [PrinterStatus.isSuccess]
  /// or switch on the value to handle specific error conditions.
  ///
  /// Typical usage:
  /// ```dart
  /// final status = await printer.getStatus();
  /// if (status.isError) {
  ///   showDialog(message: status.message);
  /// }
  /// ```
  ///
  /// Throws [PrinterException] if the service is not connected or call fails.
  Future<PrinterStatus> getStatus() async {
    _assertConnected();
    try {
      final int code = await _channel.invokeMethod('getStatus');
      return PrinterStatus.fromCode(code);
    } on PlatformException catch (e) {
      throw PrinterException.platformError(e.message ?? e.code);
    }
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  void _assertConnected() {
    if (!_isConnected) {
      throw PrinterException.notConnected();
    }
  }
}