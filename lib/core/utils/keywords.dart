/// 위험 키워드 사전 + 통화 유형 분류 (RN keywords.ts와 동일).
/// 백엔드 카테고리(matched_patterns)만 오므로 단어 하이라이트/유형은 앱이 근사.

const Map<String, List<String>> kKeywordDict = {
  '수사기관/공공기관 사칭': ['검찰', '경찰', '금융감독원', '금감원', '법원', '수사관', '검사님'],
  '범죄 연루 압박': ['범죄', '연루', '대포통장', '명의도용', '명의 도용', '구속', '체포', '영장'],
  '금전 이체 유도': ['안전계좌', '안전 계좌', '이체', '송금', '입금', '현금 인출', '강제상환', '강제 상환'],
  '개인정보/인증 요구': ['주민등록번호', '계좌번호', '비밀번호', '인증번호', 'OTP'],
  '앱 설치/원격제어 유도': ['앱 설치', '원격제어', '원격', 'URL', '링크'],
  '긴급성/비밀 유지 압박': ['지금 바로', '즉시', '오늘 안', '비밀', '말하지'],
  '대출/신용 빙자': ['저금리', '대출', '신용평점', '신용 평점', '신용등급', '신용 등급', '연장', '우회'],
};

final List<String> kAllKeywords = (kKeywordDict.values.expand((e) => e).toSet().toList())
  ..sort((a, b) => b.length - a.length);

List<String> extractKeywords(String text, [int max = 8]) {
  final found = <String>[];
  for (final kw in kAllKeywords) {
    if (text.contains(kw) && !found.any((f) => f.contains(kw) || kw.contains(f))) {
      found.add(kw);
    }
    if (found.length >= max) break;
  }
  return found;
}

String categorizeType(List<String> matched, String text) {
  bool has(String k) => text.contains(k);
  if (has('저금리') || has('신용평점') || has('신용 평점') || has('대출') || has('강제상환')) {
    return '대출사기형';
  }
  if (matched.contains('수사기관/공공기관 사칭') ||
      matched.contains('범죄 연루 압박') ||
      has('검찰') ||
      has('금감원')) {
    return '수사기관 사칭형';
  }
  if (has('납치') || has('협박') || has('사고') || has('가족')) return '납치·협박형';
  if (matched.isNotEmpty) return '의심 통화';
  return '정상 통화';
}
