import 'package:flutter_test/flutter_test.dart';
import 'package:serial_module_zin/serial_module_zin.dart';

void main() {
  group('SerialConfig Tests', () {
    test('Default values are set correctly', () {
      const config = SerialConfig(portName: 'COM1');
      expect(config.portName, 'COM1');
      expect(config.baudRate, 9600);
      expect(config.dataBits, 8);
      expect(config.stopBits, 1);
      expect(config.parity, 0);
    });

    test('copyWith updates properties properly', () {
      const config = SerialConfig(portName: 'COM1');
      final newConfig = config.copyWith(baudRate: 115200, parity: 2);
      expect(newConfig.portName, 'COM1');
      expect(newConfig.baudRate, 115200);
      expect(newConfig.parity, 2);
    });
  });

  group('CrcUtils Tests', () {
    test('getCrc16Modbus calculates correct CRC type', () {
      final buffer = <int>[0x01, 0x03, 0x00, 0x00, 0x00, 0x02];
      final crc = CrcUtils.getCrc16Modbus(buffer);
      expect(crc, isA<int>());
    });

    test('compareCrc16Modbus validates correct CRC', () {
      final buffer = <int>[0x01, 0x04, 0x00, 0x00, 0x00, 0x01];
      final crc = CrcUtils.getCrc16Modbus(buffer);

      // Append CRC explicitely (Low Byte, then High Byte)
      buffer.add(crc & 0xFF);
      buffer.add((crc >> 8) & 0xFF);

      final isValid = CrcUtils.compareCrc16Modbus(buffer, buffer.length);
      expect(isValid, isTrue);
    });

    test('compareCrc16Modbus invalidates incorrect CRC', () {
      final buffer = <int>[0x01, 0x04, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00];
      final isValid = CrcUtils.compareCrc16Modbus(buffer, buffer.length);
      expect(isValid, isFalse);
    });
  });
}
