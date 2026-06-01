import 'package:flutter/material.dart';

/// 앱 전체 테마 설정
/// MaterialApp(theme: AppTheme.theme)
class AppTheme {
  AppTheme._();

  // ==========================================================================
  // 색상 (Colors)
  // ==========================================================================

  static const Color primaryColor = Color(0xff1F5795);
  static const Color secondaryColor = Color(0xff001C58);

  static const Color white = Color(0xffffffff);
  static const Color black = Color(0xff000000);
  static const Color red = Color(0xffd32f2f);

  static const Color textOnPrimary = Color(0xffdbdbdb);
  static const Color textGray = Color(0xff7a7a7a);
  static const Color textLightGray = Color(0xffcecece);

  static const Color dividerColor = Color(0xffe4e7f7);
  static const Color separator = Color(0xffececec);
  static const Color bgLight = Color(0xffffffff);

  static const Color textFieldEnabledBg = Color(0xffe4f7fa);
  static const Color textFieldDisabledBg = Color(0xfff5f5f5);

  static const Color warningColor = Color(0xffffb200);
  static const Color errorColor = Color(0xffd32f2f);
  static const Color successColor = Color(0xff388e3c);

  /// 회색 계열
  static const Color grey50 = Color(0xfff5f5f5);
  static const Color grey100 = Color(0xffe4e7f7);
  static const Color grey200 = Color(0xffd1d5e5);
  static const Color grey300 = Color(0xffb0b6cc);
  static const Color grey400 = Color(0xff8f97b3);
  static const Color grey500 = Color(0xff6e789a);
  static const Color grey600 = Color(0xff58607a);
  static const Color grey700 = Color(0xff42485a);
  static const Color grey800 = Color(0xff2c303a);
  static const Color grey900 = Color(0xff16181a);

  static const Color textPrimary = Color(0xff000000); // Gray-900
  static const Color textSecondary = Color(0xFF6B7280); // Gray-500
  static const Color textDisabled = Color(0xFF9CA3AF); // Gray-400

  static const Color dialogBackgroundColor = Color(0xfff0f4f4);

  // ==========================================================================
  // 간격 및 크기 (Dimensions)
  // const 위젯 내부에서 사용될 수 있으므로 static const 유지
  // ==========================================================================

  static const double baseWidth = 1024.0;
  static const double baseHeight = 768.0;

  // ============================================================================
  // 간격 및 패딩 (Spacing & Padding)
  // ============================================================================

  /// 기본 패딩
  static double get paddingXS => 4.0;
  static double get paddingS => 8.0;
  static double get paddingM => 16.0;
  static double get paddingL => 24.0;
  static double get paddingXL => 32.0;

  /// 기본 여백
  static double get marginXS => 4.0;
  static double get marginS => 8.0;
  static double get marginM => 16.0;
  static double get marginL => 24.0;
  static double get marginXL => 32.0;

  /// Border Radius
  static double get radiusS => 4.0;
  static double get radiusM => 8.0;
  static double get radiusL => 12.0;
  static double get radiusXL => 16.0;

  static const double borderThin = 1.0;
  static const double borderNormal = 2.0;
  static const double borderThick = 4.0;

  static const double spaceXS = 8.0;
  static const double spaceS = 13.0;
  static const double spaceM = 20.0;
  static const double spaceL = 30.0;
  static const double spaceXL = 70.0;

  static const double inputHeight = 40.0;
  static const double buttonHeight = 50.0;
  static const double buttonWidth = 300.0;

  // ==========================================================================
  // 텍스트 스타일 (Text Styles)
  // ==========================================================================

  static const String font = 'AritaDotumKR';

  static TextStyle get textSmall => const TextStyle(
    fontFamily: font,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: -0.8,
    color: textPrimary,
  );

  static TextStyle get textMedium => const TextStyle(
    fontFamily: font,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 18 / 14,
    letterSpacing: -0.8,
    color: textPrimary,
  );

  static TextStyle get textMediumBold => const TextStyle(
    fontFamily: font,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 18 / 14,
    letterSpacing: -0.8,
    color: textPrimary,
  );

  static TextStyle get textLarge => const TextStyle(
    fontFamily: font,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 20 / 16,
    letterSpacing: -0.8,
    color: textPrimary,
  );

  static TextStyle get textLargeBold => const TextStyle(
    fontFamily: font,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.8,
    color: textPrimary,
  );

  ///  헤드라인 텍스트 - 28px
  static TextStyle get textHeadline => const TextStyle(
    fontFamily: font,
    fontSize: 28,
    fontWeight: FontWeight.bold,
    height: 24 / 20,
    letterSpacing: -0.8,
    color: textPrimary,
  );

