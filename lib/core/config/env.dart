/// 앱 환경 설정 (RN env.ts 대응).
/// 기본은 완전 목모드: 백엔드/실기기 STT 없이 앱만으로 동작.
class Env {
  /// true면 앱 내부 목 분석기 사용(백엔드 불필요, 기본)
  static const bool useMockWs = true;

  /// true면 스크립트 시나리오 재생(기본). 실제 실시간 STT를 쓰려면 false + 실기기.
  static const bool useMockStt = true;

  static const String baseUrlHttp = 'http://127.0.0.1:8000';
  static const String baseUrlWs = 'ws://127.0.0.1:8000';
  static const int deviceId = 1;
}
