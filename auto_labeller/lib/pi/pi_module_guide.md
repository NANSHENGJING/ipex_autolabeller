# Picking Indicator (PI) Module Usage Guide

This guide explains how to integrate the modularized Picking Indicator (PI) logic into other Flutter applications.

## 1. Module Structure

The PI module is organized into the following structure under the `lib/pi` directory. To use it in a new project, simply copy the entire `pi` folder into your project's `lib` directory.

```
lib/
└── pi/
    ├── controllers/
    │   └── indicator_controller.dart        # Business logic for PI commands (On/Off/Query)
    ├── models/
    │   └── picking_indicator_model.dart     # Data models and Enums (PiCommand, CommRslt)
    └── services/
        └── picking_indicator/
            ├── global_picking_indicator.dart # Singleton instance accessor
            ├── picking_indicator_service.dart # Core service logic (Transaction management)
            ├── protocol/
            │   └── picking_indicator_protocol.dart # Packet parsing/creation logic
            └── transport/
                ├── picking_indicator_transport.dart # Interface
                ├── android_usb_transport.dart       # Android USB implementation
                └── desktop_serial_transport.dart    # Windows/Desktop Serial implementation
```

## 2. Dependencies

Add the following dependencies to your `pubspec.yaml` to support both Android and Desktop environments:

```yaml
dependencies:
  flutter:
    sdk: flutter

  # For Desktop (Windows/Linux/macOS) Serial Comm
  flutter_libserialport: ^0.5.0 (or latest)

  # For Android USB Serial Comm
  usb_serial: ^0.5.2 (or latest)
```

> **Attention - External Logging Dependency**: The module currently uses `../../util/logger.dart` (or `../../../util/logger.dart` depending on file depth) for logging. 
> When moving this module to a new project:
> 1. Ensure you have a compatible `AppLogger` class.
> 2. Or, search for `AppLogger.d` in the module files and replace them with `debugPrint` or your own logger.

## 3. Platform Setup (Permissions)

### Android (`android/app/src/main/AndroidManifest.xml`)
Add USB permissions for `usb_serial`.

```xml
<intent-filter>
    <action android:name="android.hardware.usb.action.USB_DEVICE_ATTACHED" />
</intent-filter>
```

### Windows
Ensure the necessary DLLs for `flutter_libserialport` are included during build.

## 4. Usage Example

### Step 1: Initialization

Initialize the singleton service once.

```dart
import 'dart:io';
import 'lib/pi/services/picking_indicator/global_picking_indicator.dart';
import 'lib/pi/services/picking_indicator/picking_indicator_service.dart';
import 'lib/pi/services/picking_indicator/transport/android_usb_transport.dart';
import 'lib/pi/services/picking_indicator/transport/desktop_serial_transport.dart';

Future<void> initPiConnection(String portName) async {
  // 1. Check if already initialized
  if (globalPickingIndicatorService != null) return;

  // 2. Select Transport based on Platform
  PickingIndicatorTransport transport;
  if (Platform.isAndroid || Platform.isIOS) {
    transport = AndroidUsbTransport(portName);
  } else {
    transport = DesktopSerialTransport(portName);
  }

  // 3. Create Service
  globalPickingIndicatorService = PickingIndicatorService(transport);

  // 4. Initialize (Connect)
  await globalPickingIndicatorService!.initialize();
}
```

### Step 2: Controlling Indicators

Use `IndicatorController` to send commands.

```dart
import 'lib/pi/services/picking_indicator/global_picking_indicator.dart';
import 'lib/pi/controllers/indicator_controller.dart';

class MyPickingScreen {
  // Use Global Singleton
  final IndicatorController _controller = IndicatorController(globalPickingIndicatorService!);

  Future<void> lightOn(int cellIndex) async {
    bool success = await _controller.indicatorOn(
      cellIndex, // PI ID
      70,        // Command 'F'
      false,     // Flash
      true,      // Green
      false,     // Red
      "12",      // Display Text
    );
  }
}
```

## 5. Key Features

- **Self-Contained**: The entire logic resides in `lib/pi`. simpler to copy/paste.
- **Singleton Pattern**: Prevents port conflicts.
- **Cross-Platform**: Works on Android and Desktop.
