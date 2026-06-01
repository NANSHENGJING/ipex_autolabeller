import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pyraon_dpc_m/views/dialogs/relogin_dialog.dart';
import 'package:pyraon_dpc_m/views/inner_views/add_box.dart';
import 'package:pyraon_dpc_m/views/inner_views/api_sample.dart';
import 'package:pyraon_dpc_m/views/inner_views/complete_inspection.dart';
import 'package:pyraon_dpc_m/views/inner_views/packaging_manage.dart';
import 'package:pyraon_dpc_m/views/inner_views/quantity_inspection.dart';
import 'package:pyraon_dpc_m/views/inner_views/screen_sample.dart';
import 'package:pyraon_dpc_m/views/inner_views/simple_inspection.dart';
import 'package:pyraon_dpc_m/views/inner_views/single_piece.dart';
import 'package:pyraon_dpc_m/views/inner_views/status_manage.dart';
import 'package:window_manager/window_manager.dart'; // 창 크기 설정 라이브러리

import '../../util/service/common_port_service.dart';
//add by bylee 20250520 for serial_port_service
import '../../util/service/serial_port_service.dart';
import '../bcu/services/bcu/bcu_service.dart';
// BCU Imports
import '../bcu/services/bcu/global_bcu.dart';
import '../bcu/services/bcu/transport/desktop_serial_transport.dart'
    as bcu_desktop;
import '../l10n/app_localizations.dart';
import '../pi/controllers/indicator_controller.dart';
import '../pi/services/picking_indicator/global_picking_indicator.dart';
import '../pi/services/picking_indicator/picking_indicator_service.dart';
import '../pi/services/picking_indicator/transport/desktop_serial_transport.dart';
import '../provider/basic_info.dart';
import '../theme/app_theme.dart';
import '../util/encrypted_preferences.dart';
import '../views/dialogs/configuration_dialog.dart';
import '../views/dialogs/language_dialog.dart';
import '../views/dialogs/peripheral_dialog.dart';
import '../views/dialogs/peripheral_scanner_dialog.dart';
import '../views/dialogs/rest_dialog.dart';

class View0002 extends ConsumerStatefulWidget {
  const View0002({super.key});

  @override
  ConsumerState<View0002> createState() => _View0002State();
}

