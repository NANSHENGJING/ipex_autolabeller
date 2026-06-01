import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApCard extends StatelessWidget {
  const ApCard({
    super.key,
    required this.child,
    // 기존
    this.backgroundColor,
    this.padding,
    this.margin,
    this.borderRadius,
    this.hasShadow = true,
    this.borderColor,
    this.borderWidth,
    this.width,
    this.height,
    // 타이틀 (fieldset 스타일)
    this.title,
    this.titleColor,
    this.titleFontSize = 14.0,
    this.titleFontWeight = FontWeight.w600,
    // true 이면 부모 높이를 채움 (PlutoGrid 등 고정 높이 필요 위젯에 사용)
    this.expand = false,
  });

  final Widget child;

  // 기존 옵션
  final Color? backgroundColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final bool hasShadow;
  final Color? borderColor;
  final double? borderWidth;
  final double? width;
  final double? height;

  // 타이틀 옵션
  final String? title;
  final Color? titleColor;
  final double titleFontSize;
  final FontWeight titleFontWeight;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppTheme.white;
    final innerPad = padding ?? EdgeInsets.fromLTRB(16, title != null ? 20 : 16, 16, 16);

    final decoration = BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(borderRadius ?? 12),
      border:
          borderColor != null
              ? Border.all(color: borderColor!, width: borderWidth ?? 1)
              : null,
      boxShadow: hasShadow ? AppTheme.defaultShadow : null,
    );

    // 타이틀 있을 때: Stack으로 테두리 위에 타이틀 겹침 (fieldset 스타일)
    // expand 모드도 동일한 fieldset 스타일 사용 (Positioned.fill로 content 채움)
    if (title != null) {
      return Container(
        width: width,
        height: height,
        margin: _effectiveMargin(),
        decoration: decoration,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            expand
                ? Positioned.fill(child: Padding(padding: innerPad, child: child))
                : Padding(padding: innerPad, child: child),
            Positioned(
              top: -(titleFontSize / 2),
              left: 16,
              child: Container(
                color: bg,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _buildTitleText(),
              ),
            ),
          ],
        ),
      );
    }

    // expand 모드 (타이틀 없음)
    if (expand) {
      return Container(
        width: width,
        height: height,
        margin: _effectiveMargin(),
        decoration: decoration,
        child: Padding(padding: innerPad, child: child),
      );
    }

    // 기본 모드
    return Container(
      width: width,
      height: height,
      margin: _effectiveMargin(),
      decoration: decoration,
      padding: innerPad,
      child: child,
    );
  }

  // 타이틀 있을 때 상단에 타이틀 높이만큼 여백 추가
  EdgeInsetsGeometry _effectiveMargin() {
    final base = margin ?? const EdgeInsets.all(8);
    if (title == null) return base;
    if (base is EdgeInsets) return base.copyWith(top: base.top + titleFontSize);
    return base;
  }

  Widget _buildTitleText() {
    return Text(
      title!,
      style: TextStyle(
        fontSize: titleFontSize,
        fontWeight: titleFontWeight,
        color: titleColor ?? AppTheme.grey600,
      ),
    );
  }
}
