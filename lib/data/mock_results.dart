import '../core/utils/keywords.dart';
import 'analyzer.dart';
import 'models.dart';
import 'mock_scenarios.dart';

String _isoDaysAgo(int days, [int hour = 14, int min = 20]) {
  final now = DateTime.now();
  final d = DateTime(now.year, now.month, now.day - days, hour, min);
  return d.toIso8601String();
}

CallResult buildResultFromScenario(
  Scenario s, {
  required int id,
  double? scoreOverride,
  required int daysAgo,
  int hour = 14,
  int min = 20,
  String? sourceOverride,
}) {
  final turns = <TranscriptTurn>[];
  for (var i = 0; i < s.turns.length; i++) {
    final t = s.turns[i];
    turns.add(TranscriptTurn(
      turnIndex: i + 1,
      role: t.role,
      isMine: t.isMine,
      content: t.content,
      atSec: t.atSec,
      keywords: t.isMine ? const [] : extractKeywords(t.content, 4),
    ));
  }
  final full = s.turns.map((t) => '${t.role}: ${t.content}').join('\n');
  final r = analyze(full);
  final last = s.turns.isNotEmpty ? s.turns.last : null;
  return CallResult(
    id: id,
    name: s.phone,
    category: categorizeType(r.matchedPatterns, full),
    finalScore: scoreOverride ?? r.riskScore,
    matchedPatterns: r.matchedPatterns,
    coreEvidence: r.coreEvidence,
    keywords: extractKeywords(full, 6),
    turns: turns,
    source: sourceOverride ?? s.source,
    createdAt: _isoDaysAgo(daysAgo, hour, min),
    durationSec: (last?.atSec ?? 30) + 5,
  );
}

final List<CallResult> kMockResults = [
  buildResultFromScenario(scenarioProsecutor, id: 9001, scoreOverride: 0.84, daysAgo: 0, hour: 14, min: 20),
  buildResultFromScenario(scenarioLoan, id: 9002, scoreOverride: 0.73, daysAgo: 2, hour: 11, min: 5),
  buildResultFromScenario(scenarioKidnap, id: 9003, scoreOverride: 0.92, daysAgo: 4, hour: 20, min: 41),
  buildResultFromScenario(scenarioNormal, id: 9004, scoreOverride: 0.12, daysAgo: 6, hour: 9, min: 12),
  buildResultFromScenario(scenarioDelivery, id: 9005, scoreOverride: 0.06, daysAgo: 8, hour: 16, min: 30),
  buildResultFromScenario(scenarioProsecutor, id: 9006, scoreOverride: 0.86, daysAgo: 12, hour: 10, min: 2),
];
