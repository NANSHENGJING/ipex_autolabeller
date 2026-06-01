// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get login => 'ログイン';

  @override
  String get languageKorean => '韓国語';

  @override
  String get languageEnglish => '英語';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageChinese => '中国語';

  @override
  String get appExit => 'アプリを終了します。';

  @override
  String get confirm => '確認';

  @override
  String get cancel => 'キャンセル';

  @override
  String get apply => '適用';

  @override
  String get test => 'テスト';

  @override
  String get version => 'バージョン';

  @override
  String get settings => '設定';

  @override
  String get dpcName => 'DPC名';

  @override
  String get apiServer => 'APIサーバー';

  @override
  String get url => 'URL';

  @override
  String get centerCode => 'センターコード';

  @override
  String get plantCode => '工場コード';

  @override
  String get cellSettings => 'セル設定';

  @override
  String get total => '全体';

  @override
  String get horizontal => '横';

  @override
  String get vertical => '縦';

  @override
  String get peripheralSettings => '周辺機器設定';

  @override
  String get usePeripheral => 'PI使用';

  @override
  String get usePort => '使用中ポート';

  @override
  String get licenseReset => 'ライセンスリセット';

  @override
  String get licenseResetPassword => 'ライセンスリセットのパスワードを入力してください';

  @override
  String get password => 'パスワード';

  @override
  String get reset => 'リセット';

  @override
  String get fileUpload => 'ファイルアップロード';

  @override
  String get deviceId => 'デバイスID';

  @override
  String get remainingDays => '残り日数';

  @override
  String get initialDate => '初期インストール日';

  @override
  String get expireDate => '有効期限';

  @override
  String get licenseType => 'ライセンスタイプ';

  @override
  String get licenseTypeHint => 'ライセンスタイプを入力してください';

  @override
  String get inputLicenseKey => '最初のライセンスキーを入力してください';

  @override
  String get restEnd => '休憩終了';

  @override
  String get testBox => 'テストボックス';

  @override
  String get trialInUse => 'トライアル使用中';

  @override
  String get workDate => '作業日';

  @override
  String get location => '場所';

  @override
  String get productCode => '製品コード';

  @override
  String get productLotNumber => 'Lot番号';

  @override
  String get productName => '製品名';

  @override
  String get productBarcode => '製品バーコード';

  @override
  String get instructionNumber => '指示番号';

  @override
  String get instructionNumberAlreadyExist =>
      'Instruction Number already exists in another cell';

  @override
  String get invalidInstructionNumber => 'Invalid Instruction Number';

  @override
  String get pickingInfo => 'Picking Information';

  @override
  String get noPickingInfoMessage => 'no more picking data';

  @override
  String get mismatch => '不一致';

  @override
  String get instructionMismatch => '指示と一致しないコードです。';

  @override
  String get ok => '確認';

  @override
  String get licenseKey => 'ライセンスキー';

  @override
  String get inputSecondLicenseKey => '2番目のライセンスキーを入力してください';

  @override
  String daysLicense(int days) {
    return '$days日ライセンス';
  }

  @override
  String get customer => '顧客';

  @override
  String get locationQty => 'ロケーション';

  @override
  String get product => '製品';

  @override
  String get instructionQty => '指示数量';

  @override
  String productQty(int qty) {
    return '$qty種類';
  }

  @override
  String clipboardCopySuccess(String text) {
    return 'クリップボードにコピーしました: $text';
  }

  @override
  String clipboardCopyError(String error) {
    return 'コピーに失敗しました: $error';
  }

  @override
  String get clipboardEmpty => 'コピーするテキストが空です。';

  @override
  String loggerInitialized(String path) {
    return 'ロガーを初期化しました！(ログファイル: $path)';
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
  String get cellMapping => 'セルマッピング';

  @override
  String get trialExpired => 'トライアル期間が終了しました！';

  @override
  String get purchase => '購入';

  @override
  String get logout => 'ログアウト';

  @override
  String get licenseManagement => 'ライセンス管理';

  @override
  String get scannerSettings => 'スキャナー設定';

  @override
  String get systemSettings => 'システム設定';

  @override
  String get environmentSettings => '環境設定';

  @override
  String get logoutConfirm => 'ログアウトします';

  @override
  String get newVersionAvailable => '新しいバージョンが利用可能です。\nアップデートしてください！';

  @override
  String currentVersion(String version) {
    return '現在のバージョン: $version';
  }

  @override
  String latestVersion(String version) {
    return '最新バージョン: $version';
  }

  @override
  String get close => '閉じる';

  @override
  String get quantity => '数量';

  @override
  String get scan => 'スキャン';

  @override
  String get scanHint => 'バーコードをスキャンしてください';

  @override
  String get next => '次へ';

  @override
  String get failedToLoadImage => '画像の読み込みに失敗しました';

  @override
  String get passwordMismatch => 'パスワードが一致しません。';

  @override
  String get licenseResetComplete => 'ライセンスがリセットされました。';

  @override
  String get licenseKeyHint => 'ライセンスキーを入力してください';

  @override
  String days(int days) {
    return '$days日';
  }

  @override
  String get configuration => '環境設定';

  @override
  String get peripheralScanner => '周辺機器スキャナー';

  @override
  String get error => 'エラー';

  @override
  String get restTime => '休憩時間';

  @override
  String get cellSettingsError => 'セル設定が正しくありません。';

  @override
  String get saveComplete => '保存完了';

  @override
  String get index => 'インデックス';

  @override
  String get portName => 'ポート名';

  @override
  String get settingsSaved => '設定が保存されました。';

  @override
  String get waitingForSerialPort => 'シリアルポート待機中...';

  @override
  String get license => 'ライセンス';

  @override
  String get serialPort => 'シリアルポート';

  @override
  String get portSettings => 'ポート設定';

  @override
  String get scannerPort => 'スキャナーポート';

  @override
  String get portNumber => 'ポート番号';

  @override
  String get baudRate => '通信速度';

  @override
  String get dataBits => 'データビット';

  @override
  String get stopBits => 'ストップビット';

  @override
  String get parity => 'パリティ';

  @override
  String get flowControl => 'フロー制御';

  @override
  String get scanner1 => 'スキャナー #1';

  @override
  String get scanner2 => 'スキャナー #2';

  @override
  String get noPortInUse => '使用中のポートなし';

  @override
  String get availablePorts => '利用可能なポート';

  @override
  String get scannerPortConflict => 'スキャナー #1とスキャナー #2は異なるポートを選択する必要があります。';

  @override
  String get noAvailablePorts => '利用可能なポートがないためスキャナーを使用できません。';

  @override
  String scanner1Connection(Object port) {
    return 'スキャナー #1接続試行: $port';
  }

  @override
  String scanner2Connection(Object port) {
    return 'スキャナー #2接続試行: $port';
  }

  @override
  String get piSettings => '周辺機器設定(PI)';

  @override
  String get piUsage => 'PI使用有無';

  @override
  String get portInUse => '使用中ポート';

  @override
  String get savedPortRetrieved => '保存されたポートの取得に成功しました';

  @override
  String get savedPortRetrievalFailed => '保存されたポートの取得に失敗しました';

  @override
  String get noSavedPort => '保存されたポートが存在しません';

  @override
  String get pi => 'PI';

  @override
  String piConnection(Object port) {
    return 'PI接続試行: $port';
  }

  @override
  String get licenseRegistrationFailed => 'ライセンス登録失敗';

  @override
  String licenseTypeMismatch(Object type) {
    return 'ライセンスタイプが一致しません。\n\n有効なライセンスタイプ: $type';
  }

  @override
  String get invalidLicense => 'ライセンスが無効です。';

  @override
  String get licenseRegistrationSuccess => 'ライセンス登録成功';

  @override
  String get licenseRegistered => 'ライセンスが登録されました。';

  @override
  String get uploadComplete => '完了';

  @override
  String get uploadCompleted => 'アップロードが完了しました。';

  @override
  String get uploadFailed => '失敗';

  @override
  String get uploadFailedMessage => 'アップロードに失敗しました。';
}