class _View0002State extends ConsumerState<View0002>
    with WidgetsBindingObserver {
  _View0002State() {
    _screens = [
      // const ApiSample(),
      // const ScreenSample(),
      // const SinglePieceView(),
      const CompleteInspectionView(),
      // const QuantityInspectionView(),
      // const SimpleInspectionView(),
      // const PackagingManageView(),
      // const StatusManageView(),
      // const AddBoxView(),
    ];
  }
  String typeText = 'standAlone';
  int _selectedIndex = 0;
  String strIdentifier = '';
  String version = '0.1';

  Timer? _sessionTimer;
  bool _isReLoginDialogShowing = false;
  DateTime _lastActionTime = DateTime.now();

  List<Widget> _screens = [];

  //add by bylee 20250520 for serial_port_service
  bool useScanner = false; // PI 사용 여부
  bool useScanner2 = false; // PI 사용 여부
  final String _useScannerKey = 'useScanner';
  final String _useScannerKey2 = 'useScanner2';
  final String _scannerPortKey = 'scannerPortKey';
  final String _scannerPortKey2 = 'scannerPortKey2';
  String portName = '';
  String portName2 = '';
  late DateTime _now;
  Timer? _timer;

  String get _formattedDateTime =>
      DateFormat('yyyy-MM-dd HH:mm:ss').format(_now);

  @override
  void initState() {
    super.initState();
    _initializeData();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _now = DateTime.now());
    });

    // 12시간 세션 체크 타이머
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      await _checkSession();
    });

    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _initializeData() async {
    scannerPortService1 = serialPortService;
    scannerPortService2 = serialPortService2;

    useScanner =
        await EncryptedPreferences.getDecryptedBool(_useScannerKey) ?? false;
    useScanner2 =
        await EncryptedPreferences.getDecryptedBool(_useScannerKey2) ?? false;
    portName =
        await EncryptedPreferences.getDecryptedString(_scannerPortKey) ?? '';
    portName2 =
        await EncryptedPreferences.getDecryptedString(_scannerPortKey2) ?? '';

    // Connect to scanners if enabled
    if (useScanner && portName.isNotEmpty) {
      await scannerPortService1.connect(portName);
    }
    if (useScanner2 && portName2.isNotEmpty) {
      await scannerPortService2.connect(portName2);
    }

    await _initPickingIndicator();
    await _initBcu();

    await _loadVersion();
  }

  /// 세션 체크
  Future<void> _checkSession() async {
    final now = DateTime.now();

    // 12시간 절대 만료 체크
    final loginAtSec = await EncryptedPreferences.getDecryptedInt(
      'auth_login_at',
    );
    if (loginAtSec != null) {
      final loginAt = DateTime.fromMillisecondsSinceEpoch(loginAtSec * 1000);
      final elapsed = now.difference(loginAt);
      if (elapsed.inHours >= 12) {
        _showReLoginDialog();
        return;
      }
    }

    // 1시간 비활성 체크 (현재 테스트: 15초)
    final inactiveDuration = now.difference(_lastActionTime);
    if (inactiveDuration.inHours >= 1) {
      _showReLoginDialog();
    }
  }

  /// 로그인 다이얼로그 띄우기
  void _showReLoginDialog() {
    if (!mounted || _isReLoginDialogShowing) return;
    _isReLoginDialogShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ReLoginDialog(),
    ).then((_) {
      // 로그인 다이얼로그 닫힌 후 처리
      _isReLoginDialogShowing = false; // 로그인 다이얼로그 닫기
      _lastActionTime = DateTime.now(); // 1시간 비활성 타이머 리셋
    });
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      version = '${info.version} (build ${info.buildNumber})';
    });
  }

  Future<void> _initPickingIndicator() async {
    final String usePIKey = 'usePI';
    final String indicatorPortKey = 'indicatorPortKey';
    //final prefs = await SharedPreferences.getInstance();
    final usePI =
        await EncryptedPreferences.getDecryptedBool(usePIKey) ?? false;
    final cellQty = await EncryptedPreferences.getDecryptedInt('cellQty') ?? 0;
    String indicatorPort = '';

    try {
      if (usePI) {
        indicatorPort =
            await EncryptedPreferences.getDecryptedString(indicatorPortKey) ??
            '';

        if (globalPickingIndicatorService == null) {
          final transport = DesktopSerialTransport(indicatorPort);
          globalPickingIndicatorService = PickingIndicatorService(transport);
        }

        await globalPickingIndicatorService!.initialize();

        final indicatorController = IndicatorController(
          globalPickingIndicatorService!,
        );

        await Future.delayed(const Duration(milliseconds: 1000)); // 약간의 딜레이 추가

        for (int index = 0; index < cellQty; index++) {
          await indicatorController.indicatorOff(index + 1);
        }

        // service.dispose(); // Global service should be kept alive
      }
    } catch (e) {
      debugPrint('포트사용불가');
    }
  }

  Future<void> _initBcu() async {
    final String useBcuKey = 'useBcu';
    final String bcuPortKey = 'bcuPortKey';

    final useBcu =
        await EncryptedPreferences.getDecryptedBool(useBcuKey) ?? false;
    String bcuPort = '';

    try {
      if (useBcu) {
        bcuPort =
            await EncryptedPreferences.getDecryptedString(bcuPortKey) ?? '';

        if (globalBcuService == null) {
          final transport = bcu_desktop.BcuDesktopSerialTransport(bcuPort);
          globalBcuService = BcuService(transport);
        }

        await globalBcuService!.initialize();
        // globalBcuService should be kept alive
      }
    } catch (e) {
      debugPrint('BCU 포트사용불가: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _sessionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final basicInfo = ref.watch(basicInfoProvider);
    final localizations = lookupAppLocalizations(basicInfo.locale);

    return Listener(
      onPointerDown: (_) {
        _lastActionTime = DateTime.now();
      }, // 포인터 다운 캡처
      onPointerSignal: (_) {
        _lastActionTime = DateTime.now();
      }, // 휠 스크롤 캡처

      child: Scaffold(
        body: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: AppTheme.baseWidth,
            height: AppTheme.baseHeight,
            child: Column(
              children: [
                Container(
                  width: AppTheme.baseWidth,
                  height: 78,
                  decoration: const BoxDecoration(color: AppTheme.primaryColor),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // 좌측: 뒤로가기 + 앱명
                      Positioned(
                        left: 50,
                        child: Text(
                          "AMORE PACIFIC",
                          style: AppTheme.textLarge.copyWith(
                            color: AppTheme.white,
                          ),
                        ),
                      ),

                      // 중앙: 타이틀 (항상 AppBar 정중앙)
                      Center(
                        child: Text(
                          'IPEX',
                          style: AppTheme.textLarge.copyWith(
                            color: AppTheme.white,
                          ),
                        ),
                      ),

                      // 우측: 배지 + 실시간 시간 (오른쪽 끝 16)
                      Positioned(
                        right: 10,
                        top: 0,
                        bottom: 0,
                        child: Row(
                          children: [
                            _divider(),
                            const SizedBox(width: 20),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _BadgeChip(label: 'DPC-III'),
                                    SizedBox(width: 10),
                                    _BadgeChip(label: 'P73'),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _formattedDateTime,
                                  style: AppTheme.textMedium.copyWith(
                                    color: AppTheme.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: AppTheme.baseWidth,
                  height: 2,
                  decoration: const BoxDecoration(color: AppTheme.dividerColor),
                ),

                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: _screens[_selectedIndex],
                        ),
                      ),
                      _buildSidebar(),
                    ],
                  ),
                ),

                Container(
                  height: 50,
                  color: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'APEX 하단 상태바 표시 영역',
                          style: AppTheme.textMedium.copyWith(
                            color: AppTheme.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      item('APEX'),
                      separator(),
                      item('테스트'),
                      separator(),
                      item('${localizations.version}: $version'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: ExpandableFab.location,
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 50),
          child: ExpandableFab(
            type: ExpandableFabType.up,
            distance: 70.0,
            fanAngle: 180.0,
            children: [
              FloatingActionButton(
                heroTag: 'logout',
                tooltip: localizations.logout ?? 'Logout',
                onPressed: () async {
                  await closeDialog();
                },
                child: const Icon(Icons.logout),
              ),
              FloatingActionButton(
                heroTag: 'FullScreen',
                tooltip: 'FULL SCREEN',
                onPressed: () async {
                  _fullScreen();
                },
                child: const Icon(Icons.fullscreen),
              ),
              FloatingActionButton(
                heroTag: 'scannerSettings',
                tooltip: localizations.scannerSettings ?? 'Scanner Settings',
                onPressed: () async {
                  await openPeripheralScannerDialog();
                },
                child: const Icon(Icons.barcode_reader),
              ),
              FloatingActionButton(
                heroTag: 'systemSettings',
                tooltip: localizations.systemSettings ?? 'System Settings',
                onPressed: () async {
                  await openPeripheralDialog();
                },
                child: const Icon(Icons.shopping_cart),
              ),
              FloatingActionButton(
                heroTag: 'environmentSettings',
                tooltip:
                    localizations.environmentSettings ?? 'Environment Settings',
                onPressed: () async {
                  await openConfigurationDialog();
                },
                child: const Icon(Icons.settings),
              ),
              FloatingActionButton(
                heroTag: 'LanguageSettings',
                tooltip: 'Language Settings',
                onPressed: () async {
                  await openLanguageDialog();
                },
                child: const Icon(Icons.language),
              ),
            ],
          ),
        ),
      ), // Scaffold
    ); // Listener
  }

  Future<void> openConfigurationDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return const ConfigurationDialog();
      },
    );
  }

  Future<void> openPeripheralDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return const PeripheralDialog();
      },
    );
  }

  Future<void> openPeripheralScannerDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return const PeripheralScannerDialog();
      },
    );
  }

  Future<void> openRestDialog() async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return const RestDialog();
      },
    );
  }

  Future<void> openLanguageDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return const LanguageDialog();
      },
    );
  }

  Future<void> _fullScreen() async {
    final bool isFullScreen = await windowManager.isFullScreen();
    if (isFullScreen) {
      await windowManager.setFullScreen(false); // 풀스크린 모드 설정
      await windowManager.setTitleBarStyle(
        TitleBarStyle.normal,
        windowButtonVisibility: true,
      ); // 타이틀바 숨김
    } else {
      await windowManager.setFullScreen(true); // 풀스크린 모드 설정
      await windowManager.setTitleBarStyle(
        TitleBarStyle.hidden,
        windowButtonVisibility: false,
      ); // 타이틀바 숨김
    }
  }

  // ─── 사이드바 ──────────────────────────────────────────────────────────
  static const _navItems = [
    // (index: 0, icon: Icons.api, label: 'API'),
    // (index: 1, icon: Icons.grid_view, label: '화면'),
    // (index: 2, icon: Icons.fact_check, label: '싱글피스'),
    (index: 0, icon: Icons.assignment_turned_in, label: '전수검품'),
    // (index: 4, icon: Icons.calculate, label: '수량검품'),
    // (index: 5, icon: Icons.inventory_2, label: '단순검품'),
    // (index: 6, icon: Icons.move_to_inbox, label: '포장관리'),
    // (index: 7, icon: Icons.bar_chart, label: '현황관리'),
    // (index: 8, icon: Icons.add_box, label: '박스추가'),
  ];

  Widget _buildSidebar() {
    return Container(
      width: 70,
      color: AppTheme.primaryColor,
      child: SingleChildScrollView(
        child: Column(
          children:
              _navItems
                  .map(
                    (item) => _sidebarItem(item.index, item.icon, item.label),
                  )
                  .toList(),
        ),
      ),
    );
  }

  Widget _sidebarItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? Colors.white.withValues(alpha: 0.15)
                  : Colors.transparent,
          border:
              isSelected
                  ? const Border(
                    left: BorderSide(color: Colors.white, width: 3),
                  )
                  : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTheme.textSmall.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> closeDialog() async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        final localizations = lookupAppLocalizations(
          ref.read(basicInfoProvider).locale,
        );
        return AlertDialog(
          content: SizedBox(
            height: 260,
            child: Column(
              children: [
                const Icon(
                  Icons.warning,
                  size: 200,
                  color: AppTheme.primaryColor,
                ),
                Text(
                  localizations.logoutConfirm ?? 'You will be logged out',
                  style: AppTheme.textHeadline,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // 현재 화면 제거
                Navigator.pop(context); // 이전 화면 제거
                Navigator.pushNamed(context, '/View0001');
              },
              style: AppTheme.alertConfirmButtonStyle,
              child: Text(
                localizations.confirm ?? 'Confirm',
                style: AppTheme.textLarge,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _divider() {
    return SizedBox(
      height: 88 * 0.6,
      child: VerticalDivider(
        color: AppTheme.white.withValues(alpha: 0.4),
        width: 1,
        thickness: 1,
      ),
    );
  }

  Widget item(String text) =>
      Text(text, style: AppTheme.textSmall.copyWith(color: AppTheme.white));

  Widget separator() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Text('|', style: AppTheme.textSmall.copyWith(color: AppTheme.white)),
  );
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.white),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
      ),
      child: Text(
        label,
        style: AppTheme.textMedium.copyWith(color: AppTheme.white),
      ),
    );
  }
}
