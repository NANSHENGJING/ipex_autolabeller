import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pyraon_dpc_m/controllers/auth_controller.dart';
import 'package:pyraon_dpc_m/views/widgets/ap_index.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:window_manager/window_manager.dart'; // 창 크기 설정 라이브러리

import '../../l10n/app_localizations.dart';
import '../../provider/basic_info.dart';
import '../../util/service/common_port_service.dart';
//add by bylee 20250520 for serial_port_service
import '../../util/service/serial_port_service.dart';
import '../theme/app_theme.dart';
import '../util/encrypted_preferences.dart';
import '../views/dialogs/configuration_dialog.dart';
import '../views/dialogs/language_dialog.dart';
import '../views/dialogs/message_dialog.dart';
import '../views/dialogs/peripheral_device_analyze_dialog.dart';
import '../views/dialogs/peripheral_device_dialog.dart';
import '../views/dialogs/peripheral_dialog.dart';
import '../views/dialogs/peripheral_scanner_dialog.dart';

class View0001 extends ConsumerStatefulWidget {
  const View0001({super.key});

  @override
  ConsumerState<View0001> createState() => _View0001State();
}

class _View0001State extends ConsumerState<View0001> {
  static const _loginGradient = LinearGradient(
    colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  bool isChecked = false; // 체크박스 상태

  final TextEditingController textControllerPlant = TextEditingController();
  final TextEditingController textControllerId = TextEditingController();
  final TextEditingController textControllerPw = TextEditingController();

  List<Map<String, dynamic>> dataList = [];

  final List<Map<String, String>> listLang = [
    {'code': 'KOR', 'label': '한글(Korean)'},
    {'code': 'ENG', 'label': 'ENGLISH'},
    {'code': 'JPN', 'label': '日本語'},
    {'code': 'CHN', 'label': '中文'},
    {'code': 'DEU', 'label': 'Deutsch'},
    {'code': 'FRA', 'label': 'Français'},
    {'code': 'RUS', 'label': 'Русский'},
    {'code': 'ESP', 'label': 'Español'},
  ]; // 드롭다운 아이템
  String? selectedItem = 'KOR'; // 초기 선택 값

  // 업데이트 관련 변수
  String latestVersion = '1.0.0'; // 최신 버전
  String currentVersion = '1.0.0'; // 현재 버전
  String keywordId = 'keywordId'; // 키워드 ID
  String downloadUrlWindows = 'http://localhost:8080/update.exe'; // 다운로드 URL
  String downloadUrl = ''; // 다운로드 URL
  bool isUpdateAvailable = false; // 업데이트 가능 여부

  //add by bylee 20250520 for serial_port_service
  bool useScanner = false; // PI 사용 여부
  bool useScanner2 = false; // PI 사용 여부
  final String _useScannerKey = 'useScanner';
  final String _useScannerKey2 = 'useScanner2';
  final String _scannerPortKey = 'scannerPortKey';
  final String _scannerPortKey2 = 'scannerPortKey2';
  String portName = '';
  String portName2 = '';

  // Locale _selectedLocale = Locale('ko');

  FlutterTts flutterTts = FlutterTts();

  // 화면에 보여줄 진행률 퍼센트 (0.0부터 1.0까지 차오릅니다!)
  double _progress = 0.0;
  // 현재 어떤 작업을 하고 있는지 알려주는 안내 문구
  String _statusMessage = "업데이트 확인중...";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    _initializeData();
    _loadVersion();
    _initTts();
  }

  @override
  void dispose() {
    flutterTts.stop(); // 재생 중인 음성 중지

    super.dispose();
  }

