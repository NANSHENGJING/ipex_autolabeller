import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../util/encrypted_preferences.dart';
import '../dialogs/message_dialog.dart';

class ConfigurationDialog extends StatefulWidget {
  const ConfigurationDialog({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ConfigurationDialogState createState() => _ConfigurationDialogState();
}

class _ConfigurationDialogState extends State<ConfigurationDialog> {
  FixedExtentScrollController cellQtyScrollController = FixedExtentScrollController();
  FixedExtentScrollController cellHScrollController = FixedExtentScrollController();
  FixedExtentScrollController cellVScrollController = FixedExtentScrollController();
  TextEditingController apiTextEditingController = TextEditingController();
  TextEditingController plantCdTextEditingController = TextEditingController();
  TextEditingController dpcNameTextEditingController = TextEditingController();

  int selectedCellQtyIndex = 0;
  int selectedCellHIndex = 0;
  int selectedCellVIndex = 0;
  int savedCellQtyIndex = 0;
  int savedCellHIndex = 0;
  int savedCellVIndex = 0;
  String status = "";
  List<String> cellData = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'];
  List<String> cellQtyData = [];

  final String _cellQty = 'cellQty';
  final String _cellHorizontalQty = 'cellHorizontalQty';
  final String _cellVerticalQty = 'cellVerticalQty';
  final String _urlText = 'urlText';
  final String _plantCd = 'plantCd';
  final String _dpcName = 'dpcName';

  int cellQty = 9;
  int cellHorizontalQty = 3;
  int cellVerticalQty = 3;
  String urlText = '';
  String plantCd = '';
  String dpcName = '';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localizations = AppLocalizations.of(context);
    if (localizations != null) {
      status = localizations.waitingForSerialPort;
    } else {
      status = 'Waiting for serial port...'; // 기본값 설정
    }
  }

  Future<void> _initCellQty() async {
    for (int i = 1; i < 81; i++) {
      cellQtyData.add(i.toString());
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  // 🛠 비동기 데이터 로딩
  Future<void> _initializeData() async {
    //final prefs = await SharedPreferences.getInstance();
    cellQty = await EncryptedPreferences.getDecryptedInt(_cellQty) ?? cellQty;
    cellHorizontalQty =
        await EncryptedPreferences.getDecryptedInt(_cellHorizontalQty) ??
        cellHorizontalQty;
    cellVerticalQty =
        await EncryptedPreferences.getDecryptedInt(_cellVerticalQty) ?? cellVerticalQty;
    urlText = await EncryptedPreferences.getDecryptedString(_urlText) ?? urlText;
    plantCd = await EncryptedPreferences.getDecryptedString(_plantCd) ?? plantCd;
    dpcName = await EncryptedPreferences.getDecryptedString(_dpcName) ?? dpcName;

    await _initCellQty();

    await Future.delayed(const Duration(milliseconds: 50)); // 약간의 딜레이 추가

    if (context.mounted) {
      setState(() {
        cellQtyScrollController.jumpToItem(
          cellQtyData.indexWhere((value) => value.contains(cellQty.toString())),
        );
        cellHScrollController.jumpToItem(
          cellData.indexWhere((value) => value.contains(cellHorizontalQty.toString())),
        );
        cellVScrollController.jumpToItem(
          cellData.indexWhere((value) => value.contains(cellVerticalQty.toString())),
        );
        apiTextEditingController.text = urlText;
        plantCdTextEditingController.text = plantCd;
        dpcNameTextEditingController.text = dpcName;
      });
    }
  }

  Future<void> _saveConfiguration() async {
    final localizations = AppLocalizations.of(context)!;

    if (!validationCellQty()) {
      final String status = localizations.cellSettingsError;
      MessageDialog().showErrorDialog(context, localizations.error, status);
      return;
    }

    await EncryptedPreferences.setEncryptedInt(
      _cellQty,
      int.parse(cellQtyData[cellQtyScrollController.selectedItem]),
    );
    await EncryptedPreferences.setEncryptedInt(
      _cellHorizontalQty,
      int.parse(cellData[cellHScrollController.selectedItem]),
    );
    await EncryptedPreferences.setEncryptedInt(
      _cellVerticalQty,
      int.parse(cellData[cellVScrollController.selectedItem]),
    );
    await EncryptedPreferences.setEncryptedString(
      _urlText,
      apiTextEditingController.text,
    );
    await EncryptedPreferences.setEncryptedString(
      _plantCd,
      plantCdTextEditingController.text,
    );
    await EncryptedPreferences.setEncryptedString(
      _dpcName,
      dpcNameTextEditingController.text,
    );

    if (mounted) {
      setState(() {
        savedCellQtyIndex = selectedCellQtyIndex;
        savedCellHIndex = selectedCellHIndex;
        savedCellVIndex = selectedCellVIndex;
      });

      MessageDialog().showErrorDialog(
        context,
        localizations.saveComplete,
        localizations.settingsSaved,
      );
    }
  }

  bool validationCellQty() {
    bool rtn = false;

    try {
      final cellH = int.parse(cellData[cellHScrollController.selectedItem]);
      final cellV = int.parse(cellData[cellVScrollController.selectedItem]);
      final cellQ = int.parse(cellQtyData[cellQtyScrollController.selectedItem]);

      if (cellH * cellV == cellQ) rtn = true;
    } catch (e) {}

    return rtn;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        side: const BorderSide(color: AppTheme.white, width: AppTheme.borderNormal),
      ),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(AppLocalizations.of(context)!.settings, style: AppTheme.textHeadline),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context)!.dpcName,
                  style: AppTheme.textHeadline,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: dpcNameTextEditingController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.dpcName,
                  labelStyle: AppTheme.textMedium,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  fillColor: AppTheme.white,
                  filled: true,
                ),
                onChanged: (value) {
                  // 서버 주소 변경 시 처리
                },
              ),
              const SizedBox(height: 20),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context)!.apiServer,
                  style: AppTheme.textHeadline,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: apiTextEditingController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.url,
                  labelStyle: AppTheme.textMedium,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  fillColor: AppTheme.white,
                  filled: true,
                ),
                onChanged: (value) {
                  // 서버 주소 변경 시 처리
                },
              ),
              const SizedBox(height: 20),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context)!.centerCode,
                  style: AppTheme.textHeadline,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: plantCdTextEditingController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.plantCode,
                  labelStyle: AppTheme.textMedium,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  fillColor: AppTheme.white,
                  filled: true,
                ),
                onChanged: (value) {
                  // 서버 주소 변경 시 처리
                },
              ),
              const SizedBox(height: 20),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context)!.cellSettings,
                  style: AppTheme.textHeadline,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(
                          width: 120,
                          child: Text(
                            AppLocalizations.of(context)!.total,
                            style: AppTheme.textMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: Text(
                            AppLocalizations.of(context)!.horizontal,
                            style: AppTheme.textMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(
                          width: 120,
                          child: Text(
                            AppLocalizations.of(context)!.vertical,
                            style: AppTheme.textMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          ),
                          child: CupertinoPicker(
                            scrollController: cellQtyScrollController,
                            itemExtent: 32,
                            onSelectedItemChanged: (index) {
                              setState(() {
                                selectedCellQtyIndex = index;
                              });
                            },
                            children:
                                cellQtyData
                                    .map(
                                      (value) => Text(
                                        value,
                                        style: AppTheme.textMedium.copyWith(
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),
                        ),
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          ),
                          child: CupertinoPicker(
                            scrollController: cellHScrollController,
                            itemExtent: 32,
                            onSelectedItemChanged: (index) {
                              setState(() {
                                selectedCellHIndex = index;
                              });
                            },
                            children:
                                cellData
                                    .map(
                                      (value) => Text(
                                        value,
                                        style: AppTheme.textMedium.copyWith(
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),
                        ),
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppTheme.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusM),
                          ),
                          child: CupertinoPicker(
                            scrollController: cellVScrollController,
                            itemExtent: 32,
                            onSelectedItemChanged: (index) {
                              setState(() {
                                selectedCellVIndex = index;
                              });
                            },
                            children:
                                cellData
                                    .map(
                                      (value) => Text(
                                        value,
                                        style: AppTheme.textMedium.copyWith(
                                          color: AppTheme.primaryColor,
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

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
                      _saveConfiguration();
                    },
                    child: Text(
                      AppLocalizations.of(context)!.apply,
                      style: AppTheme.textMedium,
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.white,
                      overlayColor: AppTheme.primaryColor,
                    ),
                    onPressed: () => Navigator.pop(context, 'close'),
                    child: Text(
                      AppLocalizations.of(context)!.close,
                      style: AppTheme.textMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
