import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../util/encrypted_preferences.dart';
import '../../util/logger.dart';
import '../dialogs/message_dialog.dart';

class PeripheralDialog extends StatefulWidget {
  const PeripheralDialog({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _PeripheralDialogState createState() => _PeripheralDialogState();
}

class _PeripheralDialogState extends State<PeripheralDialog> {
  FixedExtentScrollController portScrollController = FixedExtentScrollController();
  bool usePI = false; // PI 사용 여부
  int selectedPortIndex = 0; // 선택된 시리얼 포트 인덱스
  int savedPortIndex = 0; // 저장된 시리얼 포트 인덱스
  String status = "시리얼 포트 대기 중...";
  List<String> availablePorts = [];

  final String _usePIKey = 'usePI';
  final String _indicatorPortKey = 'indicatorPortKey';
  // BCU Keys
  final String _useBcuKey = 'useBcu';
  final String _bcuPortKey = 'bcuPortKey';
  final String _bcuIdKey = 'bcuId';

  // BCU State
  bool useBcu = false;
  int selectedBcuPortIndex = 0;
  int savedBcuPortIndex = 0;
  int bcuId = 1;

  // UI State
  int _currentTab = 0; // 0: PI, 1: BCU

  @override
  void initState() {
    super.initState();
    _getAvailablePorts();
    _initializeData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    status = AppLocalizations.of(context)!.waitingForSerialPort;
  }

  Future<void> _getAvailablePorts() async {
    try {
      availablePorts = SerialPort.availablePorts;
    } catch (e) {
      debugPrint('There is no port');
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    portScrollController.dispose();
  }

  // 🛠 비동기 데이터 로딩
  Future<void> _initializeData() async {
    //final prefs = await SharedPreferences.getInstance();
    final prefsUsePI = await EncryptedPreferences.getDecryptedBool(_usePIKey);
    final prefsIndicatorPort = await EncryptedPreferences.getDecryptedString(
      _indicatorPortKey,
    );

    await Future.delayed(const Duration(milliseconds: 50)); // 약간의 딜레이 추가

    final prefsUseBcu = await EncryptedPreferences.getDecryptedBool(_useBcuKey);
    final prefsBcuPort = await EncryptedPreferences.getDecryptedString(_bcuPortKey);
    final prefsBcuId = await EncryptedPreferences.getDecryptedInt(_bcuIdKey);

    await Future.delayed(const Duration(milliseconds: 50)); // 약간의 딜레이 추가

    usePI = prefsUsePI ?? false;
    selectedPortIndex = availablePorts.indexWhere(
      (element) => element.contains(prefsIndicatorPort ?? 'nothing'),
    );
    savedPortIndex = selectedPortIndex;

    // BCU Init
    useBcu = prefsUseBcu ?? false;
    selectedBcuPortIndex = availablePorts.indexWhere(
      (element) => element.contains(prefsBcuPort ?? 'nothing'),
    );
    savedBcuPortIndex = selectedBcuPortIndex;
    bcuId = prefsBcuId ?? 1;

    if (context.mounted) {
      setState(() {
        if (savedPortIndex != -1) portScrollController.jumpToItem(savedPortIndex);
        // We need a second controller for BCU or reuse? Reuse is risky if switching quickly.
        // Let's create a bcuPortScrollController? Or just jump when tab changes.
      });

      if (savedPortIndex != -1) {
        MessageDialog().showErrorDialog(
          context,
          AppLocalizations.of(context)!.savedPortRetrieved,
          // '저장된 포트 가져오기 완료',
          'index : $selectedPortIndex port name : ${availablePorts[savedPortIndex]}',
        );
      } else {
        if (availablePorts.isNotEmpty) {
          selectedPortIndex = 0;
        }
        // MessageDialog().showErrorDialog(
        //   context,
        //   '저장된 포트 가져오기 실패',
        //   '저장된 포트가 존재하지 않습니다.',
        // );
      }
    }
  }

  void saveConfiguration() async {
    if (usePI && availablePorts.isEmpty) {
      status = AppLocalizations.of(context)!.noAvailablePorts;
      MessageDialog().showErrorDialog(
        context,
        AppLocalizations.of(context)!.error,
        status,
      );
      return;
    }

    //final prefs = await SharedPreferences.getInstance();
    await EncryptedPreferences.setEncryptedBool(_usePIKey, usePI);
    await EncryptedPreferences.setEncryptedString(
      _indicatorPortKey,
      usePI ? availablePorts[selectedPortIndex] : '',
    );

    // BCU Save
    await EncryptedPreferences.setEncryptedBool(_useBcuKey, useBcu);
    await EncryptedPreferences.setEncryptedString(
      _bcuPortKey,
      useBcu ? availablePorts[selectedBcuPortIndex] : '',
    );
    await EncryptedPreferences.setEncryptedInt(_bcuIdKey, bcuId);

    if (mounted) {
      setState(() {
        savedPortIndex = selectedPortIndex;
        savedBcuPortIndex = selectedBcuPortIndex;
      });

      MessageDialog().showErrorDialog(
        context,
        AppLocalizations.of(context)!.saveComplete,
        usePI
            ? 'index : $selectedPortIndex port name : ${availablePorts[selectedPortIndex]}'
            : '',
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
        width: 500,
        height: 600,
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizations.piSettings, style: AppTheme.textHeadline),
            const SizedBox(height: 20),

            // Tabs
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTabButton(0, 'PI Settings'), // Using localizations later if needed
                const SizedBox(width: 20),
                _buildTabButton(1, 'BCU Settings'),
              ],
            ),
            const SizedBox(height: 20),

            _currentTab == 0
                ? _buildPiSettings(localizations)
                : _buildBcuSettings(localizations),

            const SizedBox(height: 10),
            const SizedBox(height: 30),

            // 적용 & 취소 버튼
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
                  child: Text(
                    // "닫기",
                    localizations.close,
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

  Widget _buildTabButton(int index, String title) {
    final bool isSelected = _currentTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentTab = index;
          // Refresh scroll controller position if needed
          if (index == 0 && savedPortIndex != -1 && portScrollController.hasClients) {
            portScrollController.jumpToItem(savedPortIndex); // Or selectedPortIndex
          } else if (index == 1 &&
              savedBcuPortIndex != -1 &&
              portScrollController.hasClients) {
            portScrollController.jumpToItem(savedBcuPortIndex);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.white, width: 2),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppTheme.primaryColor : AppTheme.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildPiSettings(AppLocalizations localizations) {
    return Column(
      children: [
        // PI Switch
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(localizations.piUsage ?? 'PI Usage', style: _labelStyle()),
            CupertinoSwitch(
              value: usePI,
              onChanged: (value) => setState(() => usePI = value),
              activeTrackColor: Colors.blue,
            ),
          ],
        ),
        const SizedBox(height: 10),
        // PI Port display
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(localizations.portInUse ?? 'Port in use', style: _labelStyle()),
            Text(
              (usePI &&
                      availablePorts.isNotEmpty &&
                      savedPortIndex != -1 &&
                      savedPortIndex < availablePorts.length)
                  ? availablePorts[savedPortIndex]
                  : localizations.noPortInUse ?? 'None',
              style: _labelStyle(),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
          ),
          child: CupertinoPicker(
            itemExtent: 32,
            scrollController: portScrollController, // Shared controller? Might be jumpy.
            // Better to use separate controller or re-jump on build.
            // But we can just use the same one and jump on tab switch.
            onSelectedItemChanged: (index) {
              setState(() {
                selectedPortIndex = index;
              });
            },
            children:
                usePI
                    ? availablePorts.map((p) => Text(p, style: _pickerStyle())).toList()
                    : [],
          ),
        ),
      ],
    );
  }

  Widget _buildBcuSettings(AppLocalizations localizations) {
    return Column(
      children: [
        // BCU Switch
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('BCU Usage', style: _labelStyle()),
            CupertinoSwitch(
              value: useBcu,
              onChanged: (value) => setState(() => useBcu = value),
              activeTrackColor: Colors.blue,
            ),
          ],
        ),
        const SizedBox(height: 10),
        // BCU Port display
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('BCU Port', style: _labelStyle()),
            Text(
              (useBcu &&
                      availablePorts.isNotEmpty &&
                      savedBcuPortIndex != -1 &&
                      savedBcuPortIndex < availablePorts.length)
                  ? availablePorts[savedBcuPortIndex]
                  : 'None',
              style: _labelStyle(),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // BCU ID Input (Simple Counter)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('BCU ID', style: _labelStyle()),
            Row(
              children: [
                IconButton(
                  onPressed:
                      () => setState(() {
                        if (bcuId > 0) bcuId--;
                      }),
                  icon: const Icon(Icons.remove, color: AppTheme.white),
                ),
                Text('$bcuId', style: _labelStyle()),
                IconButton(
                  onPressed:
                      () => setState(() {
                        bcuId++;
                      }),
                  icon: const Icon(Icons.add, color: AppTheme.white),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: 100, // Slightly smaller to fit BCU ID
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
          ),
          child: CupertinoPicker(
            itemExtent: 32,
            scrollController: portScrollController, // Using same controller
            onSelectedItemChanged: (index) {
              setState(() {
                selectedBcuPortIndex = index;
              });
            },
            children:
                useBcu
                    ? availablePorts.map((p) => Text(p, style: _pickerStyle())).toList()
                    : [],
          ),
        ),
      ],
    );
  }

  TextStyle _labelStyle() {
    return AppTheme.textMedium;
  }

  TextStyle _pickerStyle() {
    return AppTheme.textMedium.copyWith(color: AppTheme.primaryColor);
  }
}
