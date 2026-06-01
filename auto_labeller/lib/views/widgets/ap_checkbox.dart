import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApCheckbox extends StatelessWidget {
  const ApCheckbox({
    super.key,
    this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.labelWidth,
    this.primaryColor = AppTheme.primaryColor,
    this.labelFontSize,
  });

  final String? label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;
  final double? labelWidth;
  final Color primaryColor;
  final double? labelFontSize;

  @override
  Widget build(BuildContext context) {
    final checkbox = SizedBox(
      width: 20,
      height: 20,
      child: Checkbox(
        value: value,
        onChanged: enabled ? (v) => onChanged(v ?? false) : null,
        activeColor: primaryColor,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ),
    );

    if (label == null) return checkbox;

    return GestureDetector(
      onTap: enabled ? () => onChanged(!value) : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          checkbox,
          const SizedBox(width: 4),
          if (labelWidth != null)
            SizedBox(
              width: labelWidth!,
              child: Text(label!, style: _labelStyle),
            )
          else
            Text(label!, style: _labelStyle),
        ],
      ),
    );
  }

  TextStyle get _labelStyle => AppTheme.textMedium.copyWith(
    fontSize: labelFontSize,
    color: enabled
        ? (value ? primaryColor : AppTheme.grey700)
        : AppTheme.grey400,
  );
}
