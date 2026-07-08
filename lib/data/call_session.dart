import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/utils/keywords.dart';
import '../core/utils/risk_level.dart';
import 'analyzer.dart';
import 'models.dart';
import 'mock_scenarios.dart';
import 'stt_service.dart';

/// STT → 분석 오케스트레이션 (RN useCallSession 대응). ChangeNotifier로 UI 갱신.
class CallSession extends ChangeNotifier {
  final Scenario scenario;
  final double dangerThreshold;
  final void Function(CallSession)? onDangerCross;

  CallSession(this.scenario, {required this.dangerThreshold, this.onDangerCross});

  final List<TranscriptTurn> turns = [];
  double score = 0;
  RiskLevel level = RiskLevel.safe;
  List<String> matchedPatterns = [];
  String coreEvidence = '';
  int elapsedSec = 0;
  bool finished = false;
  bool running = false;

  double _maxScore = 0;
  int _turnCounter = 0;
  bool _warned = false;
  final List<String> _accum = [];
  SttService? _stt;
  Timer? _timer;
  int _startedMs = 0;

  void start() {
    final s = createSttService(scenario);
    _stt = s;
    s.onTurn = _handleTurn;
    s.onEnd = () {
      finished = true;
      notifyListeners();
    };
    s.onError = (_) {};
    _startedMs = DateTime.now().millisecondsSinceEpoch;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSec = ((DateTime.now().millisecondsSinceEpoch - _startedMs) / 1000).floor();
      notifyListeners();
    });
    s.start();
    running = true;
    notifyListeners();
  }

  void _handleTurn(RecognizedTurn t) {
    _turnCounter++;
    turns.add(TranscriptTurn(
      turnIndex: _turnCounter,
      role: t.role,
      isMine: t.isMine,
      content: t.content,
      atSec: t.atSec,
      keywords: t.isMine ? const [] : extractKeywords(t.content, 4),
    ));
    _accum.add('${t.role}: ${t.content}');
    final r = analyze(_accum.join('\n'));
    score = r.riskScore;
    if (r.riskScore > _maxScore) _maxScore = r.riskScore;
    if (r.matchedPatterns.isNotEmpty) matchedPatterns = r.matchedPatterns;
    if (r.isPhishing) coreEvidence = r.coreEvidence;
    level = riskLevelFromScore(score, dangerThreshold);
    if (!_warned && level == RiskLevel.danger) {
      _warned = true;
      Future.microtask(() => onDangerCross?.call(this));
    }
    notifyListeners();
  }

  void stop() {
    _stt?.stop();
    _timer?.cancel();
    running = false;
  }

  CallResult buildResult(int id) {
    final full = turns.map((t) => '${t.role}: ${t.content}').join('\n');
    return CallResult(
      id: id,
      name: scenario.phone,
      category: categorizeType(matchedPatterns, full),
      finalScore: _maxScore,
      matchedPatterns: matchedPatterns,
      coreEvidence: coreEvidence.isEmpty ? '분석된 위험 근거가 없습니다.' : coreEvidence,
      keywords: extractKeywords(full, 6),
      turns: List.of(turns),
      source: scenario.source,
      createdAt: DateTime.now().toIso8601String(),
      durationSec: elapsedSec,
    );
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
