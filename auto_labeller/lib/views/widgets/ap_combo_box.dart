import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApComboItem<T> {
  const ApComboItem({required this.value, required this.label});
  final T value;
  final String label;
}

class ApComboBox<T> extends StatefulWidget {
  const ApComboBox({
    super.key,
    this.label,
    this.hint,
    required this.items,
    this.value,
    this.onChanged,
    this.enabled = true,
    this.labelWidth,
    this.primaryColor = AppTheme.primaryColor,
    this.width,
    this.dropdownMaxHeight,
    this.labelFontSize,
    this.fieldFontSize,
  });

  final String? label;
  final String? hint;
  final List<ApComboItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final bool enabled;
  final double? labelWidth;
  final Color primaryColor;
  final double? width;

  /// 드롭다운 메뉴 최대 높이 (기본 300)
  final double? dropdownMaxHeight;
  final double? labelFontSize;
  final double? fieldFontSize;

  @override
  State<ApComboBox<T>> createState() => _ApComboBoxState<T>();
}

class _ApComboBoxState<T> extends State<ApComboBox<T>> {
  late final ValueNotifier<T?> _valueNotifier;

  @override
  void initState() {
    super.initState();
    _valueNotifier = ValueNotifier<T?>(widget.value);
  }

  @override
  void didUpdateWidget(ApComboBox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _valueNotifier.value = widget.value;
    }
  }

  @override
  void dispose() {
    _valueNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppTheme.radiusM);

    final dropdown = DropdownButtonFormField2<T>(
      isExpanded: true,
      valueListenable: _valueNotifier,
      hint:
          widget.hint != null
              ? Text(
                widget.hint!,
                style: AppTheme.textMedium.copyWith(
                  fontSize: widget.fieldFontSize,
                  color: AppTheme.grey400,
                ),
              )
              : null,
      style: AppTheme.textMedium.copyWith(
        fontSize: widget.fieldFontSize,
        fontWeight: FontWeight.w500,
        color: widget.enabled ? AppTheme.black : AppTheme.grey500,
      ),
      onChanged:
          widget.enabled
              ? (v) {
                _valueNotifier.value = v;
                widget.onChanged?.call(v);
              }
              : null,
      // validator: widget.validator,
      // onSaved: widget.onSaved,

      // ApTextField와 동일한 InputDecoration 스타일
      decoration: InputDecoration(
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
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppTheme.errorColor),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppTheme.errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 4),
      ),

      // 화살표 아이콘 (v3: iconSize / iconEnabledColor / iconDisabledColor 분리)
      iconStyleData: IconStyleData(
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        iconSize: 22,
        iconEnabledColor: widget.primaryColor,
        iconDisabledColor: AppTheme.grey400,
      ),

      // 버튼 내부 패딩 (v3: FormFieldButtonStyleData)
      buttonStyleData: const FormFieldButtonStyleData(),

      // 드롭다운 메뉴 스타일
      dropdownStyleData: DropdownStyleData(
        maxHeight: widget.dropdownMaxHeight ?? 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          color: AppTheme.white,
          boxShadow: AppTheme.elevatedShadow,
        ),
        scrollbarTheme: ScrollbarThemeData(
          thumbColor: WidgetStateProperty.all(AppTheme.grey300),
          radius: const Radius.circular(4),
          thickness: WidgetStateProperty.all(4),
        ),
      ),

      // 메뉴 아이템 스타일 (v3: height는 DropdownItem으로 이동)
      menuItemStyleData: MenuItemStyleData(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        selectedMenuItemBuilder:
            (context, child) => Container(
              color: widget.primaryColor.withValues(alpha: 0.08),
              child: child,
            ),
      ),

      // v3: DropdownMenuItem → DropdownItem (height 직접 지정)
      items:
          widget.items
              .map(
                (e) => DropdownItem<T>(value: e.value, height: 44, child: Text(e.label)),
              )
              .toList(),
    );

    Widget result;

    if (widget.label == null) {
      result = dropdown;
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
        children: [
          if (widget.labelWidth != null)
            SizedBox(
              width: widget.labelWidth!,
              child: Text(widget.label!, style: labelStyle, textAlign: TextAlign.right),
            )
          else
            Text(widget.label!, style: labelStyle),
          const SizedBox(width: 10),
          Expanded(child: dropdown),
        ],
      );
    }

    if (widget.width != null) return SizedBox(width: widget.width, child: result);
    return result;
  }
}
