import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../core/config/env.dart';
import 'mock_scenarios.dart';

/// 온디바이스 STT 추상화 (RN sttService.ts 대응).
/// 기본 목(시나리오 재생). 실기기 실시간 인식은 speech_to_text(useMockStt=false).
class RecognizedTurn {
  final String role;
  final String content;
  final bool isMine;
  final int atSec;
  RecognizedTurn(this.role, this.content, this.isMine, this.atSec);
}

abstract class SttService {
  void start();
  void stop();
  set onTurn(void Function(RecognizedTurn) cb);
  set onEnd(void Function() cb);
  set onError(void Function(String) cb);
}

class MockSttService implements SttService {
  final Scenario scenario;
  final double speed;
  MockSttService(this.scenario, {this.speed = 1});

  final List<Timer> _timers = [];
  void Function(RecognizedTurn)? _onTurn;
  void Function()? _onEnd;
  bool _stopped = false;

  @override
  set onTurn(void Function(RecognizedTurn) cb) => _onTurn = cb;
  @override
  set onEnd(void Function() cb) => _onEnd = cb;
  @override
  set onError(void Function(String) cb) {}

  @override
  void start() {
    _stopped = false;
    for (final t in scenario.turns) {
      _timers.add(Timer(Duration(milliseconds: (t.atSec * 1000 / speed).round()), () {
        if (_stopped) return;
        _onTurn?.call(RecognizedTurn(t.role, t.content, t.isMine, t.atSec));
      }));
    }
    final last = scenario.turns.isNotEmpty ? scenario.turns.last.atSec : 0;
    _timers.add(Timer(Duration(milliseconds: ((last + 4) * 1000 / speed).round()), () {
      if (!_stopped) _onEnd?.call();
    }));
  }

  @override
  void stop() {
    _stopped = true;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }
}

class RealSttService implements SttService {
  final _speech = stt.SpeechToText();
  void Function(RecognizedTurn)? _onTurn;
  void Function()? _onEnd;
  void Function(String)? _onError;
  bool _stopped = false;
  int _startedMs = 0;

  @override
  set onTurn(void Function(RecognizedTurn) cb) => _onTurn = cb;
  @override
  set onEnd(void Function() cb) => _onEnd = cb;
  @override
  set onError(void Function(String) cb) => _onError = cb;

  @override
  void start() async {
    _stopped = false;
    _startedMs = DateTime.now().millisecondsSinceEpoch;
    final ok = await _speech.initialize(
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') {
          if (!_stopped) _listen(); // 침묵 자동종료 → 재시작
        }
      },
      onError: (e) {
        if (e.errorMsg != 'error_no_match' && e.errorMsg != 'error_speech_timeout') {
          _onError?.call(e.errorMsg);
        }
        if (!_stopped) _listen();
      },
    );
    if (!ok) {
      _onError?.call('음성 인식을 사용할 수 없습니다. (권한/기기 확인)');
      return;
    }
    _listen();
  }

  void _listen() {
    _speech.listen(
      listenOptions: stt.SpeechListenOptions(partialResults: true, localeId: 'ko_KR'),
      onResult: (r) {
        if (r.finalResult && r.recognizedWords.trim().isNotEmpty) {
          final atSec = ((DateTime.now().millisecondsSinceEpoch - _startedMs) / 1000).round();
          _onTurn?.call(RecognizedTurn('speaker_a', r.recognizedWords.trim(), false, atSec));
        }
      },
    );
  }

  @override
  void stop() {
    _stopped = true;
    _speech.stop();
  }
}

SttService createSttService(Scenario scenario, {double speed = 1}) {
  if (Env.useMockStt) return MockSttService(scenario, speed: speed);
  return RealSttService();
}
