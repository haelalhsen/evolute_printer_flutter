/// QR code width options for the Evolute thermal printer.
///
/// Maps to [ESDKConstant.ImageWidth] constants in the Evolute SDK.
/// Note: Only Inch_1 and Inch_2 are available in SDK V02.09.
enum QRWidth {
  /// 1-inch wide QR code.
  inch1('Inch_1'),

  /// 2-inch wide QR code. Recommended — max supported by SDK V02.09.
  inch2('Inch_2');

  const QRWidth(this._sdkValue);

  final String _sdkValue;

  String get sdkValue => _sdkValue;
}