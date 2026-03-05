import '../printer_status.dart';

/// Thrown when a printer operation fails.
///
/// Contains the [PrinterStatus] code and a descriptive [message]
/// so callers can react to specific hardware conditions.
class PrinterException implements Exception {
  /// The status code returned by the printer or the plugin.
  final PrinterStatus status;

  /// Human-readable description of the error.
  final String message;

  const PrinterException({
    required this.status,
    required this.message,
  });

  /// Creates a [PrinterException] from a raw SDK status code.
  factory PrinterException.fromCode(int code) {
    final status = PrinterStatus.fromCode(code);
    return PrinterException(
      status: status,
      message: status.message,
    );
  }

  /// Creates a [PrinterException] for service connection failures.
  factory PrinterException.notConnected() {
    return const PrinterException(
      status: PrinterStatus.noResponse,
      message:
      'Printer service is not connected. Call connect() before printing.',
    );
  }

  /// Creates a [PrinterException] for platform/channel errors.
  factory PrinterException.platformError(String details) {
    return PrinterException(
      status: PrinterStatus.failure,
      message: 'Platform error: $details',
    );
  }

  @override
  String toString() =>
      'PrinterException(status: ${status.name}, message: $message)';
}