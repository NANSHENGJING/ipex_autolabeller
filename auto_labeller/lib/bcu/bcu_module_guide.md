# BCU Module Usage Guide

This guide explains how to integrate the modularized BCU logic into other Flutter applications. The BCU module is an extension of the PI module that supports routing commands via a Branch Control Unit (BCU).

## 1. Module Structure

The BCU module is organized under the `lib/bcu` directory.

```
lib/
└── bcu/
    ├── controllers/
    │   └── bcu_controller.dart              # Business logic (indicatorOn with BCU ID)
    ├── models/
    │   └── bcu_model.dart                   # Data models and Enums
    └── services/
        └── bcu/
            ├── global_bcu.dart              # Singleton instance accessor
            ├── bcu_service.dart             # Core service logic
            ├── protocol/
            │   └── bcu_protocol.dart        # Packet creation with BCU Headers
            └── transport/
                ├── bcu_transport.dart       # Interface
                ├── android_usb_transport.dart
                └── desktop_serial_transport.dart
```

## 2. Dependencies

Same as PI module. Add to `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_libserialport: ^0.5.0  # Desktop
  usb_serial: ^0.5.2             # Android
```

> **Note**: External logger dependency exists (Search for `AppLogger`).

## 3. Platform Setup

Same as PI module (Android USB permissions, Windows DLLs).

## 4. Usage Example

### Step 1: Initialization

Initialize the singleton `globalBcuService` once.

```dart
import 'dart:io';
import 'lib/bcu/services/bcu/global_bcu.dart';
import 'lib/bcu/services/bcu/bcu_service.dart';
import 'lib/bcu/services/bcu/transport/android_usb_transport.dart';
import 'lib/bcu/services/bcu/transport/desktop_serial_transport.dart';

Future<void> initBcuConnection(String portName) async {
  if (globalBcuService != null) return;

  BcuTransport transport;
  if (Platform.isAndroid || Platform.isIOS) {
    transport = BcuAndroidUsbTransport(portName);
  } else {
    transport = BcuDesktopSerialTransport(portName);
  }

  globalBcuService = BcuService(transport);
  await globalBcuService!.initialize();
}
```

### Step 2: Controlling Indicators via BCU

Use `BcuController` to send commands. Notice the `bcuId` parameter.

```dart
import 'lib/bcu/services/bcu/global_bcu.dart';
import 'lib/bcu/controllers/bcu_controller.dart';
import 'lib/bcu/models/bcu_model.dart';

class MyPickingScreen {
  final BcuController _controller = BcuController(globalBcuService!);

  Future<void> lightOn(int bcuId, int piId) async {
    bool success = await _controller.indicatorOn(
      bcuId: bcuId,      // Target BCU ID
      piId: piId,        // Target Indicator ID
      command: BcuCommand.f, 
      lampFlash: false,
      lampGreen: true,
      lampRed: false,
      data: "1234",
    );
  }
}
```

## 5. Key Differences from PI Module

- **Protocol**: Wraps commands with `[STX][BCUID]...` headers.
- **Controller**: Methods require `bcuId` in addition to `piId`.
- **Model**: Uses `BcuCommand`, `BcuStatus` (structurally similar to PI).
