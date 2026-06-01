import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
  ];

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'LOGIN'**
  String get login;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'KOREAN'**
  String get languageKorean;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'ENGLISH'**
  String get languageEnglish;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'JAPANESE'**
  String get languageJapanese;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'CHINESE'**
  String get languageChinese;

  /// No description provided for @appExit.
  ///
  /// In en, this message translates to:
  /// **'The app will exit.'**
  String get appExit;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @test.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get test;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @dpcName.
  ///
  /// In en, this message translates to:
  /// **'DPC Name'**
  String get dpcName;

  /// No description provided for @apiServer.
  ///
  /// In en, this message translates to:
  /// **'API Server'**
  String get apiServer;

  /// No description provided for @url.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get url;

  /// No description provided for @centerCode.
  ///
  /// In en, this message translates to:
  /// **'Center Code'**
  String get centerCode;

  /// No description provided for @plantCode.
  ///
  /// In en, this message translates to:
  /// **'Plant Code'**
  String get plantCode;

  /// No description provided for @cellSettings.
  ///
  /// In en, this message translates to:
  /// **'Cell Settings'**
  String get cellSettings;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @horizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get horizontal;

  /// No description provided for @vertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get vertical;

  /// No description provided for @peripheralSettings.
  ///
  /// In en, this message translates to:
  /// **'Peripheral Settings'**
  String get peripheralSettings;

  /// No description provided for @usePeripheral.
  ///
  /// In en, this message translates to:
  /// **'Use PI'**
  String get usePeripheral;

  /// No description provided for @usePort.
  ///
  /// In en, this message translates to:
  /// **'Port in Use'**
  String get usePort;

  /// No description provided for @licenseReset.
  ///
  /// In en, this message translates to:
  /// **'License Reset'**
  String get licenseReset;

  /// No description provided for @licenseResetPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password to reset license'**
  String get licenseResetPassword;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @fileUpload.
  ///
  /// In en, this message translates to:
  /// **'File Upload'**
  String get fileUpload;

  /// No description provided for @deviceId.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceId;

  /// No description provided for @remainingDays.
  ///
  /// In en, this message translates to:
  /// **'Remaining Days'**
  String get remainingDays;

  /// No description provided for @initialDate.
  ///
  /// In en, this message translates to:
  /// **'Initial Date'**
  String get initialDate;

  /// No description provided for @expireDate.
  ///
  /// In en, this message translates to:
  /// **'Expire Date'**
  String get expireDate;

  /// No description provided for @licenseType.
  ///
  /// In en, this message translates to:
  /// **'License Type'**
  String get licenseType;

  /// No description provided for @licenseTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter license type'**
  String get licenseTypeHint;

  /// No description provided for @inputLicenseKey.
  ///
  /// In en, this message translates to:
  /// **'Input your first License key'**
  String get inputLicenseKey;

  /// No description provided for @restEnd.
  ///
  /// In en, this message translates to:
  /// **'End Rest'**
  String get restEnd;

  /// No description provided for @testBox.
  ///
  /// In en, this message translates to:
  /// **'Test Box'**
  String get testBox;

  /// No description provided for @trialInUse.
  ///
  /// In en, this message translates to:
  /// **'Trial in Use'**
  String get trialInUse;

  /// No description provided for @workDate.
  ///
  /// In en, this message translates to:
  /// **'Work Date'**
  String get workDate;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product Code'**
  String get productCode;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product Lot Number'**
  String get productLotNumber;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @productBarcode.
  ///
  /// In en, this message translates to:
  /// **'Product Barcode'**
  String get productBarcode;

  /// No description provided for @instructionNumber.
  ///
  /// In en, this message translates to:
  /// **'Instruction Number'**
  String get instructionNumber;

  /// No description provided for @instructionNumberAlreadyExist.
  ///
  /// In en, this message translates to:
  /// **'Instruction Number already exists in another cell'**
  String get instructionNumberAlreadyExist;

  /// No description provided for @invalidInstructionNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid Instruction Number'**
  String get invalidInstructionNumber;

  /// No description provided for @pickingInfo.
  ///
  /// In en, this message translates to:
  /// **'Picking Information'**
  String get pickingInfo;

  /// No description provided for @noPickingInfoMessage.
  ///
  /// In en, this message translates to:
  /// **'no more picking data'**
  String get noPickingInfoMessage;

  /// No description provided for @mismatch.
  ///
  /// In en, this message translates to:
  /// **'Mismatch'**
  String get mismatch;

  /// No description provided for @instructionMismatch.
  ///
  /// In en, this message translates to:
  /// **'Code does not match the instruction.'**
  String get instructionMismatch;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @licenseKey.
  ///
  /// In en, this message translates to:
  /// **'License Key'**
  String get licenseKey;

  /// No description provided for @inputSecondLicenseKey.
  ///
  /// In en, this message translates to:
  /// **'Input your second License Key'**
  String get inputSecondLicenseKey;

  /// No description provided for @daysLicense.
  ///
  /// In en, this message translates to:
  /// **'{days} Days License'**
  String daysLicense(int days);

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @locationQty.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationQty;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @instructionQty.
  ///
  /// In en, this message translates to:
  /// **'Instruction Quantity'**
  String get instructionQty;

  /// No description provided for @productQty.
  ///
  /// In en, this message translates to:
  /// **'{qty} Types'**
  String productQty(int qty);

  /// No description provided for @clipboardCopySuccess.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard: {text}'**
  String clipboardCopySuccess(String text);

  /// No description provided for @clipboardCopyError.
  ///
  /// In en, this message translates to:
  /// **'Copy failed: {error}'**
  String clipboardCopyError(String error);

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Text to copy is empty.'**
  String get clipboardEmpty;

  /// No description provided for @loggerInitialized.
  ///
  /// In en, this message translates to:
  /// **'Logger initialized! (Log file: {path})'**
  String loggerInitialized(String path);

  /// No description provided for @piButtonTypeRedOn.
  ///
  /// In en, this message translates to:
  /// **'RED_ON'**
  String get piButtonTypeRedOn;

  /// No description provided for @piButtonTypeRedFlash.
  ///
  /// In en, this message translates to:
  /// **'RED_FLASH'**
  String get piButtonTypeRedFlash;

  /// No description provided for @piButtonTypeGreenOn.
  ///
  /// In en, this message translates to:
  /// **'GREEN_ON'**
  String get piButtonTypeGreenOn;

  /// No description provided for @piButtonTypeGreenFlash.
  ///
  /// In en, this message translates to:
  /// **'GREEN_FLASH'**
  String get piButtonTypeGreenFlash;

  /// No description provided for @piButtonTypeNone.
  ///
  /// In en, this message translates to:
  /// **'NONE'**
  String get piButtonTypeNone;

  /// No description provided for @cellMapping.
  ///
  /// In en, this message translates to:
  /// **'Cell Mapping'**
  String get cellMapping;

  /// No description provided for @trialExpired.
  ///
  /// In en, this message translates to:
  /// **'Trial has expired!'**
  String get trialExpired;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @licenseManagement.
  ///
  /// In en, this message translates to:
  /// **'License Management'**
  String get licenseManagement;

  /// No description provided for @scannerSettings.
  ///
  /// In en, this message translates to:
  /// **'Scanner Settings'**
  String get scannerSettings;

  /// No description provided for @systemSettings.
  ///
  /// In en, this message translates to:
  /// **'System Settings'**
  String get systemSettings;

  /// No description provided for @environmentSettings.
  ///
  /// In en, this message translates to:
  /// **'Environment Settings'**
  String get environmentSettings;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'You will be logged out'**
  String get logoutConfirm;

  /// No description provided for @newVersionAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version is available.\nPlease update!'**
  String get newVersionAvailable;

  /// No description provided for @currentVersion.
  ///
  /// In en, this message translates to:
  /// **'Current Version : {version}'**
  String currentVersion(String version);

  /// No description provided for @latestVersion.
  ///
  /// In en, this message translates to:
  /// **'Latest Version : {version}'**
  String latestVersion(String version);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode'**
  String get scanHint;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @failedToLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load image'**
  String get failedToLoadImage;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Password does not match.'**
  String get passwordMismatch;

  /// No description provided for @licenseResetComplete.
  ///
  /// In en, this message translates to:
  /// **'License has been reset.'**
  String get licenseResetComplete;

  /// No description provided for @licenseKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter license key'**
  String get licenseKeyHint;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String days(int days);

  /// No description provided for @configuration.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get configuration;

  /// No description provided for @peripheralScanner.
  ///
  /// In en, this message translates to:
  /// **'Peripheral Scanner'**
  String get peripheralScanner;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @restTime.
  ///
  /// In en, this message translates to:
  /// **'Rest Time'**
  String get restTime;

  /// No description provided for @cellSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Cell settings are incorrect.'**
  String get cellSettingsError;

  /// No description provided for @saveComplete.
  ///
  /// In en, this message translates to:
  /// **'Save Complete'**
  String get saveComplete;

  /// No description provided for @index.
  ///
  /// In en, this message translates to:
  /// **'Index'**
  String get index;

  /// No description provided for @portName.
  ///
  /// In en, this message translates to:
  /// **'Port Name'**
  String get portName;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings have been saved.'**
  String get settingsSaved;

  /// No description provided for @waitingForSerialPort.
  ///
  /// In en, this message translates to:
  /// **'Waiting for serial port...'**
  String get waitingForSerialPort;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @serialPort.
  ///
  /// In en, this message translates to:
  /// **'Serial Port'**
  String get serialPort;

  /// No description provided for @portSettings.
  ///
  /// In en, this message translates to:
  /// **'Port Settings'**
  String get portSettings;

  /// No description provided for @scannerPort.
  ///
  /// In en, this message translates to:
  /// **'Scanner Port'**
  String get scannerPort;

  /// No description provided for @portNumber.
  ///
  /// In en, this message translates to:
  /// **'Port Number'**
  String get portNumber;

  /// No description provided for @baudRate.
  ///
  /// In en, this message translates to:
  /// **'Baud Rate'**
  String get baudRate;

  /// No description provided for @dataBits.
  ///
  /// In en, this message translates to:
  /// **'Data Bits'**
  String get dataBits;

  /// No description provided for @stopBits.
  ///
  /// In en, this message translates to:
  /// **'Stop Bits'**
  String get stopBits;

  /// No description provided for @parity.
  ///
  /// In en, this message translates to:
  /// **'Parity'**
  String get parity;

  /// No description provided for @flowControl.
  ///
  /// In en, this message translates to:
  /// **'Flow Control'**
  String get flowControl;

  /// No description provided for @scanner1.
  ///
  /// In en, this message translates to:
  /// **'Scanner #1'**
  String get scanner1;

  /// No description provided for @scanner2.
  ///
  /// In en, this message translates to:
  /// **'Scanner #2'**
  String get scanner2;

  /// No description provided for @noPortInUse.
  ///
  /// In en, this message translates to:
  /// **'No port in use'**
  String get noPortInUse;

  /// No description provided for @availablePorts.
  ///
  /// In en, this message translates to:
  /// **'Available Ports'**
  String get availablePorts;

  /// No description provided for @scannerPortConflict.
  ///
  /// In en, this message translates to:
  /// **'Scanner #1 and Scanner #2 must use different ports.'**
  String get scannerPortConflict;

  /// No description provided for @noAvailablePorts.
  ///
  /// In en, this message translates to:
  /// **'Cannot use scanner without available ports.'**
  String get noAvailablePorts;

  /// No description provided for @scanner1Connection.
  ///
  /// In en, this message translates to:
  /// **'Scanner #1 connection attempt: {port}'**
  String scanner1Connection(Object port);

  /// No description provided for @scanner2Connection.
  ///
  /// In en, this message translates to:
  /// **'Scanner #2 connection attempt: {port}'**
  String scanner2Connection(Object port);

  /// No description provided for @piSettings.
  ///
  /// In en, this message translates to:
  /// **'Peripheral Settings (PI)'**
  String get piSettings;

  /// No description provided for @piUsage.
  ///
  /// In en, this message translates to:
  /// **'PI Usage'**
  String get piUsage;

  /// No description provided for @portInUse.
  ///
  /// In en, this message translates to:
  /// **'Port in Use'**
  String get portInUse;

  /// No description provided for @savedPortRetrieved.
  ///
  /// In en, this message translates to:
  /// **'Saved port retrieved successfully'**
  String get savedPortRetrieved;

  /// No description provided for @savedPortRetrievalFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to retrieve saved port'**
  String get savedPortRetrievalFailed;

  /// No description provided for @noSavedPort.
  ///
  /// In en, this message translates to:
  /// **'No saved port exists'**
  String get noSavedPort;

  /// No description provided for @pi.
  ///
  /// In en, this message translates to:
  /// **'PI'**
  String get pi;

  /// No description provided for @piConnection.
  ///
  /// In en, this message translates to:
  /// **'PI connection attempt: {port}'**
  String piConnection(Object port);

  /// No description provided for @licenseRegistrationFailed.
  ///
  /// In en, this message translates to:
  /// **'License Registration Failed'**
  String get licenseRegistrationFailed;

  /// No description provided for @licenseTypeMismatch.
  ///
  /// In en, this message translates to:
  /// **'License type does not match.\n\nValid license type: {type}'**
  String licenseTypeMismatch(Object type);

  /// No description provided for @invalidLicense.
  ///
  /// In en, this message translates to:
  /// **'License is not valid.'**
  String get invalidLicense;

  /// No description provided for @licenseRegistrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'License Registration Success'**
  String get licenseRegistrationSuccess;

  /// No description provided for @licenseRegistered.
  ///
  /// In en, this message translates to:
  /// **'License has been registered.'**
  String get licenseRegistered;

  /// No description provided for @uploadComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get uploadComplete;

  /// No description provided for @uploadCompleted.
  ///
  /// In en, this message translates to:
  /// **'Upload completed.'**
  String get uploadCompleted;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get uploadFailed;

  /// No description provided for @uploadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Upload failed.'**
  String get uploadFailedMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
