/// Represents the status returned by the Evolute printer hardware.
///
/// Maps directly to the int constants in [ESDKConstant] returned
/// by [AidlPrint.iGetPrinterStatus()] on the Android side.
enum PrinterStatus {
  /// Print job completed successfully. (PRINTER_SUCCESS = 0)
  success(0),

  /// Printer paper tray is empty. (PRINTER_PAPER_OUT = -51)
  paperOut(-51),

  /// Printer battery is critically low. (PRINTER_LOW_POWER = -52)
  lowPower(-52),

  /// Printer is currently processing another job. (PRINTER_BUSY = -53)
  busy(-53),

  /// General printer hardware failure. (PRINTER_FAILURE = -54)
  failure(-54),

  /// Print volume limit has been exceeded. (PRINTER_LIMIT_EXCEED = -55)
  printLimitExceeded(-55),

  /// Printer is not responding to commands. (PRINTER_NO_RESPONSE = -56)
  noResponse(-56),

  /// Image size is not supported by the printer. (PRINTER_IMAGE_SIZE_NOT_SUPPORTED = -57)
  imageSizeNotSupported(-57),

  /// Print job was aborted. (PROCESS_ABORT = -5)
  aborted(-5),

  /// An unknown status code was returned.
  unknown(999);

  const PrinterStatus(this.code);

  /// The raw integer code returned by the Evolute SDK.
  final int code;

  /// Returns a human-readable description of this status.
  String get message {
    switch (this) {
      case PrinterStatus.success:
        return 'Print successful';
      case PrinterStatus.paperOut:
        return 'Printer paper out';
      case PrinterStatus.lowPower:
        return 'Printer low power';
      case PrinterStatus.busy:
        return 'Printer busy';
      case PrinterStatus.failure:
        return 'Printer failure';
      case PrinterStatus.printLimitExceeded:
        return 'Print limit exceeded';
      case PrinterStatus.noResponse:
        return 'Printer no response';
      case PrinterStatus.imageSizeNotSupported:
        return 'Image size not supported by printer';
      case PrinterStatus.aborted:
        return 'Print aborted';
      case PrinterStatus.unknown:
        return 'Unknown printer status';
    }
  }

  /// Whether this status represents a successful print.
  bool get isSuccess => this == PrinterStatus.success;

  /// Whether this status represents an error condition.
  bool get isError => this != PrinterStatus.success;

  /// Factory: construct from a raw SDK integer code.
  static PrinterStatus fromCode(int code) {
    return PrinterStatus.values.firstWhere(
          (s) => s.code == code,
      orElse: () => PrinterStatus.unknown,
    );
  }
}