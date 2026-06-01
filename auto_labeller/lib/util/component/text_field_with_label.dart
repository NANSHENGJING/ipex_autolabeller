import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';

// ignore: must_be_immutable
class TextFieldWithLabel extends StatefulWidget {
  TextFieldWithLabel({
    super.key,
    required this.onTextSubmitted,
    required this.labelText,
    required this.hintText,
    required this.dLabelWidth,
    required this.dFrontBlankWidth,
    required this.dBackBlankWidth,
    required this.dFontSize,
    this.controller,
    this.focusNode, // FocusNode 추가
    this.minLines = 1,
    this.maxLines = 1,
    this.bEnable = true,
    this.initialText = '', // 기본값 추가
    this.labelTextAlign = TextAlign.right,
    this.dCenterBlankWidth = 0.0,
    this.dHeight = 0.0,
  });
  final String labelText;
  final String hintText;
  final double dLabelWidth;
  final double dFrontBlankWidth;
  final double dBackBlankWidth;
  final double dFontSize;
  final TextEditingController? controller;
  final FocusNode? focusNode; // FocusNode 추가
  final ValueChanged<String> onTextSubmitted;
  int minLines;
  int maxLines;
  bool bEnable;
  String initialText; // 새로운 변수 추가
  TextAlign labelTextAlign;
  double dCenterBlankWidth;
  double dHeight;

  @override
  State<TextFieldWithLabel> createState() => _TextFieldWithLabelState();
}

class _TextFieldWithLabelState extends State<TextFieldWithLabel> {
  late TextEditingController _controller;
  final FocusNode _keyboardFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ?? TextEditingController(text: widget.initialText); // 초기 텍스트 설정
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      // 엔터 키 감지 (CR, LF)
      if (event.logicalKey == LogicalKeyboardKey.enter) {
        setState(() {
          widget.onTextSubmitted(_controller.text);
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      onKeyEvent: _handleKeyEvent,
      child: SizedBox(
        height: widget.dHeight == 0.0 ? null : widget.dHeight,
        child: Row(
          children: [
            SizedBox(width: widget.dFrontBlankWidth),
            SizedBox(
              width: widget.dLabelWidth,
              child: Text(
                widget.labelText,
                style: TextStyle(
                  fontFamily: AppTheme.font,
                  fontSize: widget.dFontSize,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.black,
                ),
                textAlign: widget.labelTextAlign,
              ),
            ),
            SizedBox(
              width:
                  widget.dBackBlankWidth == 0.0
                      ? widget.dFrontBlankWidth
                      : widget.dCenterBlankWidth,
            ),
            Expanded(
              child: TextField(
                textInputAction: TextInputAction.go,
                minLines: widget.minLines,
                maxLines: widget.maxLines,
                textAlignVertical: TextAlignVertical.top,
                keyboardType: TextInputType.multiline, // 여러 줄 입력 허용
                enabled: widget.bEnable,
                controller: _controller, // _controller로 변경
                decoration: InputDecoration(
                  label: Text(
                    widget.hintText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // labelText: widget.hintText,
                  labelStyle: TextStyle(
                    fontFamily: AppTheme.font,
                    fontSize: widget.dFontSize,
                    fontWeight: FontWeight.w500,
                    color: widget.bEnable ? Colors.black : Colors.black,
                  ),
                  fillColor:
                      widget.bEnable
                          ? AppTheme.textFieldEnabledBg
                          : AppTheme.textFieldDisabledBg,
                  filled: true,
                  border:
                      widget.bEnable
                          ? const OutlineInputBorder(
                            borderSide: BorderSide(color: AppTheme.primaryColor),
                          )
                          : const OutlineInputBorder(borderSide: BorderSide.none),
                ),
                onSubmitted: (text) {
                  widget.onTextSubmitted(text);
                },
                style: TextStyle(
                  fontFamily: AppTheme.font,
                  fontSize: widget.dFontSize,
                  fontWeight: FontWeight.w500,
                  color: widget.bEnable ? AppTheme.primaryColor : AppTheme.black,
                ),
                textAlign: TextAlign.left,
                focusNode: widget.focusNode,
              ),
            ),
            SizedBox(width: widget.dBackBlankWidth),
          ],
        ),
      ),
    );
  }
}
