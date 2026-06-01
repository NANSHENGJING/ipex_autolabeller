import 'dart:async';
import 'dart:io'; // 플랫폼 체크

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyraon_dpc_m/controllers/auth_controller.dart';
import 'package:window_manager/window_manager.dart'; // 창 크기 설정 라이브러리

import '../util/encrypted_preferences.dart';
import '../util/logger.dart';
import './provider/basic_info.dart';
import './provider/screen_size.dart';
import './views/view_0001.dart';
import './views/view_0002.dart';
import 'controllers/api_controller.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';

String langCd = 'KOR';
String cmpyId = '';
String fcltsId = '';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// 윈도우 환경에서 실행될 주기적 작업 함수
// Future<void> windowsTask(Timer timer) async {
//   debugPrint('Windows 환경: 10초마다 실적 전송 중...');
//   // 여기에 윈도우용 서버 통신 로직을 추가
//   await Biz().uploadPickInfo(langCd, cmpyId, fcltsId);
//   await Biz().hasNotUploadedData();
// }

// 윈도우용 타이머 시작 함수
// void _startWindowsTask() {
//   Timer.periodic(const Duration(seconds: 10), windowsTask);
// }

void main() async {
  // 창 크기 설정
  final double windowWidth = 1024 /*좌우측 창틀*/;
  final double windowHeight = 768 /*하단 창틀, 상단 타이틀바*/;

  WidgetsFlutterBinding.ensureInitialized();

  await AppLogger.init(); // 로거 초기화

  //가로모드 고정
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  if (Platform.isWindows) {
    await windowManager.ensureInitialized(); // 🔥 여기 꼭 추가!
    await windowManager.setSize(Size(windowWidth, windowHeight)); // 창 크기 설정
    windowManager.waitUntilReadyToShow().then((_) async {
      // await windowManager.setFullScreen(true); // 풀스크린 모드 설정
      await windowManager.setTitleBarStyle(
        TitleBarStyle.hidden,
        // TitleBarStyle.normal,
        windowButtonVisibility: false,
      ); // 타이틀바 숨김
      await windowManager.show(); // 창 표시
      await Future.delayed(const Duration(milliseconds: 100));
    });
  }

  cmpyId = await EncryptedPreferences.getDecryptedString('plantCd') ?? '';
  fcltsId = await EncryptedPreferences.getDecryptedString('dpcName') ?? '';
  final String urlText = await EncryptedPreferences.getDecryptedString('urlText') ?? '';

  // API 초기화
  ApiController.init(
    baseUrl: urlText,
    headers: {'Content-Type': 'application/json; charset=UTF-8'},
  );

  // Auth 초기화 main에는 ref사용 불가이므로 ProviderContainer를 사용하여 초기화
  // 폴링이 시작되기 전에 콜백이 등록을 위해 container 생성
  final container = ProviderContainer(); //provider 인스턴스 담는 저장소 생성
  final authNotifier = container.read(
    authNotifierProvider.notifier,
  ); //authNotifier 인스턴스 가져오기

  // 토큰 가져오기, 토큰 갱신 핸들러 설정
  ApiController.setAuthCallbacks(
    tokenGetter: () => authNotifier.getAccessToken(), //토큰 가져오기
    tokenRefresher: () => authNotifier.refreshAccessToken(), //토큰 갱신
  );

  // 토큰 무효 처리 핸들러 설정
  ApiController.setInvalidTokenHandler(() async {
    await authNotifier.logout(); // 로그아웃
    await navigatorKey.currentState?.pushNamedAndRemoveUntil(
      '/View0001',
      (route) => false,
    );
  });

  // _startWindowsTask();

  //provider 저장소 연결
  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basicInfo = ref.watch(basicInfoProvider);
    // final isLoggedIn = ref.watch(authNotifierProvider).isLoggedIn; // 로그인 여부

    return MaterialApp(
      navigatorKey: navigatorKey,
      theme: AppTheme.theme,
      localizationsDelegates: const [
        // 로컬라이제이션 설정
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales, // 지원하는 로케일 설정
      locale: basicInfo.locale, // 현재 로케일 설정
      // initialRoute: '/View0001', // 초기 라우트는 AppLoadingScreen이 끝나고 DpcFlutterStandAlone에서 처리하므로 여기서는 제거
      routes: {
        '/View0001': (context) => const View0001(),
        '/View0002': (context) => const View0002(),
      },
      home: const View0001(), // 로그인 여부에 따라 화면 이동
    );
  }
}

class AppLoadingScreen extends StatefulWidget {
  const AppLoadingScreen({super.key});

  @override
  AppLoadingScreenState createState() => AppLoadingScreenState();
}

class AppLoadingScreenState extends State<AppLoadingScreen> {
  int initCount = 0;
  List<String> imagePaths = ['assets/icon/app_icon.png', 'assets/icon/top_logo.png'];

  late AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _startAppInitialization();
  }

  // 빌드 직후 이미지 미리 로딩하기!
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (var path in imagePaths) {
      precacheImage(AssetImage(path), context);
    }
  }

  Future<void> _startAppInitialization() async {
    try {
      // 1. 사운드 재생 시작 (비동기지만 기다리지 않고 바로 다음 진행 가능)
      unawaited(_audioPlayer.play(AssetSource('audios/nouveau-jingle-netflix.mp3')));

      // 2. 첫 번째 대기
      await Future.delayed(const Duration(seconds: 2));

      // 3. 이미지 변경 (Mounted 체크는 필수!)
      if (mounted) {
        setState(() {
          initCount = 1;
        });
      }

      // 4. 두 번째 대기 (이미지가 바뀐 상태를 충분히 보여줌)
      await Future.delayed(const Duration(seconds: 2));

      // 5. 화면 이동
      if (mounted) {
        unawaited(
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ApFlutterStandAlone()),
          ),
        );
      }
    } catch (e) {
      AppLogger.d("초기화 중 에러 발생: $e");
      // 에러 발생 시에도 메인 화면으로 이동시켜서 앱이 멈추지 않게 하기
      if (mounted) {
        unawaited(
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ApFlutterStandAlone()),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ✨ 배경색을 다르게 변경해 보세요!
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 400, height: 400, child: Image.asset(imagePaths[initCount])),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.white,
              ), // ✨ 또는 이 색상을 배경과 대비되게 변경하세요.
            ),
            const SizedBox(height: 20),
            const Text(
              'Loading...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ApFlutterStandAlone extends ConsumerWidget {
  const ApFlutterStandAlone({super.key});

  void _updateScreenSize(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;

    ref
        .read(screenSizeProvider.notifier)
        .setScreenSize(
          height: screenHeight,
          width: screenWidth,
          devicePixelRatio: pixelRatio,
        );
  }

  void initIndicator() async {
    final String usePIKey = 'usePI';
    final usePI = await EncryptedPreferences.getDecryptedBool(usePIKey) ?? false;
    await EncryptedPreferences.setEncryptedBool(usePIKey, usePI);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 화면 크기 업데이트 로직을 빌드 완료 후 실행되도록 변경
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScreenSize(context, ref);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      initIndicator();
    });

    return Scaffold(
      body: Navigator(
        initialRoute: '/View0001',
        onGenerateRoute: (settings) {
          Widget page;
          switch (settings.name) {
            case '/View0001':
              page = const View0001();
              break;
            case '/View0002':
              page = const View0002();
              break;
            default:
              page = const Text('Error: Unknown route'); // 에러 처리
          }
          return MaterialPageRoute(builder: (context) => page, settings: settings);
        },
      ),
    );
  }
}
