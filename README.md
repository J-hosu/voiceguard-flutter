# VoiceGuard AI — Flutter 버전

통화 속 **보이스피싱을 실시간으로 탐지·설명·경고**하는 안드로이드 앱의 **Flutter 구현본**.

> 이 저장소는 React Native/Expo 버전(`voiceguard-frontend`)의 **대체(fallback) 구현**입니다.
> 디자인·화면 흐름·목데이터 파이프라인을 최대한 동일하게 Flutter로 옮겼습니다.
> 백엔드(FastAPI)는 별도이며 **수정하지 않습니다.**

## 기술 스택

| 영역 | 스펙 |
| --- | --- |
| 프레임워크 | Flutter 3.44 / Dart 3.12 (Material 3) |
| 상태관리 | flutter_riverpod |
| 라우팅 | go_router |
| 로컬 저장 | shared_preferences |
| 파일 선택 | file_picker |
| 실시간 STT | speech_to_text (폰 내장 음성인식, 실기기) |
| 전화 신고 | url_launcher (tel:1332) |

## 실행 (목데이터, 백엔드 불필요)

```bash
flutter pub get
flutter run            # 실기기/에뮬레이터
# 또는 빠른 UI 확인:
flutter run -d chrome  # 웹
```

기본값(`lib/core/config/env.dart`)이 **완전 목모드**(useMockWs/useMockStt=true)라 백엔드·실기기 STT 없이 모든 화면이 동작합니다. 실시간 감지는 스크립트 시나리오가 재생되며 위험도가 정상→주의→위험으로 상승하고, 임계값에서 전면 경고가 뜹니다.

## APK 빌드 (폰 사이드로딩)

Android SDK가 필요합니다(Android Studio 설치 시 자동 구성).

```bash
flutter doctor            # Android toolchain 확인
flutter build apk --release
# 산출물: build/app/outputs/flutter-apk/app-release.apk
```

APK를 폰으로 옮겨 설치("출처를 알 수 없는 앱" 허용).

## 실제 온디바이스 STT

- **실시간(기능2)**: `useMockStt=false`(env.dart) + 실기기에서 `speech_to_text`가 폰 내장 음성인식으로 동작. 모델 준비 불필요.
- **파일(기능1)**: 현재는 목(전사본 재생)으로 처리. 온디바이스 Whisper(whisper_ggml 등)로 확장 가능.
- 실제 통신사 통화 오디오 가로채기는 Android 정책상 불가 → 스피커폰+마이크 데모.

## 폴더 구조

```text
lib/
  main.dart                 # 앱 진입 (ProviderScope + MaterialApp.router)
  core/
    router.dart             # go_router (온보딩 게이트 포함)
    theme/                  # app_colors, app_theme (RN colors.ts와 동일)
    utils/                  # risk_level, format, keywords
    config/env.dart
  data/
    models.dart             # CallResult, TranscriptTurn ...
    analyzer.dart           # 백엔드 rag_detector 규칙 이식
    mock_scenarios.dart, mock_results.dart, info_content.dart
    stt_service.dart        # 목/실제 STT
    call_session.dart       # STT→분석 오케스트레이션
    storage.dart
  state/providers.dart      # riverpod (settings/calls/app/tabIndex)
  widgets/                  # AppCard, RiskGauge, RiskBadge, CallCard ...
  screens/                  # 온보딩/홈/히스토리/정보/업로드/실시간/경고/결과/예방/설정
```

## 화면 (RN 버전과 동일)

온보딩 · 홈 · 음성 파일 분석 · 실시간 통화 감지(통화/대화 뷰) · 전면 위험 경고 · 분석 결과(요약/대화/근거) · 히스토리 · 정보(대응) · 예방 정보 · 설정(임계값/테마/큰글씨).
