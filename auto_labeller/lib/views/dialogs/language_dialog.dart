import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../provider/basic_info.dart';
import '../../theme/app_theme.dart';

class LanguageDialog extends ConsumerWidget {
  const LanguageDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basicInfo = ref.watch(basicInfoProvider);
    final notifier = ref.read(basicInfoProvider.notifier);

    return Dialog(
      backgroundColor: AppTheme.primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        side: const BorderSide(color: AppTheme.white, width: AppTheme.borderNormal),
      ),
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () => notifier.setLocale(const Locale('ko')),
              style: basicInfo.locale.languageCode == 'ko'
                  ? AppTheme.langSelectedButtonStyle
                  : AppTheme.langUnselectedButtonStyle,
              child: Text('한국어', style: AppTheme.textDialogLangButton),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => notifier.setLocale(const Locale('en')),
              style: basicInfo.locale.languageCode == 'en'
                  ? AppTheme.langSelectedButtonStyle
                  : AppTheme.langUnselectedButtonStyle,
              child: Text('English', style: AppTheme.textDialogLangButton),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => notifier.setLocale(const Locale('ja')),
              style: basicInfo.locale.languageCode == 'ja'
                  ? AppTheme.langSelectedButtonStyle
                  : AppTheme.langUnselectedButtonStyle,
              child: Text('日本語', style: AppTheme.textDialogLangButton),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => notifier.setLocale(const Locale('zh')),
              style: basicInfo.locale.languageCode == 'zh'
                  ? AppTheme.langSelectedButtonStyle
                  : AppTheme.langUnselectedButtonStyle,
              child: Text('中文', style: AppTheme.textDialogLangButton),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: AppTheme.dialogCloseButtonStyle,
                  onPressed: () => Navigator.pop(context, 'close'),
                  child: Text(
                    AppLocalizations.of(context)!.close,
                    style: AppTheme.textDialogButton,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
