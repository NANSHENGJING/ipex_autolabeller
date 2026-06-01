// ignore_for_file: constant_identifier_names

/// Configuration class for Serial Port settings.
class SerialConfig {
  /// The name of the COM port (e.g., "COM1", "/dev/ttyUSB0").
  final String portName;

  /// The baud rate (e.g., 9600, 115200).
  final int baudRate;

  /// The number of data bits (usually 8).
  final int dataBits;

  /// The number of stop bits (1 or 2).
  final int stopBits;

  /// The parity check (0: None, 1: Odd, 2: Even, etc.).
  /// Using integer to map to libserialport constants easier if needed,
  /// or we can use an enum. For simplicity, let's use int and document it.
  /// 0: None, 1: Odd, 2: Even, 3: Mark, 4: Space
  final int parity;

  /// Timeout for read operations in milliseconds.
  final int readTimeout;

  /// Timeout for write operations in milliseconds.
  final int writeTimeout;

  /// Number of retries for sending commands.
  final int retryCount;

  /// Delay between retries in milliseconds.
  final int retryDelay;

  const SerialConfig({
    required this.portName,
    this.baudRate = 9600,
    this.dataBits = 8,
    this.stopBits = 1,
    this.parity = 0, // None
    this.readTimeout = 10000,
    this.writeTimeout = 10000,
    this.retryCount = 3,
    this.retryDelay = 100,
  });

  /// Creates a copy of this configuration with the given fields replaced with the new values.
  SerialConfig copyWith({
    String? portName,
    int? baudRate,
    int? dataBits,
    int? stopBits,
    int? parity,
    int? readTimeout,
    int? writeTimeout,
    int? retryCount,
    int? retryDelay,
  }) {
    return SerialConfig(
      portName: portName ?? this.portName,
      baudRate: baudRate ?? this.baudRate,
      dataBits: dataBits ?? this.dataBits,
      stopBits: stopBits ?? this.stopBits,
      parity: parity ?? this.parity,
      readTimeout: readTimeout ?? this.readTimeout,
      writeTimeout: writeTimeout ?? this.writeTimeout,
      retryCount: retryCount ?? this.retryCount,
      retryDelay: retryDelay ?? this.retryDelay,
    );
  }

  @override
  String toString() {
    return 'SerialConfig(portName: $portName, baudRate: $baudRate, dataBits: $dataBits, stopBits: $stopBits, parity: $parity)';
  }
}
