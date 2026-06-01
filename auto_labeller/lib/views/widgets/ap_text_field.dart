import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

enum ApTextFieldType { text, number, password }

class ApTextField extends StatefulWidget {
  const ApTextField({
    super.key,
    this.label,
    this.hint,
    this.initialValue,
    this.type = ApTextFieldType.text,
    this.controller,
    this.focusNode,
    this.onSubmitted,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.labelWidth,
    this.showLabel = true,
    this.primaryColor = AppTheme.primaryColor,
    this.width,
    this.height,
    this.labelFontSize,
    this.fieldFontSize,
    this.labelColor,
    this.fieldColor,
    this.fieldWidth,
  });

  final String? label; // 라벨 텍스트
  final String? hint; // 히든 텍스트
  final String? initialValue; // 초기 값
  final ApTextFieldType type;
  final TextEditingController? controller; // 텍스트 필드 컨트롤러
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted; // 제출 시 호출되는 콜백
  final ValueChanged<String>? onChanged; // 변경 시 호출되는 콜백
  final bool enabled;
  final bool readOnly; // 읽기 전용 여부
  final int? maxLines; // 최대 줄 수
  final int? minLines; // 최소 줄 수
  final String? errorText; // 에러 텍스트
  final Widget? prefixIcon; // 접두사 아이콘
  final Widget? suffixIcon; // 접미사 아이콘
  final double? labelWidth; // 라벨 너비
  final bool showLabel; // 라벨 표시 여부
  final Color primaryColor; // 프라이머리 색상
  final double? width;
  final double? height;
  final double? labelFontSize;
  final double? fieldFontSize;
  final Color? labelColor;
  final Color? fieldColor;
  final double? fieldWidth;

  @override
  State<ApTextField> createState() => _ApTextFieldState();
}

class _ApTextFieldState extends State<ApTextField> {
  late TextEditingController _controller;
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController(text: widget.initialValue);
    _obscureText = widget.type == ApTextFieldType.password;
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  TextInputType _getKeyboardType() {
    switch (widget.type) {
      case ApTextFieldType.number:
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }

  List<TextInputFormatter>? _getInputFormatters() {
    if (widget.type == ApTextFieldType.number) {
      return [FilteringTextInputFormatter.digitsOnly];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textField = TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      obscureText: _obscureText,
      maxLines: widget.type == ApTextFieldType.password ? 1 : widget.maxLines,
      minLines: widget.minLines,
      keyboardType: _getKeyboardType(),
      inputFormatters: _getInputFormatters(),
      textInputAction: TextInputAction.done,
      onSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      style: AppTheme.textMedium.copyWith(
        fontSize: widget.fieldFontSize,
        fontWeight: FontWeight.w500,
        color: widget.enabled ? widget.fieldColor ?? AppTheme.black : AppTheme.grey500,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        errorText: widget.errorText,
        prefixIcon: widget.prefixIcon,
        suffixIcon: // 비밀번호 타입일 때 비밀번호 보여주기 버튼
            widget.type == ApTextFieldType.password
                ? IconButton(
                  icon: Icon(
                    _obscureText ? Icons.visibility : Icons.visibility_off,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                )
                : widget.suffixIcon,
        filled: true,
        fillColor:
            widget.enabled ? AppTheme.textFieldEnabledBg : AppTheme.textFieldDisabledBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          borderSide:
              widget.enabled ? BorderSide(color: widget.primaryColor) : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          borderSide: BorderSide(color: widget.primaryColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          borderSide: BorderSide(color: widget.primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          borderSide: const BorderSide(color: AppTheme.errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          borderSide: const BorderSide(color: AppTheme.errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );

    Widget result;

    if (!widget.showLabel || widget.label == null) {
      result = textField;
    } else {
      final labelStyle = AppTheme.textMedium.copyWith(
        fontSize: widget.labelFontSize,
        fontWeight: FontWeight.bold,
        color:
            widget.labelColor ??
            (widget.primaryColor == AppTheme.primaryColor
                ? AppTheme.black
                : AppTheme.white),
      );
      result = Row(
        children: [
          if (widget.labelWidth != null)
            SizedBox(
              width: widget.labelWidth!,
              child: Text(widget.label!, style: labelStyle, textAlign: TextAlign.right),
            )
          else
            Text(widget.label!, style: labelStyle),
          const SizedBox(width: 10),
          if (widget.fieldWidth != null)
            SizedBox(width: widget.fieldWidth!, child: textField)
          else
            Expanded(child: textField),
        ],
      );
    }

    if (widget.width != null || widget.height != null) {
      return SizedBox(width: widget.width, height: widget.height, child: result);
    }
    return result;
  }
}
