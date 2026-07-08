import 'package:flutter/material.dart';

/// 색상 팔레트 (RN 버전 colors.ts와 동일). 위험 정보는 항상 색+아이콘+텍스트로 함께 전달.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color primary, primaryDark, primaryFaint, onPrimary;
  final Color safe, safeText, safeFaint;
  final Color warning, warningText, warningFaint;
  final Color danger, dangerText, dangerFaint;
  final Color bg, card, cardAlt, border;
  final Color text, textSecondary, textMuted;
  final Color accentViolet, accentVioletFaint;

  const AppColors({
    required this.primary,
    required this.primaryDark,
    required this.primaryFaint,
    required this.onPrimary,
    required this.safe,
    required this.safeText,
    required this.safeFaint,
    required this.warning,
    required this.warningText,
    required this.warningFaint,
    required this.danger,
    required this.dangerText,
    required this.dangerFaint,
    required this.bg,
    required this.card,
    required this.cardAlt,
    required this.border,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.accentViolet,
    required this.accentVioletFaint,
  });

  static const light = AppColors(
    primary: Color(0xFF2563EB),
    primaryDark: Color(0xFF1D4ED8),
    primaryFaint: Color(0xFFE7EEFE),
    onPrimary: Colors.white,
    safe: Color(0xFF1F9D57),
    safeText: Color(0xFF1F9D57),
    safeFaint: Color(0xFFDFF3E6),
    warning: Color(0xFFF5A623),
    warningText: Color(0xFFE0A11B),
    warningFaint: Color(0xFFFBF1D6),
    danger: Color(0xFFE11D2A),
    dangerText: Color(0xFFE11D2A),
    dangerFaint: Color(0xFFFCE4E6),
    bg: Color(0xFFF4F6F9),
    card: Colors.white,
    cardAlt: Color(0xFFF1F3F6),
    border: Color(0xFFEDEFF2),
    text: Color(0xFF1F2937),
    textSecondary: Color(0xFF7B8494),
    textMuted: Color(0xFF9AA2AE),
    accentViolet: Color(0xFF6D5BD0),
    accentVioletFaint: Color(0xFFEAE7FB),
  );

  static const dark = AppColors(
    primary: Color(0xFF3B82F6),
    primaryDark: Color(0xFF2563EB),
    primaryFaint: Color(0xFF1E2A44),
    onPrimary: Colors.white,
    safe: Color(0xFF34C77B),
    safeText: Color(0xFF4ADE80),
    safeFaint: Color(0xFF16301F),
    warning: Color(0xFFF5A623),
    warningText: Color(0xFFF5B942),
    warningFaint: Color(0xFF2E2716),
    danger: Color(0xFFF5544A),
    dangerText: Color(0xFFFB7169),
    dangerFaint: Color(0xFF3A1D1D),
    bg: Color(0xFF121212),
    card: Color(0xFF1C2530),
    cardAlt: Color(0xFF242E3B),
    border: Color(0xFF2A3442),
    text: Color(0xFFECEFF3),
    textSecondary: Color(0xFF9AA5B3),
    textMuted: Color(0xFF7B8798),
    accentViolet: Color(0xFF9C8CF0),
    accentVioletFaint: Color(0xFF241F3A),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => this;
}

/// 통화 화면(항상 어두움)·경고(항상 빨강) 고정색
class FixedColors {
  static const callBg = Color(0xFF1B232F);
  static const callBgChat = Color(0xFF141B24);
  static const callCard = Color(0xFF242E3B);
  static const callBubbleOther = Color(0xFF2A3442);
  static const callTextDim = Color(0xFF8A96A6);
  static const callTextSub = Color(0xFF7B8798);
  static const hangup = Color(0xFFE4362E);
  static const warningScreen = Color(0xFFE11D2A);
  static const amber = Color(0xFFF5A623);
  static const rec = Color(0xFFF5544A);
  static const safeVivid = Color(0xFF34C77B);
}

/// 편의 확장: context.c 로 현재 테마 색 접근
extension AppColorsX on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}
