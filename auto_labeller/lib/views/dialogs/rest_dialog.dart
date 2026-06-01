import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

class RestDialog extends StatefulWidget {
  const RestDialog({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _RestDialogState createState() => _RestDialogState();
}

class _RestDialogState extends State<RestDialog> {
  Timer? _timer;
  final DateTime _startTime = DateTime.now();
  Duration? _duration = const Duration(seconds: 0);

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    super.dispose();
    _timer?.cancel();
    _finishRest();
  }

  // 🛠 비동기 데이터 로딩
  Future<void> _initializeData() async {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _duration = DateTime.now().difference(_startTime);
      });
    });
  }

  Future<void> _finishRest() async {
    //add code here : 휴식 종료 처리
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return AlertDialog(
      content: SizedBox(
        width: 400,
        height: 300,
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.local_cafe_rounded, size: 200, color: AppTheme.primaryColor),
            Text(
              '${_duration?.inHours.toString().padLeft(2, '0')}:${(_duration?.inMinutes.remainder(60).toString().padLeft(2, '0'))}:${(_duration?.inSeconds.remainder(60).toString().padLeft(2, '0'))}',
              style: AppTheme.textHeadline,
            ),
            Text(
              localizations.restTime,
              style: const TextStyle(
                fontFamily: AppTheme.font,
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: AppTheme.black,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all<Color>(AppTheme.primaryColor),
          ),
          child: Text(localizations.restEnd, style: AppTheme.textLarge),
        ),
      ],
    );
  }
}
