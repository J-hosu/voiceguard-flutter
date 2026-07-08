import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/format.dart';
import '../core/utils/keywords.dart';
import '../core/utils/risk_level.dart';
import '../data/call_session.dart';
import '../data/mock_scenarios.dart';
import '../state/providers.dart';

class RealtimeScreen extends ConsumerStatefulWidget {
  final String? scenarioId;
  const RealtimeScreen({super.key, this.scenarioId});
  @override
  ConsumerState<RealtimeScreen> createState() => _RealtimeScreenState();
}

class _RealtimeScreenState extends ConsumerState<RealtimeScreen> {
  late final Scenario _scenario;
  late final CallSession _session;
  bool _chatView = false;
  bool _navigatedWarning = false;

  Color _levelColor(RiskLevel l) => switch (l) {
        RiskLevel.safe => FixedColors.safeVivid,
        RiskLevel.warning => FixedColors.amber,
        RiskLevel.danger => FixedColors.rec,
      };

  @override
  void initState() {
    super.initState();
    _scenario = getScenario(widget.scenarioId);
    final threshold = ref.read(settingsProvider).dangerThreshold;
    _session = CallSession(_scenario, dangerThreshold: threshold, onDangerCross: _onDanger);
    _session.start();
  }

  void _onDanger(CallSession s) {
    if (_navigatedWarning || !mounted) return;
    _navigatedWarning = true;
    HapticFeedback.heavyImpact();
    final cat = categorizeType(s.matchedPatterns, s.turns.map((t) => t.content).join(' '));
    context.push('/warning?score=${s.score}&patterns=${Uri.encodeComponent(s.matchedPatterns.join('|'))}&category=${Uri.encodeComponent(cat)}');
  }

