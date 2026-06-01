import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:serial_module_zin/serial_module_zin.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../util/encrypted_preferences.dart';
import '../../util/logger.dart';
import '../../util/service/device_service.dart';
import '../dialogs/message_dialog.dart';

class DeviceSettingData {
  DeviceSettingData({
    required this.id,
    required this.label,
    this.useDevice = false,
    this.portName,
    this.baudRate = 9600,
    this.parity = 0,
    this.requiresSlaveId = false,
    this.slaveId = 1,
    this.requiresVoltageRange = false,
    this.minVoltage = 10.3,
    this.maxVoltage = 13.4,
  });
  String id;
  String label;
  bool useDevice;
  String? portName;
  int baudRate;
  int parity;
  bool requiresSlaveId;
  int slaveId;
  bool requiresVoltageRange;
  double minVoltage;
  double maxVoltage;
}

class PeripheralDeviceDialog extends StatefulWidget {
  const PeripheralDeviceDialog({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PeripheralDeviceDialogState createState() => _PeripheralDeviceDialogState();
}

class _PeripheralDeviceDialogState extends State<PeripheralDeviceDialog> {
  List<String> availablePorts = [];
  String statusMessage = "대기 중...";

  final List<int> baudRateOptions = [9600, 14400, 19200, 38400, 57600, 115200];
  final Map<int, String> parityOptions = {
    0: 'None',
    1: 'Odd',
    2: 'Even',
    3: 'Mark',
    4: 'Space',
  };

  late List<DeviceSettingData> devices;

  @override
  void initState() {
    super.initState();
    devices = [
      DeviceSettingData(id: 'plc', label: 'PLC', baudRate: 19200),
      DeviceSettingData(
        id: 'scale',
        label: '저울 (Scale)',
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 1,
      ),
      DeviceSettingData(
        id: 'sgn',
        label: 'SGN-M',
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 0,
      ),
      DeviceSettingData(
        id: 'voltage',
        label: '전압 (Voltage)',
        baudRate: 9600,
        requiresVoltageRange: true,
        minVoltage: 10.3,
        maxVoltage: 13.4,
      ),
      DeviceSettingData(
        id: 'curtain1',
        label: 'Curtain Sensor 1',
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 1,
      ),
      DeviceSettingData(
        id: 'curtain2',
        label: 'Curtain Sensor 2',
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 2,
      ),
    ];
    _getAvailablePorts();
    _loadConfigurations();
  }

  void _getAvailablePorts() {
    try {
      availablePorts = SerialPort.availablePorts;
    } catch (e) {
      AppLogger.e('Failed to get ports: $e');
    }
  }

  Future<void> _loadConfigurations() async {
    final loadedUsedPorts = <String>{};

    for (var device in devices) {
      final useDevice =
          await EncryptedPreferences.getDecryptedBool('${device.id}_use') ?? false;
      final portName = await EncryptedPreferences.getDecryptedString('${device.id}_port');
      final baudRate =
          await EncryptedPreferences.getDecryptedInt('${device.id}_baud') ??
          device.baudRate;
      final parity =
          await EncryptedPreferences.getDecryptedInt('${device.id}_parity') ??
          device.parity;
      final slaveId =
          await EncryptedPreferences.getDecryptedInt('${device.id}_slave') ??
          device.slaveId;
      final minVoltage =
          await EncryptedPreferences.getDecryptedDouble('${device.id}_min_v') ??
          device.minVoltage;
      final maxVoltage =
          await EncryptedPreferences.getDecryptedDouble('${device.id}_max_v') ??
          device.maxVoltage;

      setState(() {
        device.useDevice = useDevice;
        device.portName = (portName != null && portName.isNotEmpty) ? portName : null;

        // 저장된 설정 로드 시, 이미 활성화된 다른 장비가 포트를 점유하고 있으면 초기화
        if (device.useDevice && device.portName != null) {
          if (loadedUsedPorts.contains(device.portName)) {
            device.portName = null;
          } else {
            loadedUsedPorts.add(device.portName!);
          }
        }

        device.baudRate = baudRate;
        device.parity = parity;
        device.slaveId = slaveId;
        device.minVoltage = minVoltage;
        device.maxVoltage = maxVoltage;
      });
    }

    if (mounted) {
      setState(() {
        statusMessage = "설정 불러오기 완료";
      });
    }
  }

  Future<void> _saveConfigurations() async {
    // Check for port duplicates among enabled devices
    final usedPorts = <String>{};
    for (var device in devices) {
      if (device.useDevice && device.portName != null && device.portName!.isNotEmpty) {
        if (usedPorts.contains(device.portName)) {
          if (mounted) {
            MessageDialog().showErrorDialog(
              context,
              '포트 중복 오류',
              '${device.portName} 포트가 중복으로 설정되었습니다.\n각 장비는 고유한 포트를 사용해야 합니다.',
            );
          }
          return; // Stop saving
        }
        usedPorts.add(device.portName!);
      }
    }

    for (var device in devices) {
      await EncryptedPreferences.setEncryptedBool('${device.id}_use', device.useDevice);
      await EncryptedPreferences.setEncryptedString(
        '${device.id}_port',
        device.portName ?? '',
      );
      await EncryptedPreferences.setEncryptedInt('${device.id}_baud', device.baudRate);
      await EncryptedPreferences.setEncryptedInt('${device.id}_parity', device.parity);
      await EncryptedPreferences.setEncryptedInt('${device.id}_slave', device.slaveId);
      await EncryptedPreferences.setEncryptedDouble(
        '${device.id}_min_v',
        device.minVoltage,
      );
      await EncryptedPreferences.setEncryptedDouble(
        '${device.id}_max_v',
        device.maxVoltage,
      );

      if (device.useDevice && device.portName != null && device.portName!.isNotEmpty) {
        if (device.id == 'plc') {
          // plcService 사용
          plcService.init(portName: device.portName!, baudRate: device.baudRate);
          statusMessage = "PLC 설정 갱신됨: ${device.portName}";
        } else {
          // serialManager 사용
          final config = SerialConfig(
            portName: device.portName!,
            baudRate: device.baudRate,
            parity: device.parity,
          );
          await serialManager.registerDevice(device.id, config);
        }
      } else {
        // 비활성화 시 등록 해제 시도
        if (device.id == 'plc') {
          plcService.close();
        } else {
          await serialManager.unregisterDevice(device.id);
        }
      }
    }

    if (mounted) {
      MessageDialog().showErrorDialog(
        context,
        AppLocalizations.of(context)?.saveComplete ?? '저장 완료',
        '모든 장비 설정이 저장되었습니다.',
      );
    }
  }

  Future<void> _testConnection(DeviceSettingData device) async {
    if (device.portName == null || device.portName!.isEmpty) {
      _showSnack('${device.label} 포트가 선택되지 않았습니다.');
      return;
    }

    try {
      if (device.id == 'plc') {
        plcService.init(portName: device.portName!, baudRate: device.baudRate);
        final bool success = plcService.open();
        if (success) {
          _showSnack('${device.label} 연결 성공');
          plcService.close(); // 테스트 후 포트 닫기
        } else {
          _showSnack('${device.label} 연결 실패');
        }
      } else if (device.id == 'scale') {
        _testScale(device);
      } else if (device.id == 'voltage') {
        _testVoltage(device);
      } else if (device.id == 'sgn') {
        _testSgnM(device);
      } else if (device.id.contains('curtain')) {
        _testCurtainSensor(device);
      } else {
        final tempPort = SerialPort(device.portName!);
        if (tempPort.openReadWrite()) {
          final config =
              SerialPortConfig()
                ..baudRate = device.baudRate
                ..bits = 8
                ..stopBits = 1
                ..parity = device.parity;
          tempPort.config = config;
          _showSnack('${device.label} 포트 열기 성공');
          tempPort.close();
        } else {
          _showSnack('${device.label} 포트 열기 실패');
        }
        tempPort.dispose();
      }
    } catch (e) {
      _showSnack('${device.label} 오류: $e');
    }
  }

  Future<void> _testScale(DeviceSettingData device) async {
    try {
      SerialDevice? scaleDevice = SerialManager().getDevice(device.id);
      if (scaleDevice == null) {
        final config = SerialConfig(
          portName: device.portName!,
          baudRate: device.baudRate,
          dataBits: 8,
          stopBits: 1,
          parity: device.parity,
        );

        serialManager.registerDevice(device.id, config);
        scaleDevice = SerialManager().getDevice(device.id);
      }

      if (scaleDevice != null && !scaleDevice.isOpen) {
        scaleDevice.open();
        _showSnack('${scaleDevice.config.portName} 연결: ${scaleDevice.isOpen}');
      }

      final int slaveId = device.slaveId;
      final double weight = await scaleDevice!.getWeight(
        ScaleType.CAS,
        slaveId: slaveId,
        timeout: 10000,
      );
      final double gWeight = weight * 1000;
      final int gWeightInt = gWeight.toInt();
      _showSnack('${device.label} 무게: $gWeightInt g');
    } catch (e) {
      _showSnack('${device.label} 오류: $e');
    }
  }

  Future<void> _testSgnM(DeviceSettingData device) async {
    try {
      SerialDevice? sgnMDevice = SerialManager().getDevice(device.id);
      if (sgnMDevice == null) {
        final config = SerialConfig(
          portName: device.portName!,
          baudRate: device.baudRate,
          dataBits: 8,
          stopBits: 1,
          parity: device.parity,
        );

        serialManager.registerDevice(device.id, config);
        sgnMDevice = SerialManager().getDevice(device.id);
      }

      if (sgnMDevice != null && !sgnMDevice.isOpen) {
        sgnMDevice.open();
        _showSnack('${sgnMDevice.config.portName} 연결: ${sgnMDevice.isOpen}');
      }

      final int slaveId = device.slaveId;
      await sgnMDevice!.setSgnMValue(slaveId.toString(), '88888', timeout: 10000);
      await sgnMDevice.setSgnMDot(slaveId.toString(), '1', timeout: 1000);
      await sgnMDevice.setSgnMDot(slaveId.toString(), '2', timeout: 1000);
      await sgnMDevice.setSgnMDot(slaveId.toString(), '3', timeout: 1000);
      await sgnMDevice.setSgnMDot(slaveId.toString(), '4', timeout: 1000);
      await sgnMDevice.setSgnMDot(slaveId.toString(), '5', timeout: 1000);
      await sgnMDevice.setSgnMFlash(slaveId.toString(), '0', timeout: 1000);
      _showSnack('${device.label} 값: 8.8.8.8.8.');
    } catch (e) {
      _showSnack('${device.label} 오류: $e');
    }
  }

  Future<void> _testVoltage(DeviceSettingData device) async {
    try {
      SerialDevice? voltageDevice = SerialManager().getDevice(device.id);
      if (voltageDevice == null) {
        final config = SerialConfig(
          portName: device.portName!,
          baudRate: device.baudRate,
          dataBits: 8,
          stopBits: 1,
          parity: device.parity,
        );

        serialManager.registerDevice(device.id, config);
        voltageDevice = SerialManager().getDevice(device.id);
      }

      if (voltageDevice != null && !voltageDevice.isOpen) {
        voltageDevice.open();
        _showSnack('${voltageDevice.config.portName} 연결: ${voltageDevice.isOpen}');
      }

      final int voltage = await voltageDevice!.getVoltageLevel(
        device.minVoltage,
        device.maxVoltage,
        timeout: 10000,
      );
      _showSnack('${device.label} 전압: $voltage %');
    } catch (e) {
      _showSnack('${device.label} 오류: $e');
    }
  }

  Future<void> _testCurtainSensor(DeviceSettingData device) async {
    try {
      SerialDevice? curtainSensorDevice = SerialManager().getDevice(device.id);
      if (curtainSensorDevice == null) {
        final config = SerialConfig(
          portName: device.portName!,
          baudRate: device.baudRate,
          dataBits: 8,
          stopBits: 1,
          parity: device.parity,
        );

        serialManager.registerDevice(device.id, config);
        curtainSensorDevice = SerialManager().getDevice(device.id);
      }

      if (curtainSensorDevice != null && !curtainSensorDevice.isOpen) {
        curtainSensorDevice.open();
        _showSnack(
          '${curtainSensorDevice.config.portName} 연결: ${curtainSensorDevice.isOpen}',
        );
      }

      final int slaveId = device.slaveId;
      final List<bool> sensors = await curtainSensorDevice!.getCurtainSensor(
        0x03,
        2,
        4,
        slaveId: slaveId,
        timeout: 10000,
      );
      _showSnack('${device.label} : ${sensors.map((e) => e ? '1' : '0').join()}');
    } catch (e) {
      _showSnack('${device.label} 오류: $e');
    }
  }

  void _showSnack(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(milliseconds: 500)),
      );
    }
  }

  Widget _buildDeviceRow(DeviceSettingData device) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.9),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            // mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 200,
                height: 50,
                child: Text(
                  device.label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                width: 100,
                alignment: Alignment.center,
                child: CupertinoSwitch(
                  value: device.useDevice,
                  onChanged: (val) {
                    setState(() {
                      device.useDevice = val;
                      // 스위치를 켤 때, 이 장치에 설정된 포트가 이미 다른 '사용 중'인 장치에서 쓰이고 있다면 포트 선택을 초기화 처리합니다.
                      if (val == true && device.portName != null) {
                        final bool isPortInUse = devices.any(
                          (d) =>
                              d.useDevice &&
                              d.id != device.id &&
                              d.portName == device.portName,
                        );
                        if (isPortInUse) {
                          device.portName = null;
                        }
                      }
                    });
                  },
                  activeTrackColor: AppTheme.primaryColor,
                ),
              ),
              if (device.useDevice) ...[
                SizedBox(
                  width: 180,
                  // flex: 1,
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Port',
                      border: OutlineInputBorder(),
                    ),
                    initialValue:
                        availablePorts.contains(device.portName) ? device.portName : null,
                    items:
                        availablePorts.map((port) {
                          final bool isUsed = devices.any(
                            (d) => d.useDevice && d.id != device.id && d.portName == port,
                          );
                          return DropdownMenuItem(
                            value: port, // 중복 null 오류 방지를 위해 원래 값 유지
                            enabled: !isUsed,
                            child: Text(
                              isUsed ? '$port (사용중)' : port,
                              style: TextStyle(
                                color: isUsed ? Colors.grey : AppTheme.black,
                              ),
                            ),
                          );
                        }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => device.portName = val);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'BaudRate',
                      border: OutlineInputBorder(),
                    ),
                    initialValue:
                        baudRateOptions.contains(device.baudRate)
                            ? device.baudRate
                            : 9600,
                    items:
                        baudRateOptions
                            .map(
                              (baud) =>
                                  DropdownMenuItem(value: baud, child: Text('$baud')),
                            )
                            .toList(),
                    onChanged: (val) => setState(() => device.baudRate = val ?? 9600),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 110,
                  child: DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'Parity',
                      border: OutlineInputBorder(),
                    ),
                    initialValue:
                        parityOptions.containsKey(device.parity) ? device.parity : 0,
                    items:
                        parityOptions.entries
                            .map(
                              (entry) => DropdownMenuItem(
                                value: entry.key,
                                child: Text(entry.value),
                              ),
                            )
                            .toList(),
                    onChanged: (val) => setState(() => device.parity = val ?? 0),
                  ),
                ),
                const SizedBox(width: 10),
                if (device.requiresSlaveId) ...[
                  SizedBox(
                    width: 80,
                    child: DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: 'ID',
                        border: OutlineInputBorder(),
                      ),
                      initialValue: device.slaveId,
                      items:
                          List.generate(32, (index) => index)
                              .map(
                                (id) => DropdownMenuItem(value: id, child: Text('$id')),
                              )
                              .toList(),
                      onChanged: (val) => setState(() => device.slaveId = val ?? 1),
                    ),
                  ),
                ],
                if (device.requiresVoltageRange) ...[
                  SizedBox(
                    width: 90,
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Min (V)',
                        border: OutlineInputBorder(),
                      ),
                      initialValue: device.minVoltage.toString(),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (val) {
                        device.minVoltage = double.tryParse(val) ?? 10.3;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 90,
                    child: TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Max (V)',
                        border: OutlineInputBorder(),
                      ),
                      initialValue: device.maxVoltage.toString(),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (val) {
                        device.maxVoltage = double.tryParse(val) ?? 13.4;
                      },
                    ),
                  ),
                ],
                const Spacer(),
                ElevatedButton(
                  onPressed: () => _testConnection(device),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  ),
                  child: const Text(
                    'Test',
                    style: TextStyle(color: AppTheme.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Dialog(
      backgroundColor: AppTheme.primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        side: const BorderSide(color: AppTheme.white, width: AppTheme.borderNormal),
      ),
      child: Container(
        width: 960,
        height: 768,
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Text(
              localizations?.piSettings ?? 'Peripheral Settings',
              style: AppTheme.textHeadline,
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  return _buildDeviceRow(devices[index]);
                },
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.white,
                    overlayColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  onPressed: _saveConfigurations,
                  child: Text(
                    localizations?.apply ?? 'Apply',
                    style: AppTheme.textMedium,
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.white,
                    overlayColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    localizations?.close ?? 'Close',
                    style: AppTheme.textMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
