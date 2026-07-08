import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/utils/risk_level.dart';
import '../data/info_content.dart';
import '../widgets/app_widgets.dart';

const _red = Color(0xFFE11D2A);

class WarningScreen extends StatelessWidget {
  final double score;
  final List<String> patterns;
  final String category;
  const WarningScreen({super.key, required this.score, required this.patterns, required this.category});

  @override
  Widget build(BuildContext context) {
    final bullets = evidenceBullets(patterns).take(4).toList();
    final advice = recommendedAction(category);

    void close() => context.canPop() ? context.pop() : context.go('/tabs');

    return Scaffold(
      backgroundColor: _red,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(children: [
                  const SizedBox(height: 20),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
                    child: const Icon(Icons.warning_amber_rounded, size: 48, color: Colors.white),
                  ),
                  const SizedBox(height: 22),
                  const Text('보이스피싱\n위험 감지!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 31, height: 1.28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.24), borderRadius: BorderRadius.circular(22)),
                    child: Text('위험도 ${toPercent(score)}% · 강한 경고',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('탐지 근거', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 13),
                      ...bullets.map((b) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(children: [
                              const Icon(Icons.check_circle, size: 18, color: Colors.white),
                              const SizedBox(width: 9),
                              Expanded(child: Text(b, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600))),
                            ]),
                          )),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.volume_up_outlined, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(child: Text(advice, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5, fontWeight: FontWeight.w600))),
                  ]),
                ]),
              ),
            ),
            PrimaryButton(
              label: '대처 방법',
              variant: 'white',
              textColor: _red,
              minHeight: 54,
              onTap: () {
                close();
                Future.delayed(const Duration(milliseconds: 60), () => context.push('/prevention'));
              },
            ),
            const SizedBox(height: 11),
            PrimaryButton(
              label: '계속 지켜보기 (닫기)',
              variant: 'outlined',
              color: Colors.white,
              textColor: Colors.white,
              minHeight: 52,
              onTap: close,
            ),
            const SizedBox(height: 6),
          ]),
        ),
      ),
    );
  }
}
