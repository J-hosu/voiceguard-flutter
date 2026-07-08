import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/risk_level.dart';
import '../state/providers.dart';
import '../widgets/app_widgets.dart';
import '../widgets/call_card.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});
  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  RiskLevel? _filter; // null = 전체

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final results = ref.watch(callsProvider);
    final threshold = ref.watch(settingsProvider).dangerThreshold;

    final withLevel = results.map((r) => (r, riskLevelFromScore(r.finalScore, threshold))).toList();
    int count(RiskLevel l) => withLevel.where((x) => x.$2 == l).length;
    final shown = withLevel.where((x) => _filter == null || x.$2 == _filter).toList();

    return SafeArea(
      bottom: false,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Text('히스토리', style: TextStyle(color: c.text, fontSize: 26, fontWeight: FontWeight.w800)),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
            Row(children: [
              _countBox(c, RiskLevel.danger, '위험', count(RiskLevel.danger)),
              const SizedBox(width: 10),
              _countBox(c, RiskLevel.warning, '주의', count(RiskLevel.warning)),
              const SizedBox(width: 10),
              _countBox(c, RiskLevel.safe, '정상', count(RiskLevel.safe)),
            ]),
            const SizedBox(height: 16),
            if (shown.isEmpty)
              AppCard(child: Text('해당하는 통화 내역이 없습니다.', textAlign: TextAlign.center, style: TextStyle(color: c.textMuted)))
            else
              ...shown.map((x) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CallCard(
                      result: x.$1,
                      dangerThreshold: threshold,
                      onTap: () => context.push('/result?id=${x.$1.id}'),
                    ),
                  )),
          ]),
        ),
      ]),
    );
  }

  Widget _countBox(AppColors c, RiskLevel level, String label, int count) {
    final active = _filter == level;
    final textCol = riskColorText(level, c);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = active ? null : level),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: riskColorFaint(level, c),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: active ? textCol : Colors.transparent, width: 2),
          ),
          child: Column(children: [
            Text('$count', style: TextStyle(color: textCol, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: textCol, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
