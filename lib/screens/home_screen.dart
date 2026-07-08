import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/risk_level.dart';
import '../state/providers.dart';
import '../widgets/app_widgets.dart';
import '../widgets/call_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final results = ref.watch(callsProvider);
    final threshold = ref.watch(settingsProvider).dangerThreshold;

    final now = DateTime.now();
    final monthDanger = results.where((r) {
      final d = DateTime.tryParse(r.createdAt);
      if (d == null) return false;
      final sameMonth = d.year == now.year && d.month == now.month;
      return sameMonth && riskLevelFromScore(r.finalScore, threshold) != RiskLevel.safe;
    }).length;
    final recent = results.take(3).toList();

    return Column(children: [
      // 파란 헤더
      Container(
        color: c.primary,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Row(children: [
                  Icon(Icons.verified_user, color: Colors.white, size: 24),
                  SizedBox(width: 9),
                  Text('VoiceGuard AI',
                      style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                ]),
                IconButton(
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.settings, color: Colors.white),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 26),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('이번 달 안전하게 지켜드렸어요',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('$monthDanger',
                        style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800)),
                    const Padding(
                      padding: EdgeInsets.only(left: 5, bottom: 6),
                      child: Text('건 위험 통화 탐지',
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
      // 본문
      Expanded(
        child: Transform.translate(
          offset: const Offset(0, -14),
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [
            _entryCard(context, Icons.show_chart, c.primary, c.primaryFaint, '실시간 통화 감지',
                '지금 통화를 감지합니다', () => context.push('/realtime')),
            const SizedBox(height: 12),
            _entryCard(context, Icons.upload_file, c.accentViolet, c.accentVioletFaint, '음성 파일 분석',
                '녹음 파일을 업로드합니다', () => context.push('/upload')),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('최근 분석 내역',
                  style: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.w800)),
              GestureDetector(
                onTap: () => ref.read(tabIndexProvider.notifier).state = 1,
                child: Text('전체보기', style: TextStyle(color: c.primary, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 12),
            if (recent.isEmpty)
              AppCard(child: Text('아직 분석 내역이 없습니다.', textAlign: TextAlign.center, style: TextStyle(color: c.textMuted)))
            else
              ...recent.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CallCard(
                      result: r,
                      dangerThreshold: threshold,
                      showMeta: false,
                      onTap: () => context.push('/result?id=${r.id}'),
                    ),
                  )),
          ]),
        ),
      ),
    ]);
  }

  Widget _entryCard(BuildContext context, IconData icon, Color ic, Color ibg, String title, String desc,
      VoidCallback onTap) {
    final c = context.c;
    return AppCard(
      onTap: onTap,
      child: Row(children: [
        IconCircle(icon: icon, color: ic, bg: ibg, size: 44, radius: 12, iconSize: 22),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: c.text, fontSize: 15.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(desc, style: TextStyle(color: c.textMuted, fontSize: 12.5)),
          ]),
        ),
        Icon(Icons.chevron_right, color: c.textMuted),
      ]),
    );
  }
}
