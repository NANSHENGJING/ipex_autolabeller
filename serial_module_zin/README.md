# Serial Module for Flutter Desktop

A robust serial communication module for Flutter desktop applications, built on `flutter_libserialport`. This package provides a reliable foundation for integrating serial devices (like scales, printers, or PLCs) into your Flutter desktop app.

## Features

- **Device Discovery**: Automatically scan and list available serial ports.
- **Port Management**: Open, close, and configure serial ports with ease.
- **Data Handling**: Send and receive data as `Uint8List`.
- **Error Handling**: Comprehensive error management for common serial communication issues.
- **CRC Calculation**: Built-in CRC-16/MODBUS utility for data integrity.

## Getting Started

### Prerequisites

- Flutter SDK 3.18.0 or higher.
- Desktop support enabled (Windows, macOS, Linux).

### Installation

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_libserialport: ^0.6.0
```

Then run `flutter pub get`.

## Usage

### 1. Initialize the Manager

First, create an instance of `SerialManager`.

```dart
import 'package:serial_module_zin/serial_module_zin.dart';

final manager = SerialManager();
```

### 2. List Available Ports

Scan for serial ports on the system.

```dart
List<SerialDevice> ports = manager.scanPorts();
print('Found ${ports.length} ports');
```

### 3. Open a Port

Open a connection to a specific port with the desired configuration.

```dart
final port = ports.first;

// Configure the port
port.baudRate = 9600;
port.dataBits = 8;
port.parity = Parity.none;
port.stopBits = 1;
port.timeout = const Duration(seconds: 5);

// Open the port
if (await port.open()) {
  print('Port opened successfully');
} else {
  print('Failed to open port');
}
```

### 4. Send and Receive Data

Use the `read` and `write` methods to communicate with the device.

```dart
// Send data
final dataToSend = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x01, 0x84, 0x0A]);
await port.write(dataToSend);

// Read response
final response = await port.read();
if (response != null) {
  print('Received: ${response.toHex()}');
}
```

### 5. Close the Port

Always close the port when you are done.

```dart
await port.close();
```

## CRC Utility

The package includes a utility for calculating CRC-16/MODBUS checksums.

```dart
import 'package:serial_module_zin/crc_utils.dart';

final data = Uint8List.fromList([0x01, 0x03, 0x00, 0x00, 0x00, 0x01]);
final crc = CrcUtils.calculateModbusCrc(data);
print('CRC: ${crc.toHex()}'); // e.g., "840A"
```

## Example

For a complete working example, please refer to the `example` directory in the repository.

## Troubleshooting

- **Port not found**: Ensure you have the necessary permissions to access serial ports on your operating system.
- **Permission errors**: On Linux, you might need to add your user to the `dialout` group (`sudo usermod -a -G dialout $USER`).
- **Windows**: Ensure the correct drivers are installed for your USB-to-Serial adapter.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.