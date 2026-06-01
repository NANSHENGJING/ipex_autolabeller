import 'package:flutter/material.dart';
import 'package:pyraon_dpc_m/theme/app_theme.dart';

class ApLoadingOverlay extends StatelessWidget {
  const ApLoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.progress,
    this.backgroundOpacity = 0.5,
  });

  final bool isLoading;
  final Widget child;
  final String? message;
  final double? progress;
  final double backgroundOpacity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: AppTheme.black.withValues(alpha: backgroundOpacity),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppTheme.elevatedShadow,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (progress == null)
                      const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                        strokeWidth: 4,
                      )
                    else
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: CircularProgressIndicator(
                          value: progress,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryColor,
                          ),
                          backgroundColor: AppTheme.grey200,
                          strokeWidth: 6,
                        ),
                      ),
                    if (message != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        message!,
                        style: AppTheme.textMedium.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppTheme.grey800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    if (progress != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        '${(progress! * 100).toInt()}%',
                        style: AppTheme.textHeadline.copyWith(
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
