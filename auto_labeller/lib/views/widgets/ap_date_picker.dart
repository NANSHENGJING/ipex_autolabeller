import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApDatePicker extends StatefulWidget {
  const ApDatePicker({
    super.key,
    this.label,
    this.hint = '날짜를 선택하세요',
    this.value,
    this.onChanged,
    this.enabled = true,
    this.labelWidth,
    this.primaryColor = AppTheme.primaryColor,
    this.width,
    this.format = 'yyyy-MM-dd',
    this.firstDate,
    this.lastDate,
    this.labelFontSize,
    this.fieldFontSize,
  });

  final String? label;
  final String? hint;

  /// 현재 선택된 날짜
  final DateTime? value;

  /// 날짜 선택 시 콜백
  final ValueChanged<DateTime?>? onChanged;

  final bool enabled;
  final double? labelWidth;
  final Color primaryColor;

  /// 위젯 전체 너비 고정 (null 이면 부모에 맞춤)
  final double? width;

  /// 날짜 표시 포맷 (기본: yyyy-MM-dd)
  final String format;

  /// 선택 가능한 최소 날짜 (기본: 2000-01-01)
  final DateTime? firstDate;

  /// 선택 가능한 최대 날짜 (기본: 2100-12-31)
  final DateTime? lastDate;
  final double? labelFontSize;
  final double? fieldFontSize;

  @override
  State<ApDatePicker> createState() => _ApDatePickerState();
}

class _ApDatePickerState extends State<ApDatePicker> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.value != null ? _fmt(widget.value!) : '',
    );
  }

  @override
  void didUpdateWidget(ApDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _controller.text = widget.value != null ? _fmt(widget.value!) : '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fmt(DateTime date) => DateFormat(widget.format).format(date);

  Future<void> _pick() async {
    if (!widget.enabled) return;
    final results = await showCalendarDatePicker2Dialog(
      context: context,
      config: CalendarDatePicker2WithActionButtonsConfig(
        calendarType: CalendarDatePicker2Type.single, // 단일 날짜 선택
        firstDate: widget.firstDate ?? DateTime(2000), // 최소 날짜
        lastDate: widget.lastDate ?? DateTime(2100, 12, 31), // 최대 날짜
        selectedDayHighlightColor: widget.primaryColor, // 선택된 날짜 하이라이트 색상
        selectedDayTextStyle: AppTheme.textMedium.copyWith(color: AppTheme.white),
        todayTextStyle: AppTheme.textMedium.copyWith(
          color: widget.primaryColor,
        ), // 오늘 날짜 텍스트 스타일
        dayTextStyle: AppTheme.textMedium, // 날짜 텍스트 스타일
        weekdayLabels: const ['일', '월', '화', '수', '목', '금', '토'], // 요일 레이블
        weekdayLabelTextStyle: AppTheme.textSmall.copyWith(
          color: AppTheme.grey600, // 요일 레이블 텍스트 색상
          fontWeight: FontWeight.bold, // 요일 레이블 텍스트 폰트 두께
        ),
        controlsTextStyle: AppTheme.textMedium.copyWith(
          color: AppTheme.primaryColor,
        ), // 컨트롤 텍스트 스타일
        okButtonTextStyle: AppTheme.textMedium.copyWith(
          color: widget.primaryColor,
        ), // 확인 버튼 텍스트 스타일
        cancelButtonTextStyle: AppTheme.textMedium.copyWith(
          color: AppTheme.grey600,
        ), // 취소 버튼 텍스트 스타일
        okButton: Text(
          '확인',
          style: AppTheme.textMedium.copyWith(color: widget.primaryColor),
        ),
        cancelButton: Text(
          '취소',
          style: AppTheme.textMedium.copyWith(color: AppTheme.grey600),
        ), // 취소 버튼
      ),
      dialogSize: const Size(325, 400), // 다이얼로그 크기
      value: [widget.value], // 선택된 날짜
      borderRadius: BorderRadius.circular(AppTheme.radiusM), // 모서리 둥글기
    );

    if (results != null && results.isNotEmpty && results.first != null) {
      final picked = results.first!;
      _controller.text = _fmt(picked);
      widget.onChanged?.call(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppTheme.radiusM);

    final field = TextFormField(
      controller: _controller,
      readOnly: true,
      enabled: widget.enabled,
      onTap: _pick,
      style: AppTheme.textMedium.copyWith(
        fontSize: widget.fieldFontSize,
        fontWeight: FontWeight.w500,
        color: widget.enabled ? AppTheme.black : AppTheme.grey500,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppTheme.textMedium.copyWith(color: AppTheme.grey400),
        filled: true,
        fillColor:
            widget.enabled ? AppTheme.textFieldEnabledBg : AppTheme.textFieldDisabledBg,
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: widget.primaryColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: widget.primaryColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: widget.primaryColor, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        suffixIcon: IconButton(
          icon: Icon(
            Icons.calendar_month_outlined,
            color: widget.enabled ? widget.primaryColor : AppTheme.grey400,
            size: 20,
          ),
          onPressed: widget.enabled ? _pick : null,
        ),
      ),
    );

    Widget result;

    if (widget.label == null) {
      result = field;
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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.labelWidth != null)
            SizedBox(
              width: widget.labelWidth!,
              child: Text(widget.label!, style: labelStyle, textAlign: TextAlign.right),
            )
          else
            Text(widget.label!, style: labelStyle),
          const SizedBox(width: 10),
          Expanded(child: field),
        ],
      );
    }

    if (widget.width != null) return SizedBox(width: widget.width, child: result);
    return result;
  }
}
