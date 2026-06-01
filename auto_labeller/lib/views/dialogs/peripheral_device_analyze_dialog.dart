import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:serial_module_zin/serial_module_zin.dart';

import '../../bcu/controllers/bcu_controller.dart';
import '../../bcu/models/bcu_model.dart';
import '../../bcu/services/bcu/bcu_service.dart';
import '../../bcu/services/bcu/global_bcu.dart';
import '../../bcu/services/bcu/transport/desktop_serial_transport.dart' as bcu_desktop;
import '../../pi/controllers/indicator_controller.dart';
import '../../pi/models/picking_indicator_model.dart';
import '../../pi/services/picking_indicator/global_picking_indicator.dart';
import '../../pi/services/picking_indicator/picking_indicator_service.dart';
import '../../pi/services/picking_indicator/transport/desktop_serial_transport.dart'
    as pi_desktop;
import '../../theme/app_theme.dart';
import '../../util/encrypted_preferences.dart';
import '../../util/service/common_port_service.dart';
// Removed unused imports

import '../../util/service/device_service.dart';
import '../../util/service/serial_port_service.dart' hide plcService, serialManager;

enum DeviceCategory { pi, bcu, scanner, peripheral }

class AnalyzeDeviceData {
  AnalyzeDeviceData({
    required this.id,
    required this.label,
    required this.category,
    this.useDevice = false,
    this.portName,
    this.baudRate = 9600,
    this.parity = 0,
    this.requiresSlaveId = false,
    this.slaveId = 1,
    this.requiresVoltageRange = false,
    this.minVoltage = 10.3,
    this.maxVoltage = 13.4,
    this.testSuccess = false,
  });
  String id;
  String label;
  DeviceCategory category;
  bool useDevice;
  String? portName;
  int baudRate;
  int parity;
  bool requiresSlaveId;
  int slaveId;
  bool requiresVoltageRange;
  double minVoltage;
  double maxVoltage;
  bool testSuccess;
}

