/// 정적 안내 콘텐츠 (정보/예방/경고 공유, RN infoContent.ts와 동일).

const List<String> kUrgentSteps = [
  '개인정보·계좌·인증번호는 절대 알려주지 마세요',
  '즉시 전화를 끊고 해당 기관에 직접 재확인하세요',
  '이미 송금했다면 은행에 지급정지를 즉시 요청하세요',
];

class ResponseType {
  final String title;
  final String body;
  const ResponseType(this.title, this.body);
}

const List<ResponseType> kTypeResponses = [
  ResponseType('기관 사칭형',
      '검찰·경찰·금감원은 절대 전화로 금전 이체나 계좌 확인을 요구하지 않습니다. 발신번호를 조작한 것이니 안내받은 번호로 재발신하지 마세요.'),
  ResponseType('대출 빙자형',
      '"신용점수 하락", "즉시 상환"으로 압박해도 정식 금융사는 강제 이체를 요구하지 않습니다. 대출 관련 연락은 등록된 대표번호로 직접 확인하세요.'),
  ResponseType('납치·협박형',
      '가족을 빙자해 송금을 강요하면, 먼저 전화를 끊고 가족에게 직접 연락해 안전을 확인하세요. 당황하지 말고 112에 신고하세요.'),
];

class PreventionType {
  final String title;
  final String desc;
  final String tone; // danger | warning
  const PreventionType(this.title, this.desc, this.tone);
}

const List<PreventionType> kPreventionTypes = [
  PreventionType('수사기관 사칭형', '검찰·경찰 사칭, 안전계좌 이체 요구', 'danger'),
  PreventionType('대출사기형', '저금리 미끼, 수수료·보증금 선입금 유도', 'warning'),
  PreventionType('납치·협박형', '가족 위험으로 심리 압박, 즉시 송금 강요', 'danger'),
];

const String kThreeSecondRule = '끊는다 → 공식 번호로 확인한다 → 계좌·인증번호는 절대 말하지 않는다';
const String kFssReportNumber = '1332';

const Map<String, String> _patternBullet = {
  '수사기관/공공기관 사칭': '수사기관 사칭 표현',
  '범죄 연루 압박': '계좌 범죄 연루 언급',
  '금전 이체 유도': '금전 이체 유도 정황',
  '개인정보/인증 요구': '개인정보·인증번호 요구',
  '앱 설치/원격제어 유도': '앱 설치·원격제어 유도',
  '긴급성/비밀 유지 압박': '긴급성·비밀 유지 압박',
  '대출/신용 빙자': '저금리 대출·신용 빙자',
};

List<String> evidenceBullets(List<String> matched) {
  final b = matched.map((p) => _patternBullet[p] ?? p).toList();
  return b.isNotEmpty ? b : ['보이스피싱 의심 표현'];
}

String recommendedAction(String category) {
  if (category.contains('대출')) {
    return '통화를 종료하고, 대출 관련 연락은 금융사 공식 대표번호로 직접 확인하세요.';
  }
  if (category.contains('납치') || category.contains('협박')) {
    return '전화를 끊고 가족에게 직접 연락해 안전을 확인한 뒤, 112에 신고하세요.';
  }
  if (category.contains('수사기관') || category.contains('사칭')) {
    return '즉시 통화를 종료하고, 해당 기관의 공식 대표번호로 직접 확인하세요.';
  }
  return '통화를 종료하고 공식 대표번호로 직접 확인하세요.';
}
