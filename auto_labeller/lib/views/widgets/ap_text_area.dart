import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApTextArea extends StatefulWidget {
  const ApTextArea({
    super.key,
    this.label,
    this.hint,
    this.initialValue,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.enabled = true,
    this.readOnly = false,
    this.minLines = 3,
    this.maxLines = 6,
    this.maxLength,
    this.errorText,
    this.labelWidth,
    this.showLabel = true,
    this.primaryColor = AppTheme.primaryColor,
    this.width,
    this.height,
    this.labelFontSize,
    this.fieldFontSize,
  });

  final String? label;
  final String? hint;
  final String? initialValue;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool readOnly;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final String? errorText;
  final double? labelWidth;
  final bool showLabel;
  final Color primaryColor;
  final double? width;
  final double? height;
  final double? labelFontSize;
  final double? fieldFontSize;

  @override
  State<ApTextArea> createState() => _ApTextAreaState();
}

class _ApTextAreaState extends State<ApTextArea> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppTheme.radiusM);

    final textArea = TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      onChanged: widget.onChanged,
      style: AppTheme.textMedium.copyWith(
        fontSize: widget.fieldFontSize,
        fontWeight: FontWeight.w500,
        color: widget.enabled ? AppTheme.black : AppTheme.grey500,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        errorText: widget.errorText,
        filled: true,
        fillColor:
            widget.enabled ? AppTheme.textFieldEnabledBg : AppTheme.textFieldDisabledBg,
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide:
              widget.enabled ? BorderSide(color: widget.primaryColor) : BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: widget.primaryColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: widget.primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppTheme.errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppTheme.errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );

    Widget result;

    if (!widget.showLabel || widget.label == null) {
      result = textArea;
    } else {
      final labelStyle = AppTheme.textMedium.copyWith(
        fontSize: widget.labelFontSize,
        fontWeight: FontWeight.bold,
        color:
            widget.primaryColor == AppTheme.primaryColor
                ? AppTheme.black
                : AppTheme.white,
      );
      result = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child:
                widget.labelWidth != null
                    ? SizedBox(
                      width: widget.labelWidth!,
                      child: Text(
                        widget.label!,
                        style: labelStyle,
                        textAlign: TextAlign.right,
                      ),
                    )
                    : Text(widget.label!, style: labelStyle),
          ),
          const SizedBox(width: 10),
          Expanded(child: textArea),
        ],
      );
    }

    if (widget.width != null || widget.height != null) {
      return SizedBox(width: widget.width, height: widget.height, child: result);
    }
    return result;
  }
}
