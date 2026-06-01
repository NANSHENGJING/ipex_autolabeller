import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../util/text_util.dart';

class FileOutput {
  FileOutput({required this.file});
  final File file;

  void log(String message) {
    try {
      file.writeAsStringSync(
        "[${DateTime.now()}] $message\n",
        mode: FileMode.append,
        encoding: utf8,
        flush: true,
      );
    } catch (e) {
      file.writeAsStringSync(
        "[ERROR] 로그 쓰기 실패: $e\n",
        mode: FileMode.append,
        encoding: utf8,
      );
    }
  }
}

class AppLogger {
  static File? _logFile;
  static FileOutput? _output;

  static Future<void> init() async {
    final Directory directory = Directory(
      '${Platform.environment['USERPROFILE']}\\Documents',
    );

    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }

    final DateTime now = DateTime.now();
    _logFile = File(
      '${directory.path}/${TextUtil.dateToDateStr(now)}_${now.hour.toPadded(2)}${now.minute.toPadded(2)}${now.second.toPadded(2)}${now.millisecond}_app_logs.txt',
    );
    if (!_logFile!.existsSync()) {
      _logFile!.writeAsBytesSync([0xEF, 0xBB, 0xBF], mode: FileMode.write);
    }

    _output = FileOutput(file: _logFile!);
    _output!.log("Logger 초기화 완료! (로그 파일: ${_logFile!.path})");
  }

  // 현재 함수 정보를 출력하는 헬퍼 함수
  static void logCurrentFunction(dynamic data, [String message = "Executing"]) {
    final stackTrace = StackTrace.current;
    final frames = stackTrace.toString().split('\n');
    String functionName = 'UnknownFunction';

    // #0: StackTrace.current 관련 내부 호출
    // #1: logCurrentFunction (이 헬퍼 함수 자신)
    // #2: logCurrentFunction을 호출한 함수 (우리가 원하는 함수)
    if (frames.length > 2) {
      final String callerFrame = frames[3]; // 호출자 프레임
      // 정규 표현식: #<숫자> <공백들> <함수명 또는 클래스명.함수명> ...
      // 예: "#2      MyClass.testMethod2 (package:your_app/main.dart:39:20)"
      // 또는 "#2      testFunction1 (package:your_app/main.dart:35:3)"
      final regex = RegExp(r"#\d+\s+([^\s(]+)");
      final match = regex.firstMatch(callerFrame);

      if (match != null && match.groupCount >= 1) {
        functionName = match.group(1)!;
      } else {
        debugPrint("Could not parse function name from caller frame: $callerFrame");
      }
    } else {
      debugPrint("Could not get sufficient stack frames to identify caller.");
    }

    debugPrint('[$functionName] : ${data.toString()}');
    i('[$functionName] : ${data.toString()}');
  }

  static void i(String message) => _output?.log("[INFO] $message");
  static void d(String message) => _output?.log("[DEBUG] $message");
  static void w(String message) => _output?.log("[WARNING] $message");
  static void e(String message) => _output?.log("[ERROR] $message");
}
