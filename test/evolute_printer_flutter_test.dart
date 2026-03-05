import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:evolute_printer_flutter/evolute_printer_flutter.dart';

void main() {
  group('PrinterStatus', () {
    test('fromCode returns correct status for all known SDK codes', () {
      expect(PrinterStatus.fromCode(0),   PrinterStatus.success);
      expect(PrinterStatus.fromCode(-51), PrinterStatus.paperOut);
      expect(PrinterStatus.fromCode(-52), PrinterStatus.lowPower);
      expect(PrinterStatus.fromCode(-53), PrinterStatus.busy);
      expect(PrinterStatus.fromCode(-54), PrinterStatus.failure);
      expect(PrinterStatus.fromCode(-55), PrinterStatus.printLimitExceeded);
      expect(PrinterStatus.fromCode(-56), PrinterStatus.noResponse);
      expect(PrinterStatus.fromCode(-57), PrinterStatus.imageSizeNotSupported);
      expect(PrinterStatus.fromCode(-5),  PrinterStatus.aborted);
    });

    test('fromCode returns unknown for unrecognized codes', () {
      expect(PrinterStatus.fromCode(999), PrinterStatus.unknown);
      expect(PrinterStatus.fromCode(-99), PrinterStatus.unknown);
    });

    test('isSuccess is true only for success', () {
      expect(PrinterStatus.success.isSuccess, isTrue);
      expect(PrinterStatus.paperOut.isSuccess, isFalse);
      expect(PrinterStatus.busy.isSuccess, isFalse);
      expect(PrinterStatus.imageSizeNotSupported.isSuccess, isFalse);
    });

    test('isError is false only for success', () {
      expect(PrinterStatus.success.isError, isFalse);
      expect(PrinterStatus.failure.isError, isTrue);
      expect(PrinterStatus.imageSizeNotSupported.isError, isTrue);
    });

    test('message returns non-empty string for all statuses', () {
      for (final status in PrinterStatus.values) {
        expect(status.message, isNotEmpty);
      }
    });
  });

  group('PrinterException', () {
    test('fromCode maps code to correct status', () {
      final ex = PrinterException.fromCode(-51);
      expect(ex.status, PrinterStatus.paperOut);
      expect(ex.message, isNotEmpty);
    });

    test('fromCode maps imageSizeNotSupported correctly', () {
      final ex = PrinterException.fromCode(-57);
      expect(ex.status, PrinterStatus.imageSizeNotSupported);
    });

    test('notConnected creates exception with noResponse status', () {
      final ex = PrinterException.notConnected();
      expect(ex.status, PrinterStatus.noResponse);
    });

    test('platformError creates exception with failure status', () {
      final ex = PrinterException.platformError('test error');
      expect(ex.status, PrinterStatus.failure);
      expect(ex.message, contains('test error'));
    });
  });

  group('EvolutePrinter', () {
    test('isConnected is false before connect()', () {
      final printer = EvolutePrinter();
      expect(printer.isConnected, isFalse);
    });

    test('appendText throws PrinterException when not connected', () {
      final printer = EvolutePrinter();
      expect(() => printer.appendText('test'), throwsA(isA<PrinterException>()));
    });

    test('startPrinting throws PrinterException when not connected', () {
      final printer = EvolutePrinter();
      expect(() => printer.startPrinting(), throwsA(isA<PrinterException>()));
    });

    test('getStatus throws PrinterException when not connected', () {
      final printer = EvolutePrinter();
      expect(() => printer.getStatus(), throwsA(isA<PrinterException>()));
    });

    test('printImage throws PrinterException when not connected', () {
      final printer = EvolutePrinter();
      expect(
            () => printer.printImage(Uint8List(0)),
        throwsA(isA<PrinterException>()),
      );
    });
  });

  group('PrintFontSize', () {
    test('all values have non-empty sdkValue', () {
      for (final size in PrintFontSize.values) {
        expect(size.sdkValue, isNotEmpty);
      }
    });

    test('normal maps to Width_x_Height_1x1', () {
      expect(PrintFontSize.normal.sdkValue, 'Width_x_Height_1x1');
    });

    test('doubleSize maps to Width_x_Height_2x2', () {
      expect(PrintFontSize.doubleSize.sdkValue, 'Width_x_Height_2x2');
    });
  });

  group('QRWidth', () {
    test('inch2 is the default/max for SDK V02.09', () {
      expect(QRWidth.inch2.sdkValue, 'Inch_2');
    });
  });
}