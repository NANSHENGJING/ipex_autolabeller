import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApAlertDialog extends StatelessWidget {
  const ApAlertDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = '확인',
    this.cancelText = '취소',
    this.showCancelButton = true,
    this.onConfirm,
    this.onCancel,
    this.width,
    this.height,
  });

  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final bool showCancelButton;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final double? width;
  final double? height;

  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = '확인',
    String cancelText = '취소',
    bool showCancelButton = true,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.85,
              end: 1.0,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack)),
            child: child,
          ),
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return ApAlertDialog(
          title: title,
          message: message,
          confirmText: confirmText,
          cancelText: cancelText,
          showCancelButton: showCancelButton,
          onConfirm: onConfirm ?? () => Navigator.pop(context, true),
          onCancel: onCancel ?? () => Navigator.pop(context, false),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.dialogBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: width ?? 320, maxWidth: 480),
        child: Padding(
          padding: EdgeInsets.all(AppTheme.paddingXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.textHeadline.copyWith(color: AppTheme.primaryColor),
              ),
              SizedBox(height: AppTheme.paddingM),
              const Divider(color: AppTheme.grey300, thickness: 1),
              SizedBox(height: AppTheme.paddingM),
              Text(message, style: AppTheme.textMedium),
              SizedBox(height: AppTheme.paddingXL),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (showCancelButton) ...[
                    OutlinedButton(
                      onPressed: onCancel ?? () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.grey600,
                        side: const BorderSide(color: AppTheme.grey300),
                        padding: EdgeInsets.symmetric(
                          horizontal: AppTheme.paddingL,
                          vertical: AppTheme.paddingM,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusM),
                        ),
                      ),
                      child: Text(
                        cancelText,
                        style: AppTheme.buttonText.copyWith(color: AppTheme.grey600),
                      ),
                    ),
                    SizedBox(width: AppTheme.paddingM),
                  ],
                  ElevatedButton(
                    onPressed: onConfirm ?? () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: AppTheme.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: AppTheme.paddingL,
                        vertical: AppTheme.paddingM,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                    ),
                    child: Text(confirmText, style: AppTheme.buttonText),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
