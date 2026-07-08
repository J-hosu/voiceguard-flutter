import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// 위험 등급 — UI 진실 소스. 주의 70% / 강한경고 85%(설정 조정). (RN riskLevel.ts와 동일)
enum RiskLevel { safe, warning, danger }

const double kWarningThreshold = 0.7;
const double kDefaultDangerThreshold = 0.85;

RiskLevel riskLevelFromScore(double score, [double danger = kDefaultDangerThreshold]) {
  if (score >= danger) return RiskLevel.danger;
  if (score >= kWarningThreshold) return RiskLevel.warning;
  return RiskLevel.safe;
}

int toPercent(double score) => (score.clamp(0, 1) * 100).round();

String riskLabel(RiskLevel l) =>
    switch (l) { RiskLevel.danger => '위험', RiskLevel.warning => '주의', RiskLevel.safe => '정상' };

String riskHeadline(RiskLevel l) =>
    switch (l) { RiskLevel.danger => '강한 경고', RiskLevel.warning => '주의 필요', RiskLevel.safe => '정상' };

Color riskColor(RiskLevel l, AppColors c) =>
    switch (l) { RiskLevel.danger => c.danger, RiskLevel.warning => c.warning, RiskLevel.safe => c.safe };

Color riskColorText(RiskLevel l, AppColors c) =>
    switch (l) { RiskLevel.danger => c.dangerText, RiskLevel.warning => c.warningText, RiskLevel.safe => c.safeText };

Color riskColorFaint(RiskLevel l, AppColors c) =>
    switch (l) { RiskLevel.danger => c.dangerFaint, RiskLevel.warning => c.warningFaint, RiskLevel.safe => c.safeFaint };

IconData riskIcon(RiskLevel l) => switch (l) {
      RiskLevel.danger => Icons.error,
      RiskLevel.warning => Icons.warning_amber_rounded,
      RiskLevel.safe => Icons.verified_user,
    };
