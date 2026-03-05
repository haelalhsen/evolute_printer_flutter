/// Font size options for the Evolute thermal printer.
///
/// Maps to [ESDKConstant.FontSize] enum values verified from decompiled SDK source.
/// Format: Width x Height multiplier (e.g. 2x1 = double width, normal height).
enum PrintFontSize {
  /// 1x1 — normal size. Most commonly used.
  normal('Width_x_Height_1x1'),

  /// 1x2 — normal width, double height.
  height2('Width_x_Height_1x2'),

  /// 1x3 — normal width, triple height.
  height3('Width_x_Height_1x3'),

  /// 1x4 — normal width, quadruple height.
  height4('Width_x_Height_1x4'),

  /// 2x1 — double width, normal height.
  doubleWidth('Width_x_Height_2x1'),

  /// 2x2 — double width, double height.
  doubleSize('Width_x_Height_2x2'),

  /// 2x3 — double width, triple height.
  doubleWidthHeight3('Width_x_Height_2x3'),

  /// 2x4 — double width, quadruple height.
  doubleWidthHeight4('Width_x_Height_2x4'),

  /// 3x1 — triple width, normal height.
  tripleWidth('Width_x_Height_3x1'),

  /// 3x2 — triple width, double height.
  tripleWidthHeight2('Width_x_Height_3x2'),

  /// 3x3 — triple width, triple height.
  tripleSize('Width_x_Height_3x3'),

  /// 3x4 — triple width, quadruple height.
  tripleWidthHeight4('Width_x_Height_3x4'),

  /// 4x1 — quadruple width, normal height.
  quadWidth('Width_x_Height_4x1'),

  /// 4x2 — quadruple width, double height.
  quadWidthHeight2('Width_x_Height_4x2'),

  /// 4x3 — quadruple width, triple height.
  quadWidthHeight3('Width_x_Height_4x3'),

  /// 4x4 — maximum size, quadruple width and height.
  quadSize('Width_x_Height_4x4');

  const PrintFontSize(this._sdkValue);

  final String _sdkValue;

  String get sdkValue => _sdkValue;
}