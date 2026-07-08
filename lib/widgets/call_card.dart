import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/format.dart';
import '../core/utils/risk_level.dart';
import '../data/models.dart';
import 'app_widgets.dart';

/// 최근내역/히스토리 공용 카드
class CallCard extends StatelessWidget {
  final CallResult result;
  final double dangerThreshold;
  final bool showMeta;
  final VoidCallback? onTap;
  const CallCard({
    super.key,
    required this.result,
    required this.dangerThreshold,
    this.showMeta = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final level = riskLevelFromScore(result.finalScore, dangerThreshold);
    final main = riskColor(level, c);
    final mainText = riskColorText(level, c);
    final source = result.source == 'file' ? '파일' : '실시간';
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(children: [
        IconCircle(
          icon: level == RiskLevel.safe ? Icons.verified_user : Icons.gpp_maybe,
          color: main,
          bg: riskColorFaint(level, c),
          size: 40,
          radius: 20,
          iconSize: 20,
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(result.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              showMeta
                  ? '${formatRelativeDate(result.createdAt)} · $source'
                  : formatRelativeDate(result.createdAt),
              style: TextStyle(color: c.textMuted, fontSize: 12),
            ),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${toPercent(result.finalScore)}%',
              style: TextStyle(color: mainText, fontSize: 18, fontWeight: FontWeight.w800)),
          if (showMeta)
            Text(riskLabel(level),
                style: TextStyle(color: mainText, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}
