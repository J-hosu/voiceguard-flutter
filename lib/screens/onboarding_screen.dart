import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../state/providers.dart';
import '../widgets/app_widgets.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool mic = true;
  bool noti = true;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.primary,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 30),
              child: Column(children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.verified_user, size: 36, color: Colors.white),
                ),
                const SizedBox(height: 16),
                const Text('VoiceGuard AI',
                    style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                Text('통화 속 보이스피싱을 실시간으로\n탐지하고 경고하는 보안 도우미',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92), fontSize: 13.5, height: 1.55, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              padding: const EdgeInsets.all(22),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('시작하려면 아래 권한이 필요해요',
                    style: TextStyle(color: c.textSecondary, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _permRow(c, Icons.mic, c.primary, c.primaryFaint, '마이크 권한', '통화 음성을 분석합니다', mic,
                    (v) => setState(() => mic = v)),
                const SizedBox(height: 12),
                _permRow(c, Icons.notifications_none, c.warningText, c.warningFaint, '알림 권한',
                    '위험 감지 시 즉시 경고합니다', noti, (v) => setState(() => noti = v)),
                const SizedBox(height: 16),
                const InfoBanner(
                    icon: Icons.lock_outline,
                    text: '음성은 분석 목적으로만 사용되며 기기와 서버에 안전하게 처리됩니다.'),
                const Spacer(),
                PrimaryButton(
                  label: '권한 허용하고 시작하기',
                  minHeight: 56,
                  onTap: () {
                    ref.read(appProvider.notifier).complete();
                    context.go('/tabs');
                  },
                ),
                const SizedBox(height: 8),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _permRow(AppColors c, IconData icon, Color ic, Color ibg, String title, String desc,
      bool value, ValueChanged<bool> onChanged) {
    return Container(
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(15),
      child: Row(children: [
        IconCircle(icon: icon, color: ic, bg: ibg, size: 42, radius: 12, iconSize: 21),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(desc, style: TextStyle(color: c.textMuted, fontSize: 12.5)),
          ]),
        ),
        Switch(value: value, onChanged: onChanged),
      ]),
    );
  }
}
