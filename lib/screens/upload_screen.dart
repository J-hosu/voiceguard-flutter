import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../data/mock_results.dart';
import '../data/mock_scenarios.dart';
import '../state/providers.dart';
import '../widgets/app_widgets.dart';

class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});
  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  String? _fileName;
  int? _fileSize;
  int _progress = 0;
  bool _analyzing = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pick() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (res != null && res.files.isNotEmpty) {
      setState(() {
        _fileName = res.files.first.name;
        _fileSize = res.files.first.size;
        _progress = 0;
      });
    }
  }

  void _analyze() {
    setState(() {
      _analyzing = true;
      _progress = 0;
      _fileName ??= 'call_demo.wav';
      _fileSize ??= (4.2 * 1024 * 1024).round();
    });
    final id = DateTime.now().millisecondsSinceEpoch;
    _timer = Timer.periodic(const Duration(milliseconds: 180), (t) {
      setState(() => _progress += 8);
      if (_progress >= 100) {
        t.cancel();
        final base = buildResultFromScenario(scenarioLoan, id: id, daysAgo: 0, sourceOverride: 'file');
        ref.read(callsProvider.notifier).addResult(base);
        Future.delayed(const Duration(milliseconds: 250), () {
          if (mounted) context.pushReplacement('/result?id=$id');
        });
      }
    });
  }

  String _fmtSize(int? b) => b == null ? '' : '${(b / (1024 * 1024)).toStringAsFixed(1)}MB';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(children: [
              IconButton(
                onPressed: () => context.canPop() ? context.pop() : context.go('/tabs'),
                icon: Icon(Icons.chevron_left, color: c.text, size: 26),
              ),
              Text('음성 파일 분석', style: TextStyle(color: c.text, fontSize: 18, fontWeight: FontWeight.w800)),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 20), children: [
              Container(
                decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.all(30),
                child: Column(children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(18)),
                    child: const Icon(Icons.upload_file, size: 30, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text('여기로 파일을 올려주세요',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 7),
                  Text('MP3 · WAV · 3~5분 · 50MB 이하',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 18),
                  PrimaryButton(label: '파일 선택', variant: 'white', minHeight: 44, onTap: _pick),
                ]),
              ),
              const SizedBox(height: 18),
              if (_fileName != null) ...[
                Text(_analyzing ? '분석 중' : '선택한 파일',
                    style: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 11),
                AppCard(
                  child: Column(children: [
                    Row(children: [
                      IconCircle(icon: Icons.insert_drive_file_outlined, color: c.primary, bg: c.primaryFaint, size: 40, radius: 11, iconSize: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_fileName!, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: c.text, fontSize: 14.5, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(_fmtSize(_fileSize), style: TextStyle(color: c.textMuted, fontSize: 12)),
                        ]),
                      ),
                      Text('$_progress%', style: TextStyle(color: c.primary, fontSize: 16, fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 13),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _progress / 100,
                        minHeight: 7,
                        backgroundColor: c.cardAlt,
                        valueColor: AlwaysStoppedAnimation(c.primary),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 18),
              ],
              const InfoBanner(
                  text: '업로드 후 온디바이스 STT로 텍스트를 변환하고 위험도를 분석합니다. 30초~1분 정도 걸릴 수 있어요.'),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: PrimaryButton(
              label: _analyzing ? '분석 중...' : '분석 시작',
              minHeight: 56,
              loading: _analyzing,
              onTap: _analyze,
            ),
          ),
        ]),
      ),
    );
  }
}
