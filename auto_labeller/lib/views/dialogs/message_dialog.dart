import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

class MessageDialog {
  // 다이얼로그 표시 함수 추가
  void showErrorDialog(
    BuildContext context,
    String titleText,
    String contentText, {
    String buttonText = 'OK',
  }) {
    final localizations = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            titleText == 'ERROR' ? localizations.error : titleText,
            style: AppTheme.textHeadline.copyWith(color: AppTheme.primaryColor),
          ),
          content: Text(contentText, style: AppTheme.textMedium),
          actions: [
            TextButton(
              onPressed: () {
                // Navigator.of(dialogContext).pop();
                Navigator.pop(dialogContext);
              },
              child: Text(
                AppLocalizations.of(context)?.ok ?? buttonText,
                style: AppTheme.textLarge,
              ),
            ),
          ],
        );
      },
    );
  }

  // 다이얼로그 표시 함수 추가
  Future<void> showErrorDialogAsync(
    BuildContext context,
    String titleText,
    String contentText, {
    String buttonText = 'OK',
  }) async {
    final localizations = AppLocalizations.of(context)!;
    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            titleText == 'ERROR' ? localizations.error : titleText,
            style: AppTheme.textHeadline.copyWith(color: AppTheme.primaryColor),
          ),
          content: Text(contentText, style: AppTheme.textMedium),
          actions: [
            TextButton(
              onPressed: () {
                // Navigator.of(dialogContext).pop();
                Navigator.pop(dialogContext);
              },
              child: Text(
                AppLocalizations.of(context)?.ok ?? buttonText,
                style: AppTheme.textLarge,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<dynamic> showErrorDialogT(
    BuildContext context,
    String titleText,
    String contentText, {
    String buttonText = 'OK',
  }) async {
    final localizations = AppLocalizations.of(context)!;
    return await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            titleText == 'ERROR' ? localizations.error : titleText,
            style: AppTheme.textHeadline.copyWith(color: AppTheme.primaryColor),
          ),
          content: Text(contentText, style: AppTheme.textMedium),
          actions: [
            TextButton(
              onPressed: () {
                // Navigator.of(dialogContext).pop();
                Navigator.pop(dialogContext, true);
              },
              child: Text(
                AppLocalizations.of(context)?.ok ?? buttonText,
                style: AppTheme.textLarge,
              ),
            ),
          ],
        );
      },
    );
  }
}
