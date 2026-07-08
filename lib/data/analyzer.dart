import 'models.dart';

/// 앱 내부 목 분석기 (RN analyzer.ts / 백엔드 rag_detector 규칙 이식).
class _Pattern {
  final String name;
  final List<RegExp> regex;
  final double weight;
  final String evidence;
  const _Pattern(this.name, this.regex, this.weight, this.evidence);
}

final List<_Pattern> _patterns = [
  _Pattern('수사기관/공공기관 사칭',
      [RegExp('검찰'), RegExp('경찰'), RegExp('금융감독원'), RegExp('금감원'), RegExp('법원'), RegExp('수사관')],
      0.42, '검찰·금감원 등 수사기관/공공기관을 사칭하는 표현이 탐지되었습니다.'),
  _Pattern('범죄 연루 압박',
      [RegExp('범죄.*연루'), RegExp('대포통장'), RegExp('명의.*도용'), RegExp('구속'), RegExp('체포'), RegExp('영장')],
      0.28, '계좌가 범죄에 연루되었다며 압박하는 정황이 확인되었습니다.'),
  _Pattern('금전 이체 유도',
      [RegExp('안전계좌'), RegExp('이체'), RegExp('송금'), RegExp('입금'), RegExp('현금.*인출'), RegExp('강제.?상환')],
      0.26, '안전계좌 이체 등 금전을 요구·유도하는 표현이 탐지되었습니다.'),
  _Pattern('개인정보/인증 요구',
      [RegExp('주민등록번호'), RegExp('계좌번호'), RegExp('비밀번호'), RegExp('인증번호'), RegExp('OTP', caseSensitive: false)],
      0.22, '계좌번호·인증번호 등 민감한 개인정보를 요구하고 있습니다.'),
  _Pattern('앱 설치/원격제어 유도',
      [RegExp('앱.*설치'), RegExp('원격'), RegExp('원격제어'), RegExp('URL', caseSensitive: false), RegExp('링크.*클릭')],
      0.18, '앱 설치·원격제어를 유도하는 표현이 탐지되었습니다.'),
  _Pattern('긴급성/비밀 유지 압박',
      [RegExp('지금.*바로'), RegExp('즉시'), RegExp('오늘.*안'), RegExp('비밀'), RegExp('말하지.*마')],
      0.14, '즉시 처리·비밀 유지를 강요하는 압박 정황이 있습니다.'),
  _Pattern('대출/신용 빙자',
      [RegExp('저금리'), RegExp('신용.?평점'), RegExp('신용.?등급'), RegExp('대출'), RegExp('연장'), RegExp('우회')],
      0.4, '저금리 대출·신용평점 하락을 빙자해 상환/이체를 압박하고 있습니다.'),
];

AnalyzeResult analyze(String text) {
  final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  final matched = <String>[];
  double score = 0;
  for (final p in _patterns) {
    if (p.regex.any((r) => r.hasMatch(cleaned))) {
      matched.add(p.name);
      score += p.weight;
    }
  }
  if (score > 0.96) score = 0.96;
  final primary = matched.isNotEmpty
      ? _patterns.firstWhere((p) => p.name == matched.first)
      : null;
  return AnalyzeResult(
    score >= 0.6,
    (score * 10000).round() / 10000,
    matched,
    primary?.evidence ?? '특별한 위험 신호가 발견되지 않았습니다.',
  );
}
