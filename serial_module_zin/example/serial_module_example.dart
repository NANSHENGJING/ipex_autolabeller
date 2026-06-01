import 'dart:async';
import 'package:serial_module_zin/serial_module_zin.dart';

// Note: Ensure that your platform supports the serial port you try to open.
// Replace 'COM3' or '/dev/ttyUSB0' with your actual connected serial port.
const String testPortName = 'COM1';

void main() async {
  print('=== Serial Module Zin Example ===\n');

  // 1. Get the singleton SerialManager instance
  final serialManager = SerialManager();

  // 2. Create a SerialConfig for the device
  final config = SerialConfig(
    portName: testPortName,
    baudRate: 9600,
    dataBits: 8,
    stopBits: 1,
    parity: 0, // None parity
    readTimeout: 1000, // 1 second read timeout
    writeTimeout: 1000, // 1 second write timeout
    retryCount: 2,
  );

  final deviceName = 'ScaleDevice';

  // 3. Register the device configuration via SerialManager
  print('1. Registering device "$deviceName" on port: $testPortName');
  await serialManager.registerDevice(deviceName, config);

  // 4. Retrieve the device instance from the manager
  final device = serialManager.getDevice(deviceName);
  if (device == null) {
    print('Failed to register device.');
    return;
  }

  // Optional: Listen to debug logs for the device
  device.onDebugLog = (message) {
    print('[DEBUG] $message');
  };

  try {
    // 5. Open the serial port
    print('2. Opening serial port...');
    // NOTE: This will throw an exception if the port does not exist or is occupied.
    // Uncomment the next line when testing with a real port!
    // await device.open();

    if (device.isOpen) {
      print('3. Port opened successfully.\n');

      // 6. Use one of the functions from serial_device.dart
      // Example 1: Getting a weight from a CAS scale
      print('--- Example: Getting Weight from CAS Scale ---');
      try {
        final weight = await device.getWeight(ScaleType.CAS, timeout: 2000);
        print('Weight Received: $weight');
      } on TimeoutException {
        print('Timeout: No weight data received within 2 seconds.');
      } catch (e) {
        print('Error reading weight: $e');
      }

      // Example 2: Getting voltage level
      print('\n--- Example: Getting Voltage Level ---');
      try {
        final voltageLevel = await device.getVoltageLevel(
          0.0,
          5.0,
          timeout: 2000,
        );
        print('Voltage Percentage: $voltageLevel%');
      } on TimeoutException {
        print('Timeout: No voltage data received within 2 seconds.');
      } catch (e) {
        print('Error reading voltage: $e');
      }

      // 7. Close the device
      print('\n4. Closing serial port...');
      await device.close();
      print('Port closed.\n');
    } else {
      print(
        '-> Port is currently not opened strictly for this simulated run.\n-> Uncomment `await device.open();` with your real hardware port to test it properly.\n',
      );
    }
  } catch (e) {
    print('Error while operating on serial port: $e');
  } finally {
    // 8. Clean up all devices in manager
    print('5. Cleaning up SerialManager...');
    await serialManager.disposeAll();
    print('Done.');
  }
}
