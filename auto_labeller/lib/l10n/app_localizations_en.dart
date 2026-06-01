// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get login => 'LOGIN';

  @override
  String get languageKorean => 'KOREAN';

  @override
  String get languageEnglish => 'ENGLISH';

  @override
  String get languageJapanese => 'JAPANESE';

  @override
  String get languageChinese => 'CHINESE';

  @override
  String get appExit => 'The app will exit.';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get test => 'Test';

  @override
  String get version => 'Version';

  @override
  String get settings => 'Settings';

  @override
  String get dpcName => 'DPC Name';

  @override
  String get apiServer => 'API Server';

  @override
  String get url => 'URL';

  @override
  String get centerCode => 'Center Code';

  @override
  String get plantCode => 'Plant Code';

  @override
  String get cellSettings => 'Cell Settings';

  @override
  String get total => 'Total';

  @override
  String get horizontal => 'Horizontal';

  @override
  String get vertical => 'Vertical';

  @override
  String get peripheralSettings => 'Peripheral Settings';

  @override
  String get usePeripheral => 'Use PI';

  @override
  String get usePort => 'Port in Use';

  @override
  String get licenseReset => 'License Reset';

  @override
  String get licenseResetPassword => 'Enter password to reset license';

  @override
  String get password => 'Password';

  @override
  String get reset => 'Reset';

  @override
  String get fileUpload => 'File Upload';

  @override
  String get deviceId => 'Device ID';

  @override
  String get remainingDays => 'Remaining Days';

  @override
  String get initialDate => 'Initial Date';

  @override
  String get expireDate => 'Expire Date';

  @override
  String get licenseType => 'License Type';

  @override
  String get licenseTypeHint => 'Enter license type';

  @override
  String get inputLicenseKey => 'Input your first License key';

  @override
  String get restEnd => 'End Rest';

  @override
  String get testBox => 'Test Box';

  @override
  String get trialInUse => 'Trial in Use';

  @override
  String get workDate => 'Work Date';

  @override
  String get location => 'Location';

  @override
  String get productCode => 'Product Code';

  @override
  String get productLotNumber => 'LOT Number';

  @override
  String get productName => 'Product Name';

  @override
  String get productBarcode => 'Product Barcode';

  @override
  String get instructionNumber => 'Instruction Number';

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
  String get mismatch => 'Mismatch';

  @override
  String get instructionMismatch => 'Code does not match the instruction.';

  @override
  String get ok => 'OK';

  @override
  String get licenseKey => 'License Key';

  @override
  String get inputSecondLicenseKey => 'Input your second License Key';

  @override
  String daysLicense(int days) {
    return '$days Days License';
  }

  @override
  String get customer => 'Customer';

  @override
  String get locationQty => 'Location';

  @override
  String get product => 'Product';

  @override
  String get instructionQty => 'Instruction Quantity';

  @override
  String productQty(int qty) {
    return '$qty Types';
  }

  @override
  String clipboardCopySuccess(String text) {
    return 'Copied to clipboard: $text';
  }

  @override
  String clipboardCopyError(String error) {
    return 'Copy failed: $error';
  }

  @override
  String get clipboardEmpty => 'Text to copy is empty.';

  @override
  String loggerInitialized(String path) {
    return 'Logger initialized! (Log file: $path)';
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
  String get cellMapping => 'Cell Mapping';

  @override
  String get trialExpired => 'Trial has expired!';

  @override
  String get purchase => 'Purchase';

  @override
  String get logout => 'Logout';

  @override
  String get licenseManagement => 'License Management';

  @override
  String get scannerSettings => 'Scanner Settings';

  @override
  String get systemSettings => 'System Settings';

  @override
  String get environmentSettings => 'Environment Settings';

  @override
  String get logoutConfirm => 'You will be logged out';

  @override
  String get newVersionAvailable =>
      'A new version is available.\nPlease update!';

  @override
  String currentVersion(String version) {
    return 'Current Version : $version';
  }

  @override
  String latestVersion(String version) {
    return 'Latest Version : $version';
  }

  @override
  String get close => 'Close';

  @override
  String get quantity => 'Quantity';

  @override
  String get scan => 'Scan';

  @override
  String get scanHint => 'Scan barcode';

  @override
  String get next => 'Next';

  @override
  String get failedToLoadImage => 'Failed to load image';

  @override
  String get passwordMismatch => 'Password does not match.';

  @override
  String get licenseResetComplete => 'License has been reset.';

  @override
  String get licenseKeyHint => 'Enter license key';

  @override
  String days(int days) {
    return '$days days';
  }

  @override
  String get configuration => 'Configuration';

  @override
  String get peripheralScanner => 'Peripheral Scanner';

  @override
  String get error => 'Error';

  @override
  String get restTime => 'Rest Time';

  @override
  String get cellSettingsError => 'Cell settings are incorrect.';

  @override
  String get saveComplete => 'Save Complete';

  @override
  String get index => 'Index';

  @override
  String get portName => 'Port Name';

  @override
  String get settingsSaved => 'Settings have been saved.';

  @override
  String get waitingForSerialPort => 'Waiting for serial port...';

  @override
  String get license => 'License';

  @override
  String get serialPort => 'Serial Port';

  @override
  String get portSettings => 'Port Settings';

  @override
  String get scannerPort => 'Scanner Port';

  @override
  String get portNumber => 'Port Number';

  @override
  String get baudRate => 'Baud Rate';

  @override
  String get dataBits => 'Data Bits';

  @override
  String get stopBits => 'Stop Bits';

  @override
  String get parity => 'Parity';

  @override
  String get flowControl => 'Flow Control';

  @override
  String get scanner1 => 'Scanner #1';

  @override
  String get scanner2 => 'Scanner #2';

  @override
  String get noPortInUse => 'No port in use';

  @override
  String get availablePorts => 'Available Ports';

  @override
  String get scannerPortConflict =>
      'Scanner #1 and Scanner #2 must use different ports.';

  @override
  String get noAvailablePorts => 'Cannot use scanner without available ports.';

  @override
  String scanner1Connection(Object port) {
    return 'Scanner #1 connection attempt: $port';
  }

  @override
  String scanner2Connection(Object port) {
    return 'Scanner #2 connection attempt: $port';
  }

  @override
  String get piSettings => 'Peripheral Settings (PI)';

  @override
  String get piUsage => 'PI Usage';

  @override
  String get portInUse => 'Port in Use';

  @override
  String get savedPortRetrieved => 'Saved port retrieved successfully';

  @override
  String get savedPortRetrievalFailed => 'Failed to retrieve saved port';

  @override
  String get noSavedPort => 'No saved port exists';

  @override
  String get pi => 'PI';

  @override
  String piConnection(Object port) {
    return 'PI connection attempt: $port';
  }

  @override
  String get licenseRegistrationFailed => 'License Registration Failed';

  @override
  String licenseTypeMismatch(Object type) {
    return 'License type does not match.\n\nValid license type: $type';
  }

  @override
  String get invalidLicense => 'License is not valid.';

  @override
  String get licenseRegistrationSuccess => 'License Registration Success';

  @override
  String get licenseRegistered => 'License has been registered.';

  @override
  String get uploadComplete => 'Complete';

  @override
  String get uploadCompleted => 'Upload completed.';

  @override
  String get uploadFailed => 'Failed';

  @override
  String get uploadFailedMessage => 'Upload failed.';
}
