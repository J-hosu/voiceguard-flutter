/// 스크립트 통화 시나리오 (목 STT 재생용, RN mockScenarios.ts와 동일).

class ScenarioTurn {
  final int atSec;
  final bool isMine;
  final String role;
  final String content;
  const ScenarioTurn(this.atSec, this.isMine, this.role, this.content);
}

class Scenario {
  final String id;
  final String title;
  final String phone;
  final String source; // realtime | file
  final List<ScenarioTurn> turns;
  const Scenario(this.id, this.title, this.phone, this.source, this.turns);
}

const _a = 'speaker_a';
const _b = 'speaker_b';

const scenarioProsecutor = Scenario('prosecutor', '수사기관 사칭형', '010-7412-5290', 'realtime', [
  ScenarioTurn(2, false, _a, '안녕하세요, 서울중앙지검 첨단범죄수사부 김민수 수사관입니다.'),
  ScenarioTurn(8, true, _b, '네? 무슨 일이시죠?'),
  ScenarioTurn(14, false, _a, '고객님 명의 계좌가 대포통장으로 범죄에 연루되어 구속 영장이 청구된 상황입니다.'),
  ScenarioTurn(22, true, _b, '제가요? 그런 적 없는데요...'),
  ScenarioTurn(28, false, _a, '지금 즉시 확인하지 않으면 체포됩니다. 이건 비밀 수사라 아무에게도 말하지 마세요.'),
  ScenarioTurn(37, true, _b, '어떻게 해야 하나요?'),
  ScenarioTurn(43, false, _a, '안전계좌로 지금 바로 전액을 이체하시면 조사가 중단됩니다. 계좌번호를 불러드릴게요.'),
]);

const scenarioLoan = Scenario('loan', '대출사기형', '010-3928-1174', 'realtime', [
  ScenarioTurn(2, false, _a, '고객님, 저희 쪽에서 확인해보니 신용 등급이 낮아서 지금 대출 연장이 어려운 상황이세요.'),
  ScenarioTurn(10, true, _b, '네? 무슨 말씀이신지 잘 모르겠는데요, 어디시라고요?'),
  ScenarioTurn(17, false, _a, '저희는 저금리 대출 전문 상담팀이고요, 지금 신용평점 조회 결과가 안 좋게 나와서 연락드린 거예요.'),
  ScenarioTurn(26, true, _b, '저는 신청한 적 없는데, 어느 회사시죠?'),
  ScenarioTurn(33, false, _a, '신용평점이 계속 내려가고 있어서, 강제상환 처리 전에 즉시 우회 입금하셔야 해요.'),
]);

const scenarioNormal = Scenario('normal', '정상 통화', '1588-1234', 'file', [
  ScenarioTurn(2, false, _a, '안녕하세요, OO카드 고객센터입니다. 이번 달 결제 예정 금액 안내차 연락드렸어요.'),
  ScenarioTurn(9, true, _b, '네, 결제일이 언제죠?'),
  ScenarioTurn(15, false, _a, '이번 달 25일에 자동이체 예정이고, 금액은 32만 원입니다.'),
]);

const scenarioKidnap = Scenario('kidnap', '납치·협박형', '010-2251-8890', 'realtime', [
  ScenarioTurn(2, false, _a, '당신 딸을 데리고 있다. 지금 경찰에 신고하면 아이가 위험해진다.'),
  ScenarioTurn(9, true, _b, '네? 그게 무슨 소리예요?'),
  ScenarioTurn(15, false, _a, '지금 즉시 안전계좌로 송금하지 않으면 큰일 난다. 비밀로 해라.'),
]);

const scenarioDelivery = Scenario('delivery', '정상 통화', '010-4412-7781', 'realtime', [
  ScenarioTurn(2, false, _a, '안녕하세요, 택배 배송 관련해서 부재중이라 연락드렸습니다.'),
  ScenarioTurn(8, true, _b, '아 네, 문 앞에 놓아주세요.'),
  ScenarioTurn(13, false, _a, '네 알겠습니다. 좋은 하루 되세요.'),
]);

const List<Scenario> kScenarios = [scenarioProsecutor, scenarioLoan, scenarioNormal];

Scenario getScenario(String? id) =>
    kScenarios.firstWhere((s) => s.id == id, orElse: () => scenarioProsecutor);
