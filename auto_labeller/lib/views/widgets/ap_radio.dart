import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApRadioItem<T> {
  const ApRadioItem({required this.value, required this.label});
  final T value;
  final String label;
}

class ApRadioGroup<T> extends StatelessWidget {
  const ApRadioGroup({
    super.key,
    this.label,
    required this.items,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.direction = Axis.horizontal,
    this.labelWidth,
    this.primaryColor = AppTheme.primaryColor,
    this.labelFontSize,
    this.itemFontSize,
  });

  final String? label;
  final List<ApRadioItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;
  final bool enabled;
  final Axis direction;
  final double? labelWidth;
  final Color primaryColor;
  final double? labelFontSize;
  final double? itemFontSize;

  @override
  Widget build(BuildContext context) {
    final radioList = _buildRadioList();

    if (label == null) return radioList;

    final labelStyle = AppTheme.textMedium.copyWith(
      fontSize: labelFontSize,
      fontWeight: FontWeight.bold,
      color: primaryColor == AppTheme.primaryColor ? AppTheme.black : AppTheme.white,
    );

    return Row(
      crossAxisAlignment:
          direction == Axis.vertical
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
      children: [
        if (labelWidth != null)
          SizedBox(
            width: labelWidth!,
            child: Text(label!, style: labelStyle, textAlign: TextAlign.right),
          )
        else
          Text(label!, style: labelStyle),
        const SizedBox(width: 10),
        radioList,
      ],
    );
  }

  Widget _buildRadioList() {
    final radioItems = items.map((item) => _buildItem(item)).toList();

    // RadioGroup이 groupValue를 관리 — Radio 위젯에서 groupValue/onChanged 제거
    final child =
        direction == Axis.horizontal
            ? Row(mainAxisSize: MainAxisSize.min, children: radioItems)
            : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: radioItems,
            );

    return RadioGroup<T>(
      groupValue: value,
      onChanged: (T? v) {
        if (enabled && v != null) onChanged(v);
      },
      child: IgnorePointer(ignoring: !enabled, child: child),
    );
  }

  Widget _buildItem(ApRadioItem<T> item) {
    final isSelected = value == item.value;

    return Padding(
      padding: const EdgeInsets.only(right: 16, top: 2, bottom: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 25,
            height: 20,
            child: Radio<T>(
              value: item.value,
              // groupValue/onChanged 제거 — RadioGroup 조상이 관리
              activeColor: primaryColor,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: 4),
          // 라벨 탭도 선택되도록 별도 GestureDetector
          GestureDetector(
            onTap: enabled ? () => onChanged(item.value) : null,
            child: Text(
              item.label,
              style: AppTheme.textMedium.copyWith(
                fontSize: itemFontSize,
                color:
                    enabled
                        ? (isSelected ? primaryColor : AppTheme.grey700)
                        : AppTheme.grey400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
