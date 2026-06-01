import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApLoginTextField extends StatefulWidget {
  const ApLoginTextField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.isPassword = false,
    this.hint,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final bool isPassword;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<ApLoginTextField> createState() => _ApLoginTextFieldState();
}

class _ApLoginTextFieldState extends State<ApLoginTextField> {
  /// 비밀번호 보여주기/숨기기 상태
  bool _obscure = true;

  /// 라벨 스타일
  static const _labelStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Color(0xFF374151),
  );

  /// 텍스트 필드 모양
  static const _borderRadius = BorderRadius.all(Radius.circular(8));

  /// 일반 텍스트 필드 모양
  static const _normalBorder = OutlineInputBorder(
    borderRadius: _borderRadius,
    borderSide: BorderSide(color: AppTheme.grey200, width: 2),
  );

  /// 포커스된 텍스트 필드 모양
  static const _focusedBorder = OutlineInputBorder(
    borderRadius: _borderRadius,
    borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: _labelStyle),
        const SizedBox(height: 8),
        TextField(
          controller: widget.controller,
          obscureText: widget.isPassword && _obscure,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: const TextStyle(fontSize: 16, color: AppTheme.black),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(color: AppTheme.grey400, fontSize: 15),
            prefixIcon: Icon(widget.icon, color: AppTheme.grey400, size: 20),
            suffixIcon:
                widget.isPassword
                    ? IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: const Color(0xFF9CA3AF),
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    )
                    : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: _normalBorder,
            enabledBorder: _normalBorder,
            focusedBorder: _focusedBorder,
          ),
        ),
      ],
    );
  }
}