class PeripheralDeviceAnalyzeDialog extends StatefulWidget {
  const PeripheralDeviceAnalyzeDialog({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PeripheralDeviceAnalyzeDialogState createState() =>
      _PeripheralDeviceAnalyzeDialogState();
}

class _PeripheralDeviceAnalyzeDialogState extends State<PeripheralDeviceAnalyzeDialog> {
  final TextEditingController logController = TextEditingController();
  List<AnalyzeDeviceData> devices = [];
  final Map<String, bool> _activeTests = {};

  StreamSubscription<String>? _scanDataSubscription1;
  StreamSubscription<String>? _scanDataSubscription2;

  CommonPortService scannerPortService1 = CommonPortService();
  CommonPortService scannerPortService2 = CommonPortService();

  final String charStx = utf8.decode([0x02]);
  final String charEtx = utf8.decode([0x03]);

  String testScannerData1 = '8809388466253';
  String testScannerData2 = '8809388466253';
  String scannedData1 = '';
  String scannedData2 = '';

  @override
  void initState() {
    super.initState();
    _initScannerServices();
    _initializeDevices();
    _loadConfigurations();
  }

  void _initScannerServices() {
    scannerPortService1 = serialPortService;
    scannerPortService2 = serialPortService2;

    _scanDataSubscription1 = scannerPortService1.scannedDataStream.listen(
      (line) {
        if (mounted) {
          _addLog(
            '[SCANNER 1] ${line.replaceAll(charStx, '<STX>').replaceAll(charEtx, '<ETX>')}',
          );
          scannedData1 = line;
        }
      },
      onError: (error) {
        if (mounted) {
          _addLog('[SCANNER 1 Error] $error');
        }
      },
    );

    _scanDataSubscription2 = scannerPortService2.scannedDataStream.listen(
      (line) {
        if (mounted) {
          _addLog(
            '[SCANNER 2] ${line.replaceAll(charStx, '<STX>').replaceAll(charEtx, '<ETX>')}',
          );
          scannedData2 = line;
        }
      },
      onError: (error) {
        if (mounted) {
          _addLog('[SCANNER 2 Error] $error');
        }
      },
    );
  }

  void _addLog(String message) {
    if (!mounted) return;
    setState(() {
      final timestamp = DateTime.now().toIso8601String().substring(11, 19);
      logController.text = '[$timestamp] $message\n${logController.text}';

      // Keep only last 100 lines
      final lines = logController.text.split('\n');
      if (lines.length > 100) {
        logController.text = lines.take(100).join('\n');
      }
    });
  }

  void _initializeDevices() {
    devices = [
      AnalyzeDeviceData(id: 'pi', label: 'PI (Indicator)', category: DeviceCategory.pi),
      AnalyzeDeviceData(id: 'bcu', label: 'BCU', category: DeviceCategory.bcu),
      AnalyzeDeviceData(
        id: 'scanner1',
        label: 'Scanner 1',
        category: DeviceCategory.scanner,
      ),
      AnalyzeDeviceData(
        id: 'scanner2',
        label: 'Scanner 2',
        category: DeviceCategory.scanner,
      ),
      AnalyzeDeviceData(
        id: 'plc',
        label: 'PLC',
        category: DeviceCategory.peripheral,
        baudRate: 19200,
      ),
      AnalyzeDeviceData(
        id: 'scale',
        label: '저울 (Scale)',
        category: DeviceCategory.peripheral,
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 1,
      ),
      AnalyzeDeviceData(
        id: 'sgn',
        label: 'SGN-M',
        category: DeviceCategory.peripheral,
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 0,
      ),
      AnalyzeDeviceData(
        id: 'voltage',
        label: '전압 (Voltage)',
        category: DeviceCategory.peripheral,
        baudRate: 9600,
        requiresVoltageRange: true,
      ),
      AnalyzeDeviceData(
        id: 'curtain1',
        label: 'Curtain Sensor 1',
        category: DeviceCategory.peripheral,
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 1,
      ),
      AnalyzeDeviceData(
        id: 'curtain2',
        label: 'Curtain Sensor 2',
        category: DeviceCategory.peripheral,
        baudRate: 9600,
        requiresSlaveId: true,
        slaveId: 2,
      ),
    ];
  }

  Future<void> _loadConfigurations() async {
    for (var device in devices) {
      if (device.category == DeviceCategory.pi) {
        device.useDevice = await EncryptedPreferences.getDecryptedBool('usePI') ?? false;
        device.portName = await EncryptedPreferences.getDecryptedString(
          'indicatorPortKey',
        );
      } else if (device.category == DeviceCategory.bcu) {
        device.useDevice = await EncryptedPreferences.getDecryptedBool('useBcu') ?? false;
        device.portName = await EncryptedPreferences.getDecryptedString('bcuPortKey');
        device.slaveId = await EncryptedPreferences.getDecryptedInt('bcuId') ?? 1;
      } else if (device.category == DeviceCategory.scanner && device.id == 'scanner1') {
        device.useDevice =
            await EncryptedPreferences.getDecryptedBool('useScanner') ?? false;
        device.portName = await EncryptedPreferences.getDecryptedString('scannerPortKey');
      } else if (device.category == DeviceCategory.scanner && device.id == 'scanner2') {
        device.useDevice =
            await EncryptedPreferences.getDecryptedBool('useScanner2') ?? false;
        device.portName = await EncryptedPreferences.getDecryptedString(
          'scannerPortKey2',
        );
      } else if (device.category == DeviceCategory.peripheral) {
        device.useDevice =
            await EncryptedPreferences.getDecryptedBool('${device.id}_use') ?? false;
        device.portName = await EncryptedPreferences.getDecryptedString(
          '${device.id}_port',
        );
        device.baudRate =
            await EncryptedPreferences.getDecryptedInt('${device.id}_baud') ??
            device.baudRate;
        device.parity =
            await EncryptedPreferences.getDecryptedInt('${device.id}_parity') ??
            device.parity;
        device.slaveId =
            await EncryptedPreferences.getDecryptedInt('${device.id}_slave') ??
            device.slaveId;
        device.minVoltage =
            await EncryptedPreferences.getDecryptedDouble('${device.id}_min_v') ??
            device.minVoltage;
        device.maxVoltage =
            await EncryptedPreferences.getDecryptedDouble('${device.id}_max_v') ??
            device.maxVoltage;
      }

      device.portName =
          (device.portName != null && device.portName!.isNotEmpty)
              ? device.portName
              : null;
    }

    if (mounted) {
      setState(() {
        _addLog('설정 불러오기 완료.');
      });
      _connectScanners();
    }
  }

  Future<void> _connectScanners() async {
    for (var device in devices) {
      if (device.category == DeviceCategory.scanner &&
          device.useDevice &&
          device.portName != null) {
        if (device.id == 'scanner1') {
          try {
            await scannerPortService1.connect(device.portName!);
            _addLog('[${device.label}] 백그라운드 스캐너 연결 시도됨: ${device.portName}');
          } catch (e) {
            _addLog('[${device.label}] 스캐너 연결 실패: $e');
          }
        } else if (device.id == 'scanner2') {
          try {
            await scannerPortService2.connect(device.portName!);
            _addLog('[${device.label}] 백그라운드 스캐너 연결 시도됨: ${device.portName}');
          } catch (e) {
            _addLog('[${device.label}] 스캐너 연결 실패: $e');
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _scanDataSubscription1?.cancel();
    _scanDataSubscription2?.cancel();
    super.dispose();
  }

  Future<void> _testConnection(AnalyzeDeviceData device) async {
    if (_activeTests[device.id] == true) {
      _addLog('[${device.label}] 테스트가 이미 진행 중입니다.');
      return;
    }

    if (device.portName == null || device.portName!.isEmpty) {
      _addLog('[${device.label}] 포트가 선택되지 않았습니다.');
      return;
    }

    setState(() {
      _activeTests[device.id] = true;
    });

    _addLog('[${device.label}] 테스트 시작...');

    try {
      if (device.category == DeviceCategory.pi) {
        await _testPI(device);
      } else if (device.category == DeviceCategory.bcu) {
        await _testBCU(device);
      } else if (device.category == DeviceCategory.scanner) {
        await _testScanner(device);
      } else if (device.id == 'plc') {
        plcService.init(portName: device.portName!, baudRate: device.baudRate);
        final bool success = plcService.open();
        if (success) {
          _addLog('[${device.label}] PLC 포트 열기 성공');
          plcService.close();
          device.testSuccess = true;
        } else {
          _addLog('[${device.label}] PLC 포트 열기 실패');
          device.testSuccess = false;
        }
      } else if (device.id == 'scale') {
        await _testScale(device);
      } else if (device.id == 'voltage') {
        await _testVoltage(device);
      } else if (device.id == 'sgn') {
        await _testSgnM(device);
      } else if (device.id.contains('curtain')) {
        await _testCurtainSensor(device);
      }
    } catch (e) {
      _addLog('[${device.label}] 오류 발생: $e');
    } finally {
      if (mounted) {
        setState(() {
          _activeTests[device.id] = false;
        });
      }
    }
  }

  Future<void> _testPI(AnalyzeDeviceData device) async {
    // final cellQty = await EncryptedPreferences.getDecryptedInt('cellQty') ?? 9;
    final fromPi = 2;
    final toPi = 3;
    _addLog('[${device.label}] PI 점등 및 모니터링 테스트 시작 (최대 1분)');

    PickingIndicatorService? localService;
    PickingIndicatorService? serviceToUse;

    try {
      final transport = pi_desktop.DesktopSerialTransport(device.portName!);
      localService = PickingIndicatorService(transport);

      try {
        await localService.initialize();
        serviceToUse = localService;
        await Future.delayed(const Duration(milliseconds: 1000)); // 초기화 후 안정화 대기
        globalPickingIndicatorService = localService;
      } catch (e) {
        // 포트가 이미 점유된 경우 (global 서비스가 동작 중일 때) 등 예외 발생 시 global 서비스 Fallback 시도
        if (globalPickingIndicatorService != null) {
          _addLog('[${device.label}] 로컬 포트 열기 실패. 백그라운드 서비스(Global)로 우회 시도합니다.');
          serviceToUse = globalPickingIndicatorService;
          await serviceToUse!.initialize();
        } else {
          rethrow;
        }
      }

      final controller = IndicatorController(serviceToUse);

      // 1. 점등
      for (int i = fromPi; i <= toPi; i++) {
        await controller.indicatorOn(
          i,
          PiCommand.f.value,
          false, // flash
          true, // green
          false, // red
          i.toString().padLeft(3, '0'), // 아무 문자열 ("009")
        );
        await Future.delayed(const Duration(milliseconds: 50));
      }

      _addLog('[${device.label}] PI 점등 완료. 소등 대기 중...');

      // 2. 1분간 모니터링
      bool allOff = false;
      final List<bool> offStatus = List.generate(toPi - fromPi + 1, (index) => false);

      final int intervalMs = 100;
      bool isPeriodicEnd = true;
      final completer = Completer<void>();

      final DateTime startTime = DateTime.now();
      Timer.periodic(Duration(milliseconds: intervalMs), (timer) async {
        if (!isPeriodicEnd) return;
        isPeriodicEnd = false;

        allOff = true;

        for (int i = fromPi; i <= toPi; i++) {
          if (!offStatus[i - fromPi]) {
            try {
              final bool isEnd = await controller.indicatorIsEnd(i);
              if (isEnd) {
                offStatus[i - fromPi] = true;
                _addLog('[${device.label}] PI $i 소등 확인'); // TODO: 로그 수정
              } else {
                allOff = false;
              }
            } catch (e) {
              allOff = false;
            }
          }
          if (DateTime.now().difference(startTime).inMilliseconds >= 60000) {
            break;
          }
        }

        if (allOff || DateTime.now().difference(startTime).inMilliseconds >= 60000) {
          timer.cancel();
          completer.complete();
        } else {
          isPeriodicEnd = true;
        }
      });

      await completer.future;

      if (allOff) {
        _addLog('[${device.label}] 모든 PI 소등 확인 - TEST 성공!!!');
        device.testSuccess = true;
      } else {
        final int remain = offStatus.where((off) => !off).length;
        _addLog('[${device.label}] 1분 초과. 소등안된 PI $remain개 존재 - TEST 실패');
        device.testSuccess = false;
      }

      final DateTime endTime = DateTime.now();
      _addLog(
        '[${device.label}] PI 테스트 종료. 소요 시간: ${endTime.difference(startTime).inMilliseconds}ms',
      );
      // 3. 테스트 종료 시 강제 소등
      for (int i = fromPi; i <= toPi; i++) {
        await controller.indicatorOff(i);
        await Future.delayed(const Duration(milliseconds: 50));
      }
      final DateTime finishTime = DateTime.now();
      _addLog(
        '[${device.label}] PI 테스트 종료. 소요 시간: ${finishTime.difference(startTime).inMilliseconds}ms',
      );
    } catch (e) {
      _addLog('[${device.label}] PI 테스트 에러: $e');
      device.testSuccess = false;
    } finally {
      // 로컬로 생성한 서비스는 무조건 해제하여 포트를 닫아줌
      if (serviceToUse == localService) {
        // localService?.dispose();
      }
    }
  }

  Future<void> _testBCU(AnalyzeDeviceData device) async {
    // final cellQty = await EncryptedPreferences.getDecryptedInt('cellQty') ?? 9;
    final fromPi = 2;
    final toPi = 3;
    _addLog('[${device.label}] BCU 연동 PI 점등 및 모니터링 테스트 시작 (최대 1분)');

    try {
      try {
        if (globalBcuService == null) {
          final transport = bcu_desktop.BcuDesktopSerialTransport(device.portName!);
          globalBcuService = BcuService(transport);
        }
        await globalBcuService!.initialize();
        await Future.delayed(const Duration(milliseconds: 1000)); // 초기화 후 안정화 대기
      } catch (e) {
        // 포트가 이미 점유된 경우 (global 서비스가 동작 중일 때)
        if (globalBcuService != null) {
          _addLog('[${device.label}] 로컬 포트 열기 실패. 백그라운드 서비스(Global)로 우회 시도합니다.');
          await globalBcuService!.initialize();
        } else {
          rethrow;
        }
      }

      final controller = BcuController(globalBcuService!);

      for (int i = fromPi; i <= toPi; i++) {
        await controller.indicatorOn(
          bcuId: device.slaveId,
          piId: i,
          command: BcuCommand.f,
          lampFlash: false,
          lampGreen: true,
          lampRed: false,
          data: i.toString().padLeft(3, '0'),
        );
        await Future.delayed(const Duration(milliseconds: 50));
      }

      _addLog('[${device.label}] BCU 점등 완료. 소등 대기 중...');

      bool allOff = false;
      final List<bool> offStatus = List.generate(toPi - fromPi + 1, (index) => false);

      final int intervalMs = 100;
      bool isPeriodicEnd = true;
      final completer = Completer<void>();

      final DateTime startTime = DateTime.now();
      Timer.periodic(Duration(milliseconds: intervalMs), (timer) async {
        if (!isPeriodicEnd) return;
        isPeriodicEnd = false;

        allOff = true;

        for (int i = fromPi; i <= toPi; i++) {
          if (!offStatus[i - fromPi]) {
            try {
              final bool isEnd = await controller.indicatorIsEnd(
                bcuId: device.slaveId,
                piId: i,
              );
              if (isEnd) {
                offStatus[i - fromPi] = true;
                _addLog('[${device.label}] BCU 연동 PI $i 소등 확인');
              } else {
                allOff = false;
              }
            } catch (e) {
              allOff = false;
            }
          }
        }

        if (allOff || DateTime.now().difference(startTime).inMilliseconds >= 60000) {
          timer.cancel();
          completer.complete();
        } else {
          isPeriodicEnd = true;
        }
      });

      await completer.future;

      if (allOff) {
        _addLog('[${device.label}] 모든 BCU PI 소등 확인 - TEST 성공!!!');
        device.testSuccess = true;
      } else {
        final int remain = offStatus.where((off) => !off).length;
        _addLog('[${device.label}] 1분 초과. 소등안된 PI $remain개 존재 - TEST 실패');
        device.testSuccess = false;
      }

      for (int i = fromPi; i <= toPi; i++) {
        await controller.indicatorOff(bcuId: device.slaveId, piId: i);
        await Future.delayed(const Duration(milliseconds: 50));
      }
    } catch (e) {
      _addLog('[${device.label}] BCU 테스트 에러: $e');
      device.testSuccess = false;
    } finally {}
  }

  Future<void> _testScanner(AnalyzeDeviceData device) async {
    try {
      scannedData1 = '';
      scannedData2 = '';

      final DateTime startTime = DateTime.now();
      Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (device.category == DeviceCategory.scanner) {
          if (device.id == 'scanner1') {
            if (scannedData1.replaceAll(charStx, '').replaceAll(charEtx, '') ==
                testScannerData1) {
              device.testSuccess = true;
              _addLog('[${device.label}] 스캐너 테스트 성공!!!');
              timer.cancel();
            }
          } else if (device.id == 'scanner2') {
            if (scannedData2.replaceAll(charStx, '').replaceAll(charEtx, '') ==
                testScannerData2) {
              device.testSuccess = true;
              _addLog('[${device.label}] 스캐너 테스트 성공!!!');
              timer.cancel();
            }
          }
        }
        if (DateTime.now().difference(startTime).inMilliseconds >= 60000) {
          device.testSuccess = false;
          _addLog('[${device.label}] 스캐너 테스트 실패!!!');
          timer.cancel();
        }
      });
    } finally {}
  }

  Future<void> _testScale(AnalyzeDeviceData device) async {
    SerialDevice? scaleDevice = serialManager.getDevice(device.id);
    if (scaleDevice == null) {
      final config = SerialConfig(
        portName: device.portName!,
        baudRate: device.baudRate,
        dataBits: 8,
        stopBits: 1,
        parity: device.parity,
      );
      serialManager.registerDevice(device.id, config);
      scaleDevice = serialManager.getDevice(device.id);
    }
    if (scaleDevice != null && !scaleDevice.isOpen) {
      scaleDevice.open();
    }
    final double weight = await scaleDevice!.getWeight(
      ScaleType.CAS,
      slaveId: device.slaveId,
      timeout: 10000,
    );
    final int gWeightInt = (weight * 1000).toInt();
    _addLog('[${device.label}] 무게 읽기 성공: $gWeightInt g');
    device.testSuccess = true;
  }

  Future<void> _testSgnM(AnalyzeDeviceData device) async {
    SerialDevice? sgnMDevice = serialManager.getDevice(device.id);
    if (sgnMDevice == null) {
      final config = SerialConfig(
        portName: device.portName!,
        baudRate: device.baudRate,
        dataBits: 8,
        stopBits: 1,
        parity: device.parity,
      );
      serialManager.registerDevice(device.id, config);
      sgnMDevice = serialManager.getDevice(device.id);
    }
    if (sgnMDevice != null && !sgnMDevice.isOpen) {
      sgnMDevice.open();
    }
    await sgnMDevice!.setSgnMValue(device.slaveId.toString(), '88888', timeout: 10000);
    await sgnMDevice.setSgnMDot(device.slaveId.toString(), '1', timeout: 10000);
    await sgnMDevice.setSgnMDot(device.slaveId.toString(), '2', timeout: 10000);
    await sgnMDevice.setSgnMDot(device.slaveId.toString(), '3', timeout: 10000);
    await sgnMDevice.setSgnMDot(device.slaveId.toString(), '4', timeout: 10000);
    await sgnMDevice.setSgnMDot(device.slaveId.toString(), '5', timeout: 10000);
    await sgnMDevice.setSgnMFlash(device.slaveId.toString(), '1', timeout: 10000);
    await sgnMDevice.setSgnMFlash(device.slaveId.toString(), '2', timeout: 10000);
    await sgnMDevice.setSgnMFlash(device.slaveId.toString(), '3', timeout: 10000);
    await sgnMDevice.setSgnMFlash(device.slaveId.toString(), '4', timeout: 10000);
    await sgnMDevice.setSgnMFlash(device.slaveId.toString(), '5', timeout: 10000);
    _addLog('[${device.label}] 값 출력 성공: 8.8.8.8.8.');
    device.testSuccess = true;
  }

  Future<void> _testVoltage(AnalyzeDeviceData device) async {
    SerialDevice? voltageDevice = serialManager.getDevice(device.id);
    if (voltageDevice == null) {
      final config = SerialConfig(
        portName: device.portName!,
        baudRate: device.baudRate,
        dataBits: 8,
        stopBits: 1,
        parity: device.parity,
      );
      serialManager.registerDevice(device.id, config);
      voltageDevice = serialManager.getDevice(device.id);
    }
    if (voltageDevice != null && !voltageDevice.isOpen) {
      voltageDevice.open();
    }
    final int voltage = await voltageDevice!.getVoltageLevel(
      device.minVoltage,
      device.maxVoltage,
      timeout: 10000,
    );
    _addLog('[${device.label}] 전압 측정: $voltage %');
    device.testSuccess = true;
  }

  Future<void> _testCurtainSensor(AnalyzeDeviceData device) async {
    SerialDevice? curtainSensorDevice = serialManager.getDevice(device.id);
    if (curtainSensorDevice == null) {
      final config = SerialConfig(
        portName: device.portName!,
        baudRate: device.baudRate,
        dataBits: 8,
        stopBits: 1,
        parity: device.parity,
      );
      serialManager.registerDevice(device.id, config);
      curtainSensorDevice = serialManager.getDevice(device.id);
    }
    if (curtainSensorDevice != null && !curtainSensorDevice.isOpen) {
      curtainSensorDevice.open();
    }
    final List<bool> sensors = await curtainSensorDevice!.getCurtainSensor(
      0x03,
      2,
      4,
      slaveId: device.slaveId,
      timeout: 10000,
    );
    _addLog('[${device.label}] 상태: ${sensors.map((e) => e ? '1' : '0').join()}');
    device.testSuccess = true;
  }

  Widget _buildDeviceRow(AnalyzeDeviceData device) {
    String detailInfo = '미사용 상태';
    if (device.useDevice) {
      detailInfo = 'Port: ${device.portName ?? '알 수 없음'}';
      if (device.category == DeviceCategory.peripheral ||
          device.category == DeviceCategory.bcu) {
        if (device.category == DeviceCategory.peripheral) {
          detailInfo += ' | Baud: ${device.baudRate}';
        }
        if (device.requiresSlaveId || device.category == DeviceCategory.bcu) {
          detailInfo += ' | ID: ${device.slaveId}';
        }
        if (device.requiresVoltageRange) {
          detailInfo += '\nRange: ${device.minVoltage}V ~ ${device.maxVoltage}V';
        }
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: device.useDevice ? AppTheme.white : Colors.grey[200],
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(color: Colors.grey[400]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            device.testSuccess ? Icons.check : Icons.error,
            color: device.testSuccess ? Colors.green : Colors.red,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.label,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: device.useDevice ? Colors.black87 : Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  detailInfo,
                  style: TextStyle(
                    fontSize: 14,
                    color: device.useDevice ? Colors.blueGrey : Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
          if (device.useDevice)
            ElevatedButton(
              onPressed:
                  _activeTests[device.id] == true ? null : () => _testConnection(device),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _activeTests[device.id] == true ? Colors.grey : AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child:
                  _activeTests[device.id] == true
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppTheme.white,
                          strokeWidth: 2,
                        ),
                      )
                      : const Text(
                        'Test',
                        style: TextStyle(
                          color: AppTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xfff0f4f4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        side: const BorderSide(
          color: AppTheme.primaryColor,
          width: AppTheme.borderNormal,
        ),
      ),
      child: Container(
        width: 960,
        height: 768,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '통합 동작 테스트 (Analyze Console)',
                  style: TextStyle(
                    fontFamily: AppTheme.font,
                    color: Colors.black87,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 36, color: Colors.black54),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(thickness: 2, height: 30),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 좌측: 장비 목록
                  Expanded(
                    flex: 4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: devices.length,
                        itemBuilder: (context, index) {
                          return _buildDeviceRow(devices[index]);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  // 우측: 통합 텍스트 콘솔
                  Expanded(
                    flex: 5,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(AppTheme.radiusS),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Console Log',
                                style: TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Icon(Icons.terminal, color: Colors.greenAccent),
                            ],
                          ),
                          const Divider(color: Colors.white30),
                          Expanded(
                            child: TextField(
                              controller: logController,
                              maxLines: null,
                              readOnly: true,
                              style: const TextStyle(
                                fontFamily: 'Courier',
                                color: Colors.greenAccent,
                                fontSize: 14,
                                height: 1.5,
                              ),
                              decoration: const InputDecoration(border: InputBorder.none),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => setState(() => logController.clear()),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.white70,
                                size: 20,
                              ),
                              label: const Text(
                                'Clear',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        devices.every((d) => d.testSuccess || d.useDevice == false)
                            ? AppTheme.primaryColor
                            : Colors.grey,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                  ),
                  onPressed:
                      devices.every((d) => d.testSuccess || d.useDevice == false)
                          ? () {
                            Navigator.of(context).pop('YES');
                          }
                          : null,
                  child: const Text(
                    'Confirmed',
                    style: TextStyle(
                      color: AppTheme.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusS),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop('NO'),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      color: AppTheme.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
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
