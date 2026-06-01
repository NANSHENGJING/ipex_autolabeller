import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Clipboard 사용을 위해 필요

class ClipBoardUtil {
  // 텍스트를 클립보드에 복사하는 함수
  // Future<void> copyToClipboard(BuildContext context, String sourceText) async {
  //   String resultMessage = '';
  //   if (sourceText.isNotEmpty) {
  //     Clipboard.setData(ClipboardData(text: sourceText))
  //         .then((_) {
  //           resultMessage = '클립보드에 복사되었습니다: $sourceText';
  //         })
  //         .catchError((error) {
  //           resultMessage = '복사 실패: $error';
  //         });
  //   } else {
  //     resultMessage = '복사할 텍스트가 비어 있습니다.';
  //   }
  //   showSnackBar(context, resultMessage);
  // }

  String copyToClipboard(String sourceText) {
    String resultMessage = '';
    if (sourceText.isNotEmpty) {
      resultMessage = '클립보드에 복사되었습니다: $sourceText';
      Clipboard.setData(ClipboardData(text: sourceText))
      // .then((_) {
      //   resultMessage = '클립보드에 복사되었습니다: $sourceText';
      // })
      .catchError((error) {
        resultMessage = '복사 실패: $error';
      })
      // .whenComplete(() {
      //   // 복사 완료 후 추가 작업이 필요하면 여기에 작성
      //   resultMessage = '클립보드에 복사되었습니다: $sourceText';
      // })
      ;
    } else {
      resultMessage = '복사할 텍스트가 비어 있습니다.';
    }
    return resultMessage;
  }

  Future<void> showSnackBar(BuildContext context, String message) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2), // 메시지가 표시될 시간 (기본값은 4초)
        behavior: SnackBarBehavior.floating, // floating 또는 fixed
        shape: RoundedRectangleBorder(
          // 모양 변경 (선택 사항)
          borderRadius: BorderRadius.circular(10.0),
        ),
        action: SnackBarAction(
          // 선택적 액션 버튼
          label: '확인',
          textColor: Colors.yellow,
          onPressed: () {
            // 액션 버튼 클릭 시 수행할 작업
            ScaffoldMessenger.of(context).hideCurrentSnackBar(); // 스낵바 즉시 숨기기
          },
        ),
      ),
    );
  }
}
