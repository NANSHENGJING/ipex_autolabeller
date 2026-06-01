import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';

class ScreenSizeState {
  const ScreenSizeState({
    this.width = AppTheme.baseWidth,
    this.height = AppTheme.baseHeight,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.ratio = 1.0,
  });
  final double width;
  final double height;
  final double scaleX;
  final double scaleY;
  final double ratio;

  double getRatioSize(double pixel) => pixel * ratio;
}

class ScreenSizeNotifier extends Notifier<ScreenSizeState> {
  @override
  ScreenSizeState build() => const ScreenSizeState();

  void setScreenSize({
    required double width,
    required double height,
    required double devicePixelRatio,
  }) {
    final ratio = width / AppTheme.baseWidth;
    state = ScreenSizeState(
      width: width,
      height: height,
      ratio: ratio,
      scaleX: ratio,
      scaleY: height / AppTheme.baseHeight,
    );
    debugPrint(
      'WIDTH : $width HEIGHT : $height ScaleX : $ratio ScaleY : ${height / AppTheme.baseHeight} devicePixelRatio : $devicePixelRatio',
    );
  }
}

final screenSizeProvider = NotifierProvider<ScreenSizeNotifier, ScreenSizeState>(
  ScreenSizeNotifier.new,
);
