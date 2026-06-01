// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get login => '로그인';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => '영어';

  @override
  String get languageJapanese => '일본어';

  @override
  String get languageChinese => '중국어';

  @override
  String get appExit => '앱이 종료됩니다.';

  @override
  String get confirm => '확인';

  @override
  String get cancel => '취소';

  @override
  String get apply => '적용';

  @override
  String get test => '테스트';

  @override
  String get version => '버전';

  @override
  String get settings => '환경 설정';

  @override
  String get dpcName => 'DPC 이름';

  @override
  String get apiServer => 'API 서버';

  @override
  String get url => 'URL';

  @override
  String get centerCode => '센터 코드';

  @override
  String get plantCode => '공장 코드';

  @override
  String get cellSettings => '셀 설정';

  @override
  String get total => '전체';

  @override
  String get horizontal => '가로';

  @override
  String get vertical => '세로';

  @override
  String get peripheralSettings => '주변 장치 설정(PI)';

  @override
  String get usePeripheral => 'PI 사용 여부';

  @override
  String get usePort => '사용 중 포트';

  @override
  String get licenseReset => '라이선스 초기화';

  @override
  String get licenseResetPassword => '라이선스 초기화를 위한 비밀번호를 입력하세요';

  @override
  String get password => '비밀번호';

  @override
  String get reset => '초기화';

  @override
  String get fileUpload => '파일 업로드';

  @override
  String get deviceId => '디바이스 ID';

  @override
  String get remainingDays => '남은 일수';

  @override
  String get initialDate => '초기 설치일';

  @override
  String get expireDate => '만료일';

  @override
  String get licenseType => '라이선스 유형';

  @override
  String get licenseTypeHint => '라이선스 유형을 입력하세요';

  @override
  String get inputLicenseKey => 'Input your first License key';

  @override
  String get restEnd => '휴식 종료';

  @override
  String get testBox => '테스트 박스';

  @override
  String get trialInUse => '트라이얼 사용 중';

  @override
  String get workDate => '작업일자';

  @override
  String get location => '위치';

  @override
  String get productCode => '제품 코드';

  @override
  String get productLotNumber => '로트 번호';

  @override
  String get productName => '제품명';

  @override
  String get productBarcode => '제품 바코드';

  @override
  String get instructionNumber => '지시 번호';

  @override
  String get instructionNumberAlreadyExist => '지시 번호가 이미 다른 셀에 존재합니다.';

  @override
  String get invalidInstructionNumber => '사용할 수 없는 지시 번호';

  @override
  String get pickingInfo => '피킹정보';

  @override
  String get noPickingInfoMessage => '피킹할 정보가 없습니다.';

  @override
  String get mismatch => '불일치';

  @override
  String get instructionMismatch => '지시와 일치하지 않는 코드입니다.';

  @override
  String get ok => '확인';

  @override
  String get licenseKey => '라이선스 키';

  @override
  String get inputSecondLicenseKey => 'Input your second License Key';

  @override
  String daysLicense(int days) {
    return '$days 일 License';
  }

  @override
  String get customer => '거래처';

  @override
  String get locationQty => '로케이션';

  @override
  String get product => '제품';

  @override
  String get instructionQty => '지시수량';

  @override
  String productQty(int qty) {
    return '$qty 종';
  }

  @override
  String clipboardCopySuccess(String text) {
    return '클립보드에 복사되었습니다: $text';
  }

  @override
  String clipboardCopyError(String error) {
    return '복사 실패: $error';
  }

  @override
  String get clipboardEmpty => '복사할 텍스트가 비어 있습니다.';

  @override
  String loggerInitialized(String path) {
    return 'Logger 초기화 완료! (로그 파일: $path)';
  }

  @override
  String get piButtonTypeRedOn => 'RED_ON';

  @override
  String get piButtonTypeRedFlash => 'RED_FLASH';

  @override
  String get piButtonTypeGreenOn => 'GREEN_ON';

  @override
  String get piButtonTypeGreenFlash => 'GREEN_FLASH';

  @override
  String get piButtonTypeNone => 'NONE';

  @override
  String get cellMapping => '셀 매핑';

  @override
  String get trialExpired => '트라이얼이 만료되었습니다!';

  @override
  String get purchase => '구매하기';

  @override
  String get logout => '로그아웃';

  @override
  String get licenseManagement => '라이선스 관리';

  @override
  String get scannerSettings => '스캐너 설정';

  @override
  String get systemSettings => '시스템 설정';

  @override
  String get environmentSettings => '환경 설정';

  @override
  String get logoutConfirm => '로그아웃합니다';

  @override
  String get newVersionAvailable => '새 버전이 있습니다.\n업데이트 해주세요!';

  @override
  String currentVersion(String version) {
    return '현재 버전 : $version';
  }

  @override
  String latestVersion(String version) {
    return '최신 버전 : $version';
  }

  @override
  String get close => '닫기';

  @override
  String get quantity => '수량';

  @override
  String get scan => '스캔';

  @override
  String get scanHint => '바코드를 스캔하세요';

  @override
  String get next => '다음';

  @override
  String get failedToLoadImage => '이미지 로드 실패';

  @override
  String get passwordMismatch => '비밀번호가 일치하지 않습니다.';

  @override
  String get licenseResetComplete => '라이선스가 초기화되었습니다.';

  @override
  String get licenseKeyHint => '라이선스 키를 입력하세요';

  @override
  String days(int days) {
    return '$days일';
  }

  @override
  String get configuration => '환경 설정';

  @override
  String get peripheralScanner => '주변 장치 스캐너';

  @override
  String get error => '오류';

  @override
  String get restTime => '휴식 시간';

  @override
  String get cellSettingsError => '셀 설정이 잘못되어 있습니다.';

  @override
  String get saveComplete => '저장 완료';

  @override
  String get index => '인덱스';

  @override
  String get portName => '포트명';

  @override
  String get settingsSaved => '설정이 저장되었습니다.';

  @override
  String get waitingForSerialPort => '시리얼 포트 대기 중...';

  @override
  String get license => '라이선스';

  @override
  String get serialPort => '시리얼 포트';

  @override
  String get portSettings => '포트 설정';

  @override
  String get scannerPort => '스캐너 포트';

  @override
  String get portNumber => '포트 번호';

  @override
  String get baudRate => '통신 속도';

  @override
  String get dataBits => '데이터 비트';

  @override
  String get stopBits => '정지 비트';

  @override
  String get parity => '패리티';

  @override
  String get flowControl => '흐름 제어';

  @override
  String get scanner1 => '스캐너 #1';

  @override
  String get scanner2 => '스캐너 #2';

  @override
  String get noPortInUse => '사용 중인 포트 없음';

  @override
  String get availablePorts => '사용 가능 포트';

  @override
  String get scannerPortConflict => '스캐너 #1과 스캐너 #2는 다른 포트를 선택해야 합니다.';

  @override
  String get noAvailablePorts => '사용 가능한 포트 없이 스캐너를 사용할 수 없습니다.';

  @override
  String scanner1Connection(Object port) {
    return '스캐너 #1 연결시도: $port';
  }

  @override
  String scanner2Connection(Object port) {
    return '스캐너 #2 연결시도: $port';
  }

  @override
  String get piSettings => '주변 장치 설정(PI)';

  @override
  String get piUsage => 'PI 사용 여부';

  @override
  String get portInUse => '사용 중 포트';

  @override
  String get savedPortRetrieved => '저장된 포트 가져오기 완료';

  @override
  String get savedPortRetrievalFailed => '저장된 포트 가져오기 실패';

  @override
  String get noSavedPort => '저장된 포트가 존재하지 않습니다';

  @override
  String get pi => 'PI';

  @override
  String piConnection(Object port) {
    return 'PI 연결시도: $port';
  }

  @override
  String get licenseRegistrationFailed => '라이선스 등록 실패';

  @override
  String licenseTypeMismatch(Object type) {
    return '라이선스 유형이 일치하지 않습니다.\n\n유효한 라이선스 유형: $type';
  }

  @override
  String get invalidLicense => '라이선스가 정상이 아닙니다.';

  @override
  String get licenseRegistrationSuccess => '라이선스 등록 성공';

  @override
  String get licenseRegistered => '라이선스가 등록 되었습니다.';

  @override
  String get uploadComplete => '완료';

  @override
  String get uploadCompleted => '업로드가 완료되었습니다.';

  @override
  String get uploadFailed => '실패';

  @override
  String get uploadFailedMessage => '업로드에 실패하였습니다.';
}
