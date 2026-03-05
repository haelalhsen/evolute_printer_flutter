## 0.0.1

* Initial release.
* Android only — Evolute handheld devices with integrated thermal printer.
* Supported operations:
    - `connect()` / `disconnect()` — AIDL service lifecycle
    - `setProperties()` — font size & text alignment
    - `appendText()` — buffer text content
    - `flushBuffer()` — clear buffer
    - `startPrinting()` — commit buffer to printer
    - `printImage()` — print bitmap from Uint8List
    - `printQRCode()` — print QR code with configurable size & alignment
    - `feedLines()` — paper feed
    - `getStatus()` — query printer hardware status
* Full `PrinterStatus` enum covering all ESDKConstant codes (0, -5, -51 through -57).
* Full `PrintFontSize` enum covering all 16 ESDKConstant.FontSize values.
* Verified against Evolute SDK V02.09.00-01.