  // 🛠 비동기 데이터 로딩
  Future<void> _initializeData() async {
    useScanner = await EncryptedPreferences.getDecryptedBool(_useScannerKey) ?? false;
    useScanner2 = await EncryptedPreferences.getDecryptedBool(_useScannerKey2) ?? false;
    portName = await EncryptedPreferences.getDecryptedString(_scannerPortKey) ?? '';
    portName2 = await EncryptedPreferences.getDecryptedString(_scannerPortKey2) ?? '';

    scannerPortService1 = serialPortService;
    scannerPortService2 = serialPortService2;

    //스캐너 사용 시 스캐너 오픈
    if (useScanner) {
      // 스캐너 #1 연결
      await scannerPortService1.connect(portName);
    }
    if (useScanner2) {
      // 스캐너 #2 연결
      await scannerPortService2.connect(portName2);
    }

    // 저장된 로그인 ID와 회사 ID를 가져옵니다.
    await _getSavedLoginId();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => currentVersion = info.version);
  }

  Future<void> _initTts() async {
    // 음성 준비 완료 시 콜백
    flutterTts.setStartHandler(() {
      setState(() {
        debugPrint("TTS 시작!");
      });
    });

    // 음성 완료 시 콜백
    flutterTts.setCompletionHandler(() {
      setState(() {
        debugPrint("TTS 완료!");
      });
    });

    // 에러 발생 시 콜백
    flutterTts.setErrorHandler((msg) {
      setState(() {
        debugPrint("TTS 에러 발생: $msg");
      });
    });

    // 언어 설정 (한국어)
    await flutterTts.setLanguage("ko-KR");
    // 음성 높이 설정 (기본값 1.0, 0.5~2.0)
    await flutterTts.setPitch(1.0);
    // 음성 속도 설정 (기본값 0.5, 0.0~1.0)
    await flutterTts.setSpeechRate(0.7);

    await flutterTts.setVolume(1.0); // 음량 설정 (0.0~1.0)
    await flutterTts.setVoice({"name": "Microsoft Ayumi"}); // 음성 설정

    // 사용 가능한 음성 목록 가져오기 (선택 사항)
    final List<dynamic> voices = await flutterTts.getVoices;
    debugPrint("Available voices: $voices");
  }

  // 텍스트를 음성으로 변환하여 말하기
  Future<void> _speak(String text) async {
    if (text.isNotEmpty) {
      // await flutterTts.speak(text);
      setState(() {
        debugPrint("TTS 음성 출력: $text");
      });
    }
  }

  void pressedBtnLogIn() async {
    if (textControllerPlant.text.trim().isEmpty ||
        textControllerId.text.trim().isEmpty ||
        textControllerPw.text.trim().isEmpty) {
      MessageDialog().showErrorDialog(context, '로그인 실패', '로그인 정보를 입력해주세요.');
      return;
    }

    if (await openPeripheralDeviceAnalyzeDialog()) {
      await checkLogIn(
        textControllerPlant.text.trim(),
        textControllerId.text.trim(),
        textControllerPw.text.trim(),
        selectedItem.toString().trim(),
      );
    }
  }

  String uint8ListToHex(Uint8List data) {
    return data.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> checkLogIn(
    String strPlant,
    String strId,
    String strPw,
    String strLang,
  ) async {
    //add code here : 아이디와 패스워드로 로그인을 시도하고 정상이면 메인화면으로 이동한다.
    bool bConfirm = false;

    final result = await ref
        .read(authNotifierProvider.notifier)
        .login(cmpyId: strPlant, userId: strId, userPw: strPw);
    if (result['code'] == 'SUCCESS') {
      bConfirm = true;
    }

    if (bConfirm) {
      //로그인 성공
      await _speak('어서오세요. 업무를 시작합니다.');
      await Future.delayed(const Duration(seconds: 4));
      //로그인 정보 저장

      //final prefs = await SharedPreferences.getInstance();
      await EncryptedPreferences.setEncryptedString('savedId', isChecked ? strId : '');
      await EncryptedPreferences.setEncryptedString(
        'savedPlant',
        isChecked ? strPlant : '',
      );

      await EncryptedPreferences.setEncryptedBool('saveLoginId', isChecked);

      // 로그인 아이디 저장
      ref.read(basicInfoProvider.notifier).setId(strId);

      textControllerPw.text = '';
      if (mounted) {
        Navigator.pop(context); // 현재 화면 닫기
        // 메인 화면으로 이동
        await Navigator.pushNamed(context, '/View0002');
      }
    } else {
      //로그인 실패
      await _speak(result['Message'] ?? '로그인 실패'); // 음성으로 실패 메시지 읽기
      if (mounted) {
        await ApAlertDialog.show(
          context: context,
          title: '오류',
          message: result['Message'] ?? '오류가 발생했습니다.',
          confirmText: '확인',
          showCancelButton: false,
        );
      }
    }
  }

  Future<void> _getSavedLoginId() async {
    final String? savedId = await EncryptedPreferences.getDecryptedString('savedId');
    final String? savedPlant = await EncryptedPreferences.getDecryptedString(
      'savedPlant',
    );
    isChecked = await EncryptedPreferences.getDecryptedBool('saveLoginId') ?? false;

    if (savedId != null) {
      textControllerId.text = savedId;
    }
    if (savedPlant != null) {
      textControllerPlant.text = savedPlant;
    }
  }

  Future<void> openConfigurationDialog() async {
    showDialog(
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

  Future<void> openPeripheralDeviceDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return const PeripheralDeviceDialog();
      },
    );
  }

  Future<bool> openPeripheralDeviceAnalyzeDialog() async {
    return await showDialog(
              context: context,
              builder: (dialogContext) {
                return const PeripheralDeviceAnalyzeDialog();
              },
            ) ==
            'YES'
        ? true
        : false;
  }

  Future<void> openPeripheralScannerDialog() async {
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return const PeripheralScannerDialog();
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
    setState(() {});
  }

  Future<void> closeDialog() async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        final localizations = AppLocalizations.of(context)!;
        return AlertDialog(
          content: SizedBox(
            height: 260,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber, size: 180, color: AppTheme.primaryColor),
                const SizedBox(height: 16),
                Flexible(
                  child: Text(
                    localizations.appExit,
                    style: AppTheme.textHeadline,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                exit(0);
              },
              style: AppTheme.alertConfirmButtonStyle,
              child: Text(localizations.confirm, style: AppTheme.textMedium),
            ),
          ],
        );
      },
    );
  }

  //자동 업데이트 기능이 구현되어 있지 않으므로, 업데이트가 필요한 경우 다운로드 페이지로 이동하는 UI를 보여준다.
  Widget _newVersion() {
    final localizations = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            localizations.newVersionAvailable,
            style: const TextStyle(fontSize: 48, color: Colors.amber),
          ),
          Text(
            '${localizations.currentVersion} : $currentVersion',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          GestureDetector(
            onTap: () async {
              await launchUrl(
                Uri.parse(downloadUrl),
                mode: LaunchMode.externalApplication,
              );
              exit(0);
            },
            child: Text(
              '${localizations.latestVersion} : $latestVersion',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> runLightUpdate() async {
    // 1. 서버에서 새로운 app.so 파일을 다운로드했다고 가정
    // (임시 폴더에 new_app.so 라는 이름으로 저장해 둡니다)
    final String downloadedNewAppSo = 'C:\\Temp\\new_app.so';

    // 2. 기존 앱의 알맹이 파일 위치와 실행 파일 이름
    final String targetAppSo = 'data\\app.so';
    final String myAppExeName = 'ManagerApp.exe'; //  앱의 실제 실행 파일 이름으로 변경

    // 3. 파일 바꿔치기를 도와줄 스크립트(bat) 내용
    final String batScriptContent = '''
                              @echo off
                              echo 업데이트를 적용 중입니다. 잠시만 기다려주세요...
                              timeout /t 2 /nobreak > NUL
                              copy /y "$downloadedNewAppSo" "$targetAppSo"
                              start "" "$myAppExeName"
                              del "%~0"
                              ''';

    // 4. 스크립트를 실제 파일로 만들고 실행
    final File updateBatFile = File('update.bat');
    await updateBatFile.writeAsString(batScriptContent);

    await Process.start('cmd', ['/c', 'update.bat']);

    // 5. 플러터 앱 즉시 종료 (스크립트가 덮어쓰기를 할 수 있도록)
    exit(0);
  }

  Future<void> _startDownloadWithProgress() async {
    const String newAppFileUrl = "https://my-server.com/app.so"; // 새 알맹이 파일 주소

    try {
      setState(() {
        _statusMessage = "새로운 파일을 내려받는 중이에요!";
      });

      final HttpClient client = HttpClient();
      final HttpClientRequest request = await client.getUrl(Uri.parse(newAppFileUrl));
      final HttpClientResponse response = await request.close();

      // 1. 전체 파일 크기를 확인
      final int totalBytes = response.contentLength;
      int receivedBytes = 0;

      final File tempFile = File('C:\\Temp\\new_app.so');
      final fileSink = tempFile.openWrite();

      // 2. 파일을 조각조각 받을 때마다 이 부분이 실행
      response.listen(
        (List<int> chunk) {
          // 받은 조각의 크기만큼 더해줌
          receivedBytes += chunk.length;
          fileSink.add(chunk);

          // 3. 화면을 다시 그려달라고 요청 (진행률 계산)
          setState(() {
            _progress = receivedBytes / totalBytes;
            _statusMessage = "열심히 내려받는 중... ${(_progress * 100).toStringAsFixed(1)}%";
          });
        },
        onDone: () async {
          // 4. 다운로드가 모두 끝나면 마무리 작업
          await fileSink.close();
          setState(() {
            _statusMessage = "Download complete. Replacing app.so...";
          });

          // '앱 끄고 파일 바꿔치기(runLightUpdate)'를 실행
          await runLightUpdate();
        },
        onError: (e) {
          setState(() {
            _statusMessage = "Download failed.";
          });
        },
        cancelOnError: true,
      );
    } catch (e) {
      setState(() {
        _statusMessage = "Please check your internet connection.";
      });
    }
  }

  Widget _buildMain() {
    final localizations = AppLocalizations.of(context)!;
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: AppTheme.baseWidth,
        height: AppTheme.baseHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFF0F4F8), Color(0xFFCFDEEE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Center(
              child: Container(
                width: 480,
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusL),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.black.withValues(alpha: 0.12),
                      blurRadius: 40,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusL),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_buildCardHeader(), _buildCardForm(localizations)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 32),
      decoration: const BoxDecoration(gradient: _loginGradient),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'IPEX',
            style: AppTheme.textHeadline.copyWith(color: AppTheme.textOnPrimary),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Text(
              'v$currentVersion',
              style: AppTheme.textSmall.copyWith(
                color: AppTheme.white.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardForm(AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApLoginTextField(
            label: '회사코드',
            icon: Icons.business_outlined,
            controller: textControllerPlant,
            hint: '회사코드를 입력하세요',
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          const SizedBox(height: 20),
          ApLoginTextField(
            label: '아이디',
            icon: Icons.person_outline,
            controller: textControllerId,
            hint: '아이디를 입력하세요',
            onSubmitted: (_) => FocusScope.of(context).nextFocus(),
          ),
          const SizedBox(height: 20),
          ApLoginTextField(
            label: '비밀번호',
            icon: Icons.lock_outline,
            controller: textControllerPw,
            isPassword: true,
            hint: '비밀번호를 입력하세요',
            onSubmitted: (_) => pressedBtnLogIn(),
          ),
          const SizedBox(height: 16),

          const SizedBox(height: 14),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => isChecked = !isChecked),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isChecked ? AppTheme.primaryColor : AppTheme.white,
                        border: Border.all(color: AppTheme.primaryColor, width: 1.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child:
                          isChecked
                              ? const Icon(Icons.check, size: 14, color: Colors.white)
                              : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Save Login ID',
                      style: AppTheme.textInputLabel.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildLoginSubmitButton(localizations),
        ],
      ),
    );
  }

  Widget _buildLoginSubmitButton(AppLocalizations localizations) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        gradient: _loginGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.4),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          onTap: pressedBtnLogIn,
          child: Center(
            child: Text(
              localizations.login,
              style: AppTheme.textLarge.copyWith(color: AppTheme.white),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBegin() {
    return isUpdateAvailable ? _newVersion() : _buildMain();
  }

  @override
  Widget build(BuildContext context) {
    // final provider = Provider.of<ScreenSize>(context, listen: false);
    // final basicInfoProvider = Provider.of<BasicInfo>(context);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: _buildBegin(),
      floatingActionButtonLocation: ExpandableFab.location,
      floatingActionButton: ExpandableFab(
        type: ExpandableFabType.up,
        distance: 70.0,
        fanAngle: 180.0,
        children: [
          FloatingActionButton(
            heroTag: 'appExit',
            tooltip: localizations.appExit,
            onPressed: () async {
              await closeDialog();
            },
            child: const Icon(Icons.logout),
          ),
          FloatingActionButton(
            heroTag: 'FullScreen',
            tooltip: 'FULL SCREEN',
            onPressed: () async {
              await _fullScreen();
            },
            child: const Icon(Icons.fullscreen),
          ),
          FloatingActionButton(
            heroTag: 'scannerSettings',
            tooltip: localizations.scannerSettings,
            onPressed: () async {
              await openPeripheralScannerDialog();
            },
            child: const Icon(Icons.barcode_reader),
          ),
          FloatingActionButton(
            heroTag: 'systemSettings',
            tooltip: localizations.systemSettings,
            onPressed: () async {
              await openPeripheralDialog();
            },
            child: const Icon(Icons.shopping_cart),
          ),
          FloatingActionButton(
            heroTag: 'environmentSettings',
            tooltip: localizations.environmentSettings,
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
          FloatingActionButton(
            heroTag: 'Other Devices',
            tooltip: 'Other Devices',
            onPressed: () async {
              await openPeripheralDeviceDialog();
            },
            child: const Icon(Icons.devices),
          ),
          FloatingActionButton(
            heroTag: 'PeripheralDeviceAnalyze',
            tooltip: 'Peripheral Device Analyze',
            onPressed: () async {
              await openPeripheralDeviceAnalyzeDialog();
            },
            child: const Icon(Icons.devices),
          ),
        ],
      ),
    );
  }
}
