import 'dart:async';
import 'dart:collection';
import 'serial_device.dart';
import 'serial_config.dart';

/// Singleton class to manage multiple serial devices efficiently.
class SerialManager {
  // Private constructor
  SerialManager._internal();

  // Single instance
  static final SerialManager _instance = SerialManager._internal();

  // Factory constructor for access
  factory SerialManager() => _instance;

  // Internal map of devices
  final Map<String, SerialDevice> _devices = {};

  // Map to store last used configuration for each device ID
  final Map<String, SerialConfig> _savedConfigs = {};

  /// Returns an unmodifiable view of registered devices.
  UnmodifiableMapView<String, SerialDevice> get devices =>
      UnmodifiableMapView(_devices);

  /// Gets the saved configuration for a device ID, if any.
  SerialConfig? getSavedConfig(String name) => _savedConfigs[name];

  /// Saves a configuration for a device ID.
  void saveConfig(String name, SerialConfig config) {
    _savedConfigs[name] = config;
  }

  // Stream to notify when a device is registered/updated
  final _deviceRegistryController = StreamController<String>.broadcast();
  Stream<String> get onDeviceRegistered => _deviceRegistryController.stream;

  /// Registers or updates a device configuration.
  /// If a device with [name] already exists, it is closed and replaced if config changed.
  Future<void> registerDevice(String name, SerialConfig config) async {
    if (_devices.containsKey(name)) {
      final existingDevice = _devices[name]!;
      // Simple check: if config is different, re-create.
      // (Assuming profound config changes require re-open)
      // For now, we always replace to be safe.
      await existingDevice.close();
      _devices.remove(name);
    }

    final newDevice = SerialDevice(config);
    _devices[name] = newDevice;
    _deviceRegistryController.add(name);
  }

  /// Retrieves a registered device by name.
  SerialDevice? getDevice(String name) {
    return _devices[name];
  }

  /// Retrieves the port name associated with a device ID.
  String getPortName(String name) {
    return _devices[name]?.config.portName ??
        _savedConfigs[name]?.portName ??
        'Unknown';
  }

  /// Unregisters and closes a device.
  Future<void> unregisterDevice(String name) async {
    if (_devices.containsKey(name)) {
      await _devices[name]!.close();
      _devices.remove(name);
    }
  }

  /// Closes all devices and clears the registry.
  Future<void> disposeAll() async {
    for (var device in _devices.values) {
      await device.close();
    }
    _devices.clear();
  }
}
