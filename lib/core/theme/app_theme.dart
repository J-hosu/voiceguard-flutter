import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Material 3 ThemeData (라이트/다크). AppColors를 ThemeExtension으로 주입.
class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final scheme = ColorScheme.fromSeed(
      seedColor: c.primary,
      brightness: brightness,
    ).copyWith(surface: c.bg);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.bg,
      colorScheme: scheme,
      extensions: [c],
      fontFamily: null, // 시스템 기본(한글 렌더 양호)
    );
  }
}
