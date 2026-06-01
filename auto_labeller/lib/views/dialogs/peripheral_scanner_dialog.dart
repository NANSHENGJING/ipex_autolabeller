import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../util/encrypted_preferences.dart';
import '../../util/logger.dart';
import '../../util/service/common_port_service.dart';
import '../../util/service/serial_port_service.dart';
import '../dialogs/message_dialog.dart';

class PeripheralScannerDialog extends StatefulWidget {
  const PeripheralScannerDialog({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PeripheralScannerDialogState createState() => _PeripheralScannerDialogState();
}

class _PeripheralScannerDialogState extends State<PeripheralScannerDialog> {
  FixedExtentScrollController portScrollController = FixedExtentScrollController();
  FixedExtentScrollController portScrollController2 = FixedExtentScrollController();
  bool useScanner = false; // 스캐너 사용 여부
  bool useScanner2 = false; // 스캐너 사용 여부
  int selectedPortIndex = 0; // 선택된 시리얼 포트 인덱스
  int savedPortIndex = 0; // 저장된 시리얼 포트 인덱스
  int selectedPortIndex2 = 0; // 선택된 시리얼 포트 인덱스
  int savedPortIndex2 = 0; // 저장된 시리얼 포트 인덱스
  String status = "시리얼 포트 대기 중...";
  List<String> availablePorts = [];

  final String _useScannerKey = 'useScanner';
  final String _useScannerKey2 = 'useScanner2';
  final String _scannerPortKey = 'scannerPortKey';
  final String _scannerPortKey2 = 'scannerPortKey2';

  final TextEditingController textController = TextEditingController();

  //add by bylee 20250520 for serial_port_service
  final List<String> _receivedScanLines = []; // UI에 표시할 스캔 데이터 라인들
  StreamSubscription<String>? _scanDataSubscription;
  StreamSubscription<String>? _scanDataSubscription2;
  // SerialPortService? _serialService;
  final String charStx = utf8.decode([0x02]);
  final String charEtx = utf8.decode([0x03]);

  CommonPortService scannerPortService1 = CommonPortService(); // SerialPortService 인스턴스
  CommonPortService scannerPortService2 = CommonPortService(); // SerialPortService 인스턴스

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    status = AppLocalizations.of(context)!.waitingForSerialPort;
  }

  @override
  void initState() {
    super.initState();
    _getAvailablePorts();
    _initializeData();

    // Provider를 통해 SerialPortService 인스턴스 가져오기
    // listen: false로 설정하여 initState에서 메서드 호출 시 불필요한 리빌드 방지
    // _serialService = Provider.of<SerialPortService>(context, listen: false);

    // 스캔 데이터 스트림 구독
    // _scanDataSubscription = serialPortService.scannedDataStream.listen(
    _scanDataSubscription = scannerPortService1.scannedDataStream.listen(
      (line) {
        if (mounted) {
          setState(() {
            _receivedScanLines.insert(0, line);
            if (_receivedScanLines.length > 200) {
              // 히스토리 제한
              _receivedScanLines.removeLast();
            }
            final timestamp = DateTime.now().toIso8601String().substring(0, 19);

            textController.text =
                '$timestamp : [SCANNER #1] ${_receivedScanLines.first.replaceAll(charStx, '<STX>').replaceAll(charEtx, '<ETX>')}\n${textController.text}';
          });
          // add code here : 새 데이터 추가 시 처리
        }
      },
      onError: (error) {
        // 스트림에서 에러 발생 시 UI에 표시 (옵션)
        if (mounted) {
          setState(() {
            _receivedScanLines.insert(0, '스트림 오류: $error');
          });
        }
      },
    );

    // _scanDataSubscription2 = serialPortService2.scannedDataStream.listen(
    _scanDataSubscription2 = scannerPortService2.scannedDataStream.listen(
      (line) {
        if (mounted) {
          setState(() {
            _receivedScanLines.insert(0, line);
            if (_receivedScanLines.length > 200) {
              // 히스토리 제한
              _receivedScanLines.removeLast();
            }
            final timestamp = DateTime.now().toIso8601String().substring(0, 19);

            textController.text =
                '$timestamp : [SCANNER #2] ${_receivedScanLines.first.replaceAll(charStx, '<STX>').replaceAll(charEtx, '<ETX>')}\n${textController.text}';
          });
          // add code here : 새 데이터 추가 시 처리
        }
      },
      onError: (error) {
        // 스트림에서 에러 발생 시 UI에 표시 (옵션)
        if (mounted) {
          setState(() {
            _receivedScanLines.insert(0, '스트림 오류: $error');
          });
        }
      },
    );
  }

  Future<void> _getAvailablePorts() async {
    try {
      scannerPortService1 = serialPortService;
      scannerPortService2 = serialPortService2;
      availablePorts = SerialPort.availablePorts;
    } catch (e) {
      writeLog('There is no port : $e');
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _scanDataSubscription?.cancel(); // 스트림 구독 해제
    _scanDataSubscription2?.cancel(); // 스트림 구독 해제
    // 페이지가 dispose될 때 연결을 해제할지 여부는 앱의 로직에 따라 결정
    // 여기서는 페이지가 사라지면 연결도 해제하도록 함
    // _serialService?.disconnect();
    portScrollController.dispose();
    super.dispose();
  }

  // 🛠 비동기 데이터 로딩
  Future<void> _initializeData() async {
    final prefsuseScanner = await EncryptedPreferences.getDecryptedBool(_useScannerKey);
    final prefsuseScanner2 = await EncryptedPreferences.getDecryptedBool(_useScannerKey2);
    final prefsIndicatorPort = await EncryptedPreferences.getDecryptedString(
      _scannerPortKey,
    );
    final prefsIndicatorPort2 = await EncryptedPreferences.getDecryptedString(
      _scannerPortKey2,
    );

    await Future.delayed(const Duration(milliseconds: 50)); // 약간의 딜레이 추가

    useScanner = prefsuseScanner ?? false;
    useScanner2 = prefsuseScanner2 ?? false;
    selectedPortIndex = availablePorts.indexWhere(
      (element) => element.contains(prefsIndicatorPort ?? 'nothing'),
    );
    savedPortIndex = selectedPortIndex;

    selectedPortIndex2 = availablePorts.indexWhere(
      (element) => element.contains(prefsIndicatorPort2 ?? 'nothing'),
    );
    savedPortIndex2 = selectedPortIndex2;

    if (context.mounted) {
      setState(() {
        portScrollController.jumpToItem(savedPortIndex);
        portScrollController2.jumpToItem(savedPortIndex2);
      });
    }
  }

  void saveConfiguration() async {
    if (useScanner && useScanner2 && selectedPortIndex == selectedPortIndex2) {
      status = AppLocalizations.of(context)!.scannerPortConflict;
      writeLog(status);
      MessageDialog().showErrorDialog(
        context,
        AppLocalizations.of(context)!.error,
        status,
      );
      return;
    }

    if ((useScanner || useScanner2) && availablePorts.isEmpty) {
      status = AppLocalizations.of(context)!.noAvailablePorts;
      writeLog(status);
      MessageDialog().showErrorDialog(
        context,
        AppLocalizations.of(context)!.error,
        status,
      );
      return;
    } else if (availablePorts.isNotEmpty) {
      if (useScanner) {
        await scannerPortService1.connect(availablePorts[selectedPortIndex]);
        final message = AppLocalizations.of(
          context,
        )!.scanner1Connection(availablePorts[selectedPortIndex]);
        writeLog(message);
      } else {
        await scannerPortService1.disconnect();
        writeLog("scannerPortService1.disconnect() called");
      }

      if (useScanner2) {
        await scannerPortService2.connect(availablePorts[selectedPortIndex2]);
        final message = AppLocalizations.of(
          context,
        )!.scanner2Connection(availablePorts[selectedPortIndex2]);
        writeLog(message);
      } else {
        await scannerPortService2.disconnect();
        writeLog("scannerPortService2.disconnect() called");
      }

      textController.text = '';
    }

    await EncryptedPreferences.setEncryptedBool(_useScannerKey, useScanner);
    await EncryptedPreferences.setEncryptedBool(_useScannerKey2, useScanner2);
    await EncryptedPreferences.setEncryptedString(
      _scannerPortKey,
      useScanner ? availablePorts[selectedPortIndex] : '',
    );
    await EncryptedPreferences.setEncryptedString(
      _scannerPortKey2,
      useScanner2 ? availablePorts[selectedPortIndex2] : '',
    );

    if (mounted) {
      setState(() {
        savedPortIndex = selectedPortIndex;
        savedPortIndex2 = selectedPortIndex2;
      });

      MessageDialog().showErrorDialog(
        context,
        AppLocalizations.of(context)!.saveComplete,
        (useScanner
                ? '${AppLocalizations.of(context)!.scanner1} : index : $selectedPortIndex port name : ${availablePorts[selectedPortIndex]}\n'
                : '') +
            (useScanner2
                ? '${AppLocalizations.of(context)!.scanner2} : index : $selectedPortIndex2 port name : ${availablePorts[selectedPortIndex2]}'
                : ''),
      );
    }
  }

  void writeLog(String message) {
    debugPrint(message);
    AppLogger.d(message);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: AppTheme.primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        side: const BorderSide(color: AppTheme.white, width: AppTheme.borderNormal),
      ),
      child: Container(
        width: 700,
        height: 768,
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizations.peripheralScanner, style: AppTheme.textHeadline),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${localizations.scanner1}(${(useScanner && availablePorts.length >= savedPortIndex && savedPortIndex != -1) ? availablePorts[savedPortIndex] : localizations.noPortInUse})',
                  style: AppTheme.textMedium,
                ),
                CupertinoSwitch(
                  value: useScanner,
                  onChanged: (value) {
                    setState(() {
                      useScanner = value;
                      if (useScanner) {
                        if (availablePorts.isNotEmpty) {
                          selectedPortIndex = 0;
                        }
                      }
                    });
                  },
                  activeTrackColor: Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 20),

            Container(
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: CupertinoPicker(
                itemExtent: 32,
                scrollController: portScrollController,
                onSelectedItemChanged: (index) {
                  setState(() {
                    selectedPortIndex = index;
                  });
                },
                children:
                    useScanner
                        ? availablePorts
                            .map(
                              (port) => Text(
                                port,
                                style: AppTheme.textMedium.copyWith(
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            )
                            .toList()
                        : List.empty(),
              ),
            ),
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${localizations.scanner2}(${(useScanner2 && availablePorts.length >= savedPortIndex2 && savedPortIndex2 != -1) ? availablePorts[savedPortIndex2] : localizations.noPortInUse})',
                  style: AppTheme.textMedium,
                ),
                CupertinoSwitch(
                  value: useScanner2,
                  onChanged: (value) {
                    setState(() {
                      useScanner2 = value;
                      if (useScanner2) {
                        if (availablePorts.isNotEmpty) {
                          selectedPortIndex2 = 0;
                        }
                      }
                    });
                  },
                  activeTrackColor: Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 20),

            Container(
              height: 100,
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: CupertinoPicker(
                itemExtent: 32,
                scrollController: portScrollController2,
                onSelectedItemChanged: (index) {
                  setState(() {
                    selectedPortIndex2 = index;
                  });
                },
                children:
                    useScanner2
                        ? availablePorts
                            .map(
                              (port) => Text(
                                port,
                                style: AppTheme.textMedium.copyWith(
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            )
                            .toList()
                        : List.empty(),
              ),
            ),
            const SizedBox(height: 30),

            Container(
              height: 90,
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusM),
              ),
              child: TextField(
                controller: textController,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                readOnly: true,
                decoration: InputDecoration(
                  hintText: localizations.testBox,
                  hintStyle: AppTheme.textMedium,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.white,
                    overlayColor: AppTheme.primaryColor,
                  ),
                  onPressed: () {
                    saveConfiguration();
                  },
                  child: Text(localizations.apply, style: AppTheme.textMedium),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.white,
                    overlayColor: AppTheme.primaryColor,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(localizations.close, style: AppTheme.textMedium),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
