import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

enum ApButtonType { primary, secondary, danger, success }

class ApButton extends StatelessWidget {
  const ApButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ApButtonType.primary,
    this.icon,
    this.width,
    this.height,
    this.fontSize,
    this.isLoading = false,
    this.isFullWidth = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final ApButtonType type;
  final IconData? icon;
  final double? width;
  final double? height;
  final double? fontSize;
  final bool isLoading;
  final bool isFullWidth;

  bool get isEnabled => onPressed != null && !isLoading;

  Color _getBackgroundColor() {
    switch (type) {
      case ApButtonType.primary:
        return AppTheme.primaryColor;
      case ApButtonType.secondary:
        return AppTheme.secondaryColor;
      case ApButtonType.danger:
        return AppTheme.errorColor;
      case ApButtonType.success:
        return AppTheme.successColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonWidth = isFullWidth ? double.infinity : width;
    final buttonHeight = (height ?? 40);
    final textSize = (fontSize ?? 14);

    return SizedBox(
      width: buttonWidth,
      height: buttonHeight,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _getBackgroundColor(),
          foregroundColor: AppTheme.white,
          disabledBackgroundColor: AppTheme.grey400,
          disabledForegroundColor: AppTheme.grey300,
          elevation: 2,
          shadowColor: AppTheme.black.withAlpha(30),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusM),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        child: _buildButtonChild(textSize),
      ),
    );
  }

  Widget _buildButtonChild(double textSize) {
    if (isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.white),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: textSize), const SizedBox(width: 8)],
        Text(text, style: AppTheme.buttonText.copyWith(fontSize: textSize)),
      ],
    );
  }
}