  void _endCall() {
    _session.stop();
    final id = DateTime.now().millisecondsSinceEpoch;
    ref.read(callsProvider.notifier).addResult(_session.buildResult(id));
    context.pushReplacement('/result?id=$id');
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _chatView ? FixedColors.callBgChat : FixedColors.callBg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _session,
          builder: (context, _) {
            final level = _session.level;
            final lc = _levelColor(level);
            return Column(children: [
              _topToggle(),
              Expanded(child: _chatView ? _chatBody(lc, level) : _callBody(lc, level)),
            ]);
          },
        ),
      ),
    );
  }

  Widget _topToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(children: [
        IconButton(
          onPressed: () => context.canPop() ? context.pop() : context.go('/tabs'),
          icon: const Icon(Icons.chevron_left, color: Color(0xFFE8ECF2)),
        ),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.all(3),
          child: Row(children: [
            _toggleBtn('통화 화면', !_chatView, () => setState(() => _chatView = false)),
            _toggleBtn('대화 내용', _chatView, () => setState(() => _chatView = true)),
          ]),
        ),
      ]),
    );
  }

  Widget _toggleBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white.withValues(alpha: 0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(label,
            style: TextStyle(
                color: active ? Colors.white : const Color(0xFF8A96A6),
                fontSize: 12.5,
                fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _callBody(Color lc, RiskLevel level) {
    final recentKeywords =
        _session.turns.expand((t) => t.keywords).toSet().toList().reversed.take(3).toList();
    return Column(children: [
      const SizedBox(height: 18),
      Container(
        width: 88,
        height: 88,
        decoration: const BoxDecoration(color: Color(0xFF2B3543), shape: BoxShape.circle),
        child: const Icon(Icons.person, size: 40, color: Color(0xFF8A96A6)),
      ),
      const SizedBox(height: 14),
      const Text('알 수 없음', style: TextStyle(color: Color(0xFF9AA5B3), fontSize: 14)),
      const SizedBox(height: 5),
      Text(_scenario.phone, style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(formatDuration(_session.elapsedSec), style: const TextStyle(color: FixedColors.callTextSub, fontSize: 13)),
      const SizedBox(height: 18),
      // 검사 배지
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: FixedColors.callCard,
          border: Border.all(color: lc, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(children: [
          _gauge(_session.score, lc, 54),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.verified_user, size: 13, color: Color(0xFFAEB8C6)),
                SizedBox(width: 5),
                Text('VOICEGUARD AI 검사', style: TextStyle(color: Color(0xFFAEB8C6), fontSize: 11, fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 4),
              Text(level == RiskLevel.safe ? '분석 중' : '• ${riskHeadline(level)}',
                  style: TextStyle(color: lc, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(recentKeywords.isNotEmpty ? recentKeywords.join(' · ') : '위험 신호를 분석하고 있습니다',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: FixedColors.callTextDim, fontSize: 12)),
            ]),
          ),
        ]),
      ),
      const Spacer(),
      // 액션 그리드 (장식)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: Wrap(children: [
          _action(Icons.radio_button_checked, '녹음'),
          _action(Icons.videocam_outlined, '영상통화'),
          _action(Icons.bluetooth, '블루투스'),
          _action(Icons.volume_up_outlined, '스피커'),
          _action(Icons.mic_off_outlined, '음소거'),
          _action(Icons.dialpad, '키패드'),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(children: [
          GestureDetector(
            onTap: _endCall,
            child: Container(
              width: 66,
              height: 66,
              decoration: const BoxDecoration(color: FixedColors.hangup, shape: BoxShape.circle),
              child: const Icon(Icons.call_end, size: 28, color: Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          const Text('통화 종료 → 결과 보기', style: TextStyle(color: FixedColors.callTextDim, fontSize: 12)),
        ]),
      ),
    ]);
  }

  Widget _action(IconData icon, String label) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 52) / 3,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.09), shape: BoxShape.circle),
            child: Icon(icon, size: 23, color: const Color(0xFFDFE5EE)),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Color(0xFFB3BCC9), fontSize: 12)),
        ]),
      ),
    );
  }

  Widget _chatBody(Color lc, RiskLevel level) {
    final fullText = _session.turns.map((t) => t.content).join(' ');
    final type = categorizeType(_session.matchedPatterns, fullText);
    final keywordCount = _session.turns.expand((t) => t.keywords).toSet().length;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('실시간 대화 내용', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text('${_scenario.phone} · ${formatDuration(_session.elapsedSec)} 통화 중',
                  style: const TextStyle(color: Color(0xFF8794A4), fontSize: 11.5)),
            ]),
          ),
          const Row(children: [
            Icon(Icons.fiber_manual_record, size: 10, color: FixedColors.rec),
            SizedBox(width: 4),
            Text('REC', style: TextStyle(color: FixedColors.rec, fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
        ]),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: FixedColors.callCard,
          border: Border.all(color: lc, width: 1.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          _gauge(_session.score, lc, 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(level == RiskLevel.safe ? '분석 중' : '${riskHeadline(level)} · $type 의심',
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(keywordCount > 0 ? '위험 키워드 $keywordCount건이 감지되었습니다' : '실시간으로 대화를 분석 중입니다',
                  style: const TextStyle(color: FixedColors.callTextDim, fontSize: 12)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Expanded(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          reverse: true,
          itemCount: _session.turns.length,
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, i) {
            final t = _session.turns[_session.turns.length - 1 - i];
            return Column(crossAxisAlignment: t.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
              Text('${t.isMine ? '나' : '상대방'} · ${formatDuration(t.atSec)}',
                  style: const TextStyle(color: Color(0xFF8794A4), fontSize: 11)),
              const SizedBox(height: 5),
              Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                decoration: BoxDecoration(
                  color: t.isMine ? const Color(0xFF2563EB) : FixedColors.callBubbleOther,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(t.isMine ? 14 : 4),
                    topRight: Radius.circular(t.isMine ? 4 : 14),
                    bottomLeft: const Radius.circular(14),
                    bottomRight: const Radius.circular(14),
                  ),
                ),
                child: _highlight(t.content, t.keywords, t.isMine ? Colors.white : const Color(0xFFD7DCE3)),
              ),
            ]);
          },
        ),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFF2A3442)))),
        child: Row(children: [
          const Icon(Icons.graphic_eq, size: 18, color: Color(0xFF2563EB)),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _session.finished ? '분석 완료 · 통화 화면에서 종료를 누르세요' : 'AI가 실시간으로 대화를 분석하고 있습니다...',
              style: const TextStyle(color: Color(0xFF9AA5B3), fontSize: 13),
            ),
          ),
          GestureDetector(
            onTap: _endCall,
            child: const Text('종료', style: TextStyle(color: FixedColors.rec, fontSize: 13, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
    ]);
  }

  Widget _highlight(String text, List<String> keywords, Color base) {
    if (keywords.isEmpty) {
      return Text(text, style: TextStyle(color: base, fontSize: 13.5, height: 1.5));
    }
    final escaped = keywords.map(RegExp.escape).join('|');
    final re = RegExp('($escaped)');
    final spans = <TextSpan>[];
    int last = 0;
    for (final m in re.allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(TextSpan(
        text: m.group(0),
        style: const TextStyle(
            color: FixedColors.amber, backgroundColor: Color(0x38F5A623), fontWeight: FontWeight.w600),
      ));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(TextSpan(style: TextStyle(color: base, fontSize: 13.5, height: 1.5), children: spans));
  }

  Widget _gauge(double score, Color color, double size) {
    // 간이 게이지(원형) — 배지 내부용
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: score.clamp(0, 1),
            strokeWidth: size * 0.1,
            backgroundColor: Colors.white.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        Text('${toPercent(score)}',
            style: TextStyle(color: color, fontSize: size * 0.3, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}
