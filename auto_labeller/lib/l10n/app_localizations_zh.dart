// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get login => '登录';

  @override
  String get languageKorean => '韩语';

  @override
  String get languageEnglish => '英语';

  @override
  String get languageJapanese => '日语';

  @override
  String get languageChinese => '中文';

  @override
  String get appExit => '应用程序将退出。';

  @override
  String get confirm => '确认';

  @override
  String get cancel => '取消';

  @override
  String get apply => '应用';

  @override
  String get test => '测试';

  @override
  String get version => '版本';

  @override
  String get settings => '设置';

  @override
  String get dpcName => 'DPC名称';

  @override
  String get apiServer => 'API服务器';

  @override
  String get url => 'URL';

  @override
  String get centerCode => '中心代码';

  @override
  String get plantCode => '工厂代码';

  @override
  String get cellSettings => 'CELL设置';

  @override
  String get total => '总数';

  @override
  String get horizontal => '水平';

  @override
  String get vertical => '垂直';

  @override
  String get peripheralSettings => '外围设备设置';

  @override
  String get usePeripheral => '使用PI';

  @override
  String get usePort => '使用中的端口';

  @override
  String get licenseReset => '许可证重置';

  @override
  String get licenseResetPassword => '请输入许可证重置密码';

  @override
  String get password => '密码';

  @override
  String get reset => '重置';

  @override
  String get fileUpload => '文件上传';

  @override
  String get deviceId => '设备ID';

  @override
  String get remainingDays => '剩余天数';

  @override
  String get initialDate => '初始日期';

  @override
  String get expireDate => '到期日期';

  @override
  String get licenseType => '许可证类型';

  @override
  String get licenseTypeHint => '输入您的第一个许可证密钥';

  @override
  String get inputLicenseKey => '请输入您的第一个许可证密钥';

  @override
  String get restEnd => '结束休息';

  @override
  String get testBox => '测试框';

  @override
  String get trialInUse => '试用中';

  @override
  String get workDate => '工作日期';

  @override
  String get location => '位置';

  @override
  String get productCode => '产品代码';

  @override
  String get productLotNumber => '产品批号';

  @override
  String get productName => '产品名称';

  @override
  String get productBarcode => '产品条码';

  @override
  String get instructionNumber => '指令编号';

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
  String get mismatch => '不匹配';

  @override
  String get instructionMismatch => '代码与指令不匹配。';

  @override
  String get ok => '确定';

  @override
  String get licenseKey => '许可证密钥';

  @override
  String get inputSecondLicenseKey => '请输入您的第二个许可证密钥';

  @override
  String daysLicense(int days) {
    return '$days天许可证';
  }

  @override
  String get customer => '客户';

  @override
  String get locationQty => '位置';

  @override
  String get product => '产品';

  @override
  String get instructionQty => '指令数量';

  @override
  String productQty(int qty) {
    return '$qty种';
  }

  @override
  String clipboardCopySuccess(String text) {
    return '已复制到剪贴板: $text';
  }

  @override
  String clipboardCopyError(String error) {
    return '复制失败: $error';
  }

  @override
  String get clipboardEmpty => '要复制的文本为空。';

  @override
  String loggerInitialized(String path) {
    return '日志记录器已初始化！(日志文件: $path)';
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
  String get cellMapping => 'CELL映射';

  @override
  String get trialExpired => '试用期已过期！';

  @override
  String get purchase => '购买';

  @override
  String get logout => '退出登录';

  @override
  String get licenseManagement => '许可证管理';

  @override
  String get scannerSettings => '扫描仪设置';

  @override
  String get systemSettings => '系统设置';

  @override
  String get environmentSettings => '环境设置';

  @override
  String get logoutConfirm => '您将退出登录';

  @override
  String get newVersionAvailable => '有新版本可用。\n请更新！';

  @override
  String currentVersion(String version) {
    return '当前版本: $version';
  }

  @override
  String latestVersion(String version) {
    return '最新版本: $version';
  }

  @override
  String get close => '关闭';

  @override
  String get quantity => '数量';

  @override
  String get scan => '扫描';

  @override
  String get scanHint => '请扫描条码';

  @override
  String get next => '下一步';

  @override
  String get failedToLoadImage => '加载图片失败';

  @override
  String get passwordMismatch => '密码不匹配';

  @override
  String get licenseResetComplete => '许可证已重置。';

  @override
  String get licenseKeyHint => '请输入您的第二个许可证密钥';

  @override
  String days(int days) {
    return '$days天';
  }

  @override
  String get configuration => '环境设置';

  @override
  String get peripheralScanner => '外围设备扫描器';

  @override
  String get error => '错误';

  @override
  String get restTime => '休息时间';

  @override
  String get cellSettingsError => 'CELL设置不正确。';

  @override
  String get saveComplete => '保存完成';

  @override
  String get index => '索引';

  @override
  String get portName => '端口名称';

  @override
  String get settingsSaved => '设置已保存。';

  @override
  String get waitingForSerialPort => '等待串口...';

  @override
  String get license => '许可证';

  @override
  String get serialPort => '串口';

  @override
  String get portSettings => '端口设置';

  @override
  String get scannerPort => '扫描仪端口';

  @override
  String get portNumber => '端口号';

  @override
  String get baudRate => '波特率';

  @override
  String get dataBits => '数据位';

  @override
  String get stopBits => '停止位';

  @override
  String get parity => '校验位';

  @override
  String get flowControl => '流控制';

  @override
  String get scanner1 => '扫描仪 #1';

  @override
  String get scanner2 => '扫描仪 #2';

  @override
  String get noPortInUse => '无使用中的端口';

  @override
  String get availablePorts => '可用端口';

  @override
  String get scannerPortConflict => '扫描仪 #1 和扫描仪 #2 必须使用不同的端口。';

  @override
  String get noAvailablePorts => '没有可用端口，无法使用扫描仪。';

  @override
  String scanner1Connection(Object port) {
    return '扫描仪 #1 连接尝试: $port';
  }

  @override
  String scanner2Connection(Object port) {
    return '扫描仪 #2 连接尝试: $port';
  }

  @override
  String get piSettings => '外围设备设置(PI)';

  @override
  String get piUsage => 'PI使用状态';

  @override
  String get portInUse => '使用中的端口';

  @override
  String get savedPortRetrieved => '已成功获取保存的端口';

  @override
  String get savedPortRetrievalFailed => '获取保存的端口失败';

  @override
  String get noSavedPort => '不存在保存的端口';

  @override
  String get pi => 'PI';

  @override
  String piConnection(Object port) {
    return 'PI连接尝试: $port';
  }

  @override
  String get licenseRegistrationFailed => '许可证注册失败';

  @override
  String licenseTypeMismatch(Object type) {
    return '许可证类型不匹配。\n\n有效的许可证类型: $type';
  }

  @override
  String get invalidLicense => '许可证无效。';

  @override
  String get licenseRegistrationSuccess => '许可证注册成功';

  @override
  String get licenseRegistered => '许可证已注册。';

  @override
  String get uploadComplete => '完成';

  @override
  String get uploadCompleted => '上传已完成。';

  @override
  String get uploadFailed => '失败';

  @override
  String get uploadFailedMessage => '上传失败。';
}
