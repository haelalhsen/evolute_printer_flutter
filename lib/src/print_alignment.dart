/// Text and image alignment options for the Evolute thermal printer.
///
/// Maps to [ESDKConstant.TextAlignment] constants in the Evolute SDK.
enum PrintAlignment {
  /// Align content to the left edge of the paper.
  left('Left'),

  /// Center content horizontally on the paper.
  center('Center'),

  /// Align content to the right edge of the paper.
  right('Right');

  const PrintAlignment(this._sdkValue);

  /// The string value expected by the Evolute SDK via MethodChannel.
  final String _sdkValue;

  String get sdkValue => _sdkValue;
}