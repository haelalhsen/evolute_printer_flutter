/// Flutter plugin for Evolute handheld integrated thermal printer.
///
/// ## Quick start:
/// ```dart
/// import 'package:evolute_printer_flutter/evolute_printer_flutter.dart';
///
/// final printer = EvolutePrinter();
/// await printer.connect();
///
/// await printer.setProperties(alignment: PrintAlignment.center);
/// await printer.appendText('\nWelcome\n');
/// await printer.startPrinting();
///
/// await printer.feedLines(5);
/// await printer.disconnect();
/// ```
library evolute_printer_flutter;

export 'src/evolute_printer.dart';