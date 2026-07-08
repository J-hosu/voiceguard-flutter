import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/format.dart';
import '../core/utils/risk_level.dart';
import '../data/info_content.dart';
import '../data/models.dart';
import '../state/providers.dart';
import '../widgets/app_widgets.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final int id;
  const ResultScreen({super.key, required this.id});
  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final threshold = ref.watch(settingsProvider).dangerThreshold;
    final result = ref.read(callsProvider.notifier).getResult(widget.id);

    if (result == null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('통화 상세를 찾을 수 없습니다.\n(앱 재시작 후에는 목데이터/저장된 기록만 열람 가능)',
                  textAlign: TextAlign.center, style: TextStyle(color: c.textMuted, fontSize: 14)),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => context.go('/tabs'),
                child: Text('홈으로', style: TextStyle(color: c.primary, fontSize: 15, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      );
    }

    final level = riskLevelFromScore(result.finalScore, threshold);
    final headerColor = riskColor(level, c);
    final isRisk = level != RiskLevel.safe;

    return Scaffold(
      backgroundColor: c.bg,
      body: Column(children: [
        // 헤더
        Container(
          color: headerColor,
          child: SafeArea(
            bottom: false,
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(children: [
                  IconButton(
                    onPressed: () => context.canPop() ? context.pop() : context.go('/tabs'),
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                  ),
                  const Text('분석 결과', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                ]),
                IconButton(
                  icon: const Icon(Icons.ios_share, color: Colors.white),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(
                      text: '[VoiceGuard 분석 결과]\n유형: ${result.category}\n위험도: ${toPercent(result.finalScore)}% (${riskLabel(level)})\n근거: ${result.coreEvidence}\n키워드: ${result.keywords.join(', ')}',
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('결과 요약을 클립보드에 복사했습니다')));
                  },
                ),
              ]),
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 34),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(isRisk ? Icons.gpp_maybe : Icons.verified_user, size: 16, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(isRisk ? '보이스피싱 의심' : '정상 통화',
                        style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600)),
                  ]),
                  Text('${toPercent(result.finalScore)}%',
                      style: const TextStyle(color: Colors.white, fontSize: 54, fontWeight: FontWeight.w800)),
                  Text(result.category, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                ]),
              ),
            ]),
          ),
        ),
        Expanded(
          child: Transform.translate(
            offset: const Offset(0, -20),
            child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 18), children: [
              AppCard(
                padding: const EdgeInsets.all(15),
                child: Column(children: [
                  Row(children: [
                    _tabBtn(c, 0, '요약'),
                    const SizedBox(width: 8),
                    _tabBtn(c, 1, '대화 내용'),
                    const SizedBox(width: 8),
                    _tabBtn(c, 2, '탐지 근거'),
                  ]),
                  const SizedBox(height: 15),
                  if (_tab == 0) _summary(c, result, isRisk),
                  if (_tab == 1) _chat(c, result),
                  if (_tab == 2) _evidence(c, result, level),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _tabBtn(AppColors c, int idx, String label) {
    final active = _tab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? c.primaryFaint : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            border: active ? null : Border.all(color: c.border),
          ),
          child: Text(label,
              style: TextStyle(
                  color: active ? c.primary : c.textSecondary,
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600)),
        ),
      ),
    );
  }

  Widget _summary(AppColors c, CallResult r, bool isRisk) {
    final bullets = isRisk ? evidenceBullets(r.matchedPatterns) : <String>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(border: Border.all(color: c.border), borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('핵심 근거', style: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          if (isRisk) ...[
            ...bullets.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(children: [
                    IconCircle(icon: Icons.error_outline, color: c.danger, bg: c.dangerFaint, size: 38, radius: 10, iconSize: 19),
                    const SizedBox(width: 12),
                    Expanded(child: Text(b, style: TextStyle(color: c.text, fontSize: 14.5, fontWeight: FontWeight.w700))),
                  ]),
                )),
            Text(r.coreEvidence, style: TextStyle(color: c.textSecondary, fontSize: 13, height: 1.5)),
          ] else
            Row(children: [
              IconCircle(icon: Icons.check_circle_outline, color: c.safe, bg: c.safeFaint, size: 38, radius: 10, iconSize: 19),
              const SizedBox(width: 12),
              Expanded(child: Text('특별한 보이스피싱 위험 신호가 발견되지 않았습니다.',
                  style: TextStyle(color: c.textSecondary, fontSize: 13.5, fontWeight: FontWeight.w600))),
            ]),
        ]),
      ),
      const SizedBox(height: 15),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: c.primaryFaint, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.volume_up_outlined, size: 17, color: c.primary),
            const SizedBox(width: 7),
            Text('권장 행동', style: TextStyle(color: c.primary, fontSize: 14, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 6),
          Text(
            isRisk ? recommendedAction(r.category) : '정상적인 통화로 보입니다. 다만 개인정보·인증번호 요구에는 항상 주의하세요.',
            style: TextStyle(color: c.primary, fontSize: 13, height: 1.5, fontWeight: FontWeight.w500),
          ),
        ]),
      ),
    ]);
  }

  Widget _chat(AppColors c, CallResult r) {
    if (r.turns.isEmpty) {
      return Text('저장된 대화 내용이 없습니다.', textAlign: TextAlign.center, style: TextStyle(color: c.textMuted));
    }
    return Column(children: [
      for (final t in r.turns)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
              crossAxisAlignment: t.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Text('${t.isMine ? '나' : '상대방'} · ${formatDuration(t.atSec)}',
                    style: TextStyle(color: c.textMuted, fontSize: 11)),
                const SizedBox(height: 5),
                Container(
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                  decoration: BoxDecoration(
                    color: t.isMine ? c.primary : c.cardAlt,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(t.isMine ? 14 : 4),
                      topRight: Radius.circular(t.isMine ? 4 : 14),
                      bottomLeft: const Radius.circular(14),
                      bottomRight: const Radius.circular(14),
                    ),
                  ),
                  child: highlightedText(
                    t.content,
                    t.keywords,
                    baseColor: t.isMine ? Colors.white : c.text,
                    highlightColor: c.warningText,
                    highlightBg: c.warningFaint,
                  ),
                ),
              ]),
        ),
    ]);
  }

  Widget _evidence(AppColors c, CallResult r, RiskLevel level) {
    final main = riskColor(level, c);
    final sentences = r.turns.where((t) => !t.isMine && t.keywords.isNotEmpty).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('범죄 유형', style: TextStyle(color: c.text, fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: riskColorFaint(level, c), borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Expanded(
            child: Text('해당 통화는\n"${r.category}"으로\n의심됩니다',
                style: TextStyle(color: c.text, fontSize: 15, height: 1.5, fontWeight: FontWeight.w700)),
          ),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(color: main, shape: BoxShape.circle),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(riskLabel(level), style: const TextStyle(color: Colors.white, fontSize: 11)),
              Text('${toPercent(r.finalScore)}',
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            ]),
          ),
        ]),
      ),
      if (r.keywords.isNotEmpty) ...[
        const SizedBox(height: 22),
        Text('의심되는 주요 단어', style: TextStyle(color: c.text, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Wrap(spacing: 10, runSpacing: 10, children: r.keywords.map((k) => KeywordChip(text: k)).toList()),
      ],
      if (sentences.isNotEmpty) ...[
        const SizedBox(height: 22),
        Text('주요 단어를 사용한 문장', style: TextStyle(color: c.text, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        ...sentences.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: c.cardAlt, borderRadius: BorderRadius.circular(16)),
                child: highlightedText(
                  t.content,
                  t.keywords,
                  baseColor: c.textSecondary,
                  highlightColor: c.text,
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
            )),
      ],
    ]);
  }
}
