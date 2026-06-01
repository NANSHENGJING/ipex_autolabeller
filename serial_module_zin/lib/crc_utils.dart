/// Utility class for CRC calculations.
class CrcUtils {
  /// Calculates the Modbus CRC16 for the given buffer.
  /// [buffer] The data to calculate CRC for.
  /// Returns the CRC16 value as an integer.
  static int getCrc16Modbus(List<int> buffer) {
    int crc = 0xFFFF;

    for (int i = 0; i < buffer.length; i++) {
      crc ^= buffer[i] & 0xFF; // XOR byte into least sig. byte of crc

      for (int j = 8; j != 0; j--) {
        // Loop over each bit
        if ((crc & 0x0001) != 0) {
          // If the LSB is set
          crc >>= 1; // Shift right and XOR 0xA001
          crc ^= 0xA001;
        } else {
          // Else LSB is not set
          crc >>= 1; // Just shift right
        }
      }
    }

    return crc;
  }

  /// Verifies the Modbus CRC16 for the given buffer.
  /// [buffer] The data to check.
  /// [length] The length of the packet to check (including CRC bytes).
  /// Returns true if the CRC is valid.
  static bool compareCrc16Modbus(List<int> buffer, int length) {
    if (buffer.length < length || length < 2) return false;

    int crc = 0xFFFF;

    // Calculate CRC for data excluding the last 2 CRC bytes
    for (int i = 0; i < length - 2; i++) {
      crc ^= buffer[i] & 0xFF;

      for (int j = 8; j != 0; j--) {
        if ((crc & 0x0001) != 0) {
          crc >>= 1;
          crc ^= 0xA001;
        } else {
          crc >>= 1;
        }
      }
    }

    // Modbus CRC is Little Endian: Low Byte, High Byte
    // The calculated CRC is in `crc` variable.
    // Low byte of calculated CRC: crc & 0xFF
    // High byte of calculated CRC: crc >> 8

    // The packet's CRC bytes are at buffer[length - 2] (Low) and buffer[length - 1] (High)
    // C# Reference:
    // return ((buffer[length - 1] == (l_uinCrc16 >> 8)) &&
    //         (buffer[length - 2] == (l_uinCrc16 & 0xFF)));

    return (buffer[length - 1] == (crc >> 8)) &&
        (buffer[length - 2] == (crc & 0xFF));
  }
}
