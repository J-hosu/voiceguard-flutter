/// 데이터 모델 (RN types.ts 대응).

class TranscriptTurn {
  final int turnIndex;
  final String role;
  final bool isMine; // 화면 좌/우 (온디바이스 화자분리 불가 → 근사)
  final String content;
  final int atSec;
  final double? riskScore;
  final List<String> keywords;

  TranscriptTurn({
    required this.turnIndex,
    required this.role,
    required this.isMine,
    required this.content,
    required this.atSec,
    this.riskScore,
    this.keywords = const [],
  });

  Map<String, dynamic> toJson() => {
        'turnIndex': turnIndex,
        'role': role,
        'isMine': isMine,
        'content': content,
        'atSec': atSec,
        'riskScore': riskScore,
        'keywords': keywords,
      };

  factory TranscriptTurn.fromJson(Map<String, dynamic> j) => TranscriptTurn(
        turnIndex: j['turnIndex'] ?? 0,
        role: j['role'] ?? 'speaker_a',
        isMine: j['isMine'] ?? false,
        content: j['content'] ?? '',
        atSec: j['atSec'] ?? 0,
        riskScore: (j['riskScore'] as num?)?.toDouble(),
        keywords: (j['keywords'] as List?)?.cast<String>() ?? const [],
      );
}

class CallResult {
  final int id;
  final String name;
  final String category;
  final double finalScore;
  final List<String> matchedPatterns;
  final String coreEvidence;
  final List<String> keywords;
  final List<TranscriptTurn> turns;
  final String source; // realtime | file
  final String createdAt; // ISO
  final int durationSec;

  CallResult({
    required this.id,
    required this.name,
    required this.category,
    required this.finalScore,
    required this.matchedPatterns,
    required this.coreEvidence,
    required this.keywords,
    required this.turns,
    required this.source,
    required this.createdAt,
    required this.durationSec,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'finalScore': finalScore,
        'matchedPatterns': matchedPatterns,
        'coreEvidence': coreEvidence,
        'keywords': keywords,
        'turns': turns.map((t) => t.toJson()).toList(),
        'source': source,
        'createdAt': createdAt,
        'durationSec': durationSec,
      };

  factory CallResult.fromJson(Map<String, dynamic> j) => CallResult(
        id: j['id'] ?? 0,
        name: j['name'] ?? '',
        category: j['category'] ?? '의심 통화',
        finalScore: (j['finalScore'] as num?)?.toDouble() ?? 0,
        matchedPatterns: (j['matchedPatterns'] as List?)?.cast<String>() ?? const [],
        coreEvidence: j['coreEvidence'] ?? '',
        keywords: (j['keywords'] as List?)?.cast<String>() ?? const [],
        turns: (j['turns'] as List?)
                ?.map((e) => TranscriptTurn.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        source: j['source'] ?? 'realtime',
        createdAt: j['createdAt'] ?? '',
        durationSec: j['durationSec'] ?? 0,
      );
}

class AnalyzeResult {
  final bool isPhishing;
  final double riskScore;
  final List<String> matchedPatterns;
  final String coreEvidence;
  AnalyzeResult(this.isPhishing, this.riskScore, this.matchedPatterns, this.coreEvidence);
}