  static TextStyle get textInfoLabel => const TextStyle(
    fontFamily: font,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: textGray,
  );

  static TextStyle get buttonText => const TextStyle(
    fontFamily: font,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    fontStyle: FontStyle.normal,
    color: textOnPrimary,
  );

  static TextStyle get textDialogButton => const TextStyle(
    fontFamily: font,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: black,
  );

  static TextStyle get textDialogLangButton =>
      const TextStyle(fontFamily: font, fontSize: 40, fontWeight: FontWeight.w600);

  static TextStyle get textInputLabel => const TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: black,
  );

  static TextStyle get textInputLabelOnDark => const TextStyle(
    fontFamily: font,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: white,
  );

  /// Caption - 캡션/설명 텍스트
  static TextStyle get caption =>
      const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: grey600);

  // ==========================================================================
  // 데코레이션 (Decorations)
  // ==========================================================================

  static BoxDecoration get loginCardDecoration => BoxDecoration(
    color: Colors.transparent,
    borderRadius: BorderRadius.circular(radiusS),
    border: Border.all(color: primaryColor, width: borderThick),
  );

  static BoxDecoration get dialogDecoration => BoxDecoration(
    color: primaryColor,
    borderRadius: BorderRadius.circular(radiusM),
    border: Border.all(color: white, width: borderNormal),
  );

  static InputDecoration loginInputDecoration({required String labelText}) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: textInputLabelOnDark,
      fillColor: Colors.transparent,
      filled: true,
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor, width: borderThin),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor, width: borderThin),
      ),
    );
  }

  static InputDecoration formInputDecoration({
    required String labelText,
    double fontSize = 15,
    bool enabled = true,
  }) {
    return InputDecoration(
      label: Text(labelText, maxLines: 2, overflow: TextOverflow.ellipsis),
      labelStyle: TextStyle(
        fontFamily: font,
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        color: black,
      ),
      fillColor: enabled ? textFieldEnabledBg : textFieldDisabledBg,
      filled: true,
      border:
          enabled
              ? const OutlineInputBorder(borderSide: BorderSide(color: primaryColor))
              : const OutlineInputBorder(borderSide: BorderSide.none),
    );
  }

  // ==========================================================================
  // 버튼 스타일 (Button Styles)
  // ==========================================================================

  static final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    shadowColor: Colors.grey,
    padding: const EdgeInsets.symmetric(horizontal: spaceM, vertical: 10.0),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusL)),
    visualDensity: VisualDensity.adaptivePlatformDensity,
    alignment: Alignment.center,
    animationDuration: const Duration(milliseconds: 200),
    enableFeedback: true,
  );

  static final ButtonStyle dialogCloseButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: white,
    overlayColor: primaryColor,
  );

  static final ButtonStyle langSelectedButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  );

  static final ButtonStyle langUnselectedButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: Colors.grey.shade300,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  );

  static final ButtonStyle alertConfirmButtonStyle = ButtonStyle(
    backgroundColor: WidgetStateProperty.all<Color>(primaryColor),
  );

  // ==========================================================================
  // 그림자 (Shadows)
  // ==========================================================================

  static final List<BoxShadow> defaultShadow = [
    BoxShadow(
      color: black.withValues(alpha: 0.1),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static final List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: black.withValues(alpha: 0.15),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  // ==========================================================================
  // 테마 데이터 (ThemeData)
  // ==========================================================================

  static ThemeData get theme => ThemeData(
    fontFamily: font,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: white,

    colorScheme: const ColorScheme.light(
      primary: primaryColor,
      secondary: secondaryColor,
      surface: white,
      error: errorColor,
      onPrimary: white,
      onSecondary: white,
      onSurface: black,
      onError: white,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      foregroundColor: white,
      elevation: 0,
    ),

    cardTheme: CardThemeData(
      color: white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusM)),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryColor,
        foregroundColor: white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusL)),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: textFieldEnabledBg,
      border: const OutlineInputBorder(borderSide: BorderSide(color: primaryColor)),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor, width: borderThin),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: primaryColor, width: borderThin),
      ),
      labelStyle: textInputLabel,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusM),
        side: const BorderSide(color: white, width: borderNormal),
      ),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return primaryColor;
        return null;
      }),
      checkColor: WidgetStateProperty.all(white),
      side: const BorderSide(color: white),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primaryColor,
      foregroundColor: white,
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(color: primaryColor),

    dividerTheme: const DividerThemeData(color: dividerColor, thickness: 1, space: 1),
  );
}
