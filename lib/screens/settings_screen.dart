import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/risk_level.dart';
import '../state/providers.dart';
import '../widgets/app_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(children: [
          _header(context, '설정'),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(20), children: [
              _sectionTitle(c, '경고 임계값 (강한 경고 트리거)'),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('전면 경고를 띄울 위험도', style: TextStyle(color: c.text, fontSize: 14)),
                    Text('${toPercent(s.dangerThreshold)}%',
                        style: TextStyle(color: c.danger, fontSize: 18, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 12),
                  _segmented<double>(
                    context,
                    const [0.7, 0.75, 0.8, 0.85],
                    s.dangerThreshold,
                    (v) => notifier.setDangerThreshold(v),
                    (v) => '${toPercent(v)}%',
                  ),
                  const SizedBox(height: 10),
                  Text('시연 시 조정용. 이 값 이상이면 전면 경고 모달이 자동으로 뜹니다. 주의(노랑) 기준은 70%로 고정입니다.',
                      style: TextStyle(color: c.textMuted, fontSize: 12, height: 1.4)),
                ]),
              ),
              const SizedBox(height: 22),
              _sectionTitle(c, '화면'),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('테마', style: TextStyle(color: c.text, fontSize: 14)),
                  const SizedBox(height: 10),
                  _segmented<ThemeMode>(
                    context,
                    const [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
                    s.themeMode,
                    (v) => notifier.setThemeMode(v),
                    (v) => v == ThemeMode.system ? '시스템' : (v == ThemeMode.light ? '라이트' : '다크'),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: c.border, height: 1),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('큰 글씨 모드', style: TextStyle(color: c.text, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text('글자 크기를 1.2배로 키웁니다', style: TextStyle(color: c.textMuted, fontSize: 12)),
                      ]),
                    ),
                    Switch(value: s.largeText, onChanged: notifier.setLargeText),
                  ]),
                ]),
              ),
              const SizedBox(height: 22),
              _sectionTitle(c, '정보'),
              AppCard(
                child: Column(children: [
                  _infoRow(c, '앱 버전', '1.0.0 (MVP)'),
                  const SizedBox(height: 14),
                  Divider(color: c.border, height: 1),
                  const SizedBox(height: 14),
                  _infoRow(c, '개인정보 처리방침', '기기 내 처리'),
                ]),
              ),
              const SizedBox(height: 22),
              GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('히스토리 초기화'),
                    content: const Text('저장한 통화 기록을 모두 삭제할까요? (목데이터는 유지)'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
                      TextButton(
                        onPressed: () {
                          ref.read(callsProvider.notifier).clearSaved();
                          Navigator.pop(ctx);
                        },
                        child: const Text('삭제'),
                      ),
                    ],
                  ),
                ),
                child: Text('저장한 히스토리 초기화',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.danger, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _header(BuildContext context, String title) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(children: [
        IconButton(
          onPressed: () => context.canPop() ? context.pop() : context.go('/tabs'),
          icon: Icon(Icons.chevron_left, color: c.text, size: 26),
        ),
        Text(title, style: TextStyle(color: c.text, fontSize: 18, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _sectionTitle(AppColors c, String t) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(t, style: TextStyle(color: c.textSecondary, fontSize: 13, fontWeight: FontWeight.w700)),
      );

  Widget _infoRow(AppColors c, String l, String r) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: TextStyle(color: c.text, fontSize: 14)),
          Text(r, style: TextStyle(color: c.textMuted, fontSize: 14)),
        ],
      );

  Widget _segmented<T>(BuildContext context, List<T> options, T value, ValueChanged<T> onChange,
      String Function(T) format) {
    final c = context.c;
    return Row(
      children: [
        for (final opt in options) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChange(opt),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: opt == value ? c.primary : c.cardAlt,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(format(opt),
                    style: TextStyle(
                      color: opt == value ? Colors.white : c.textSecondary,
                      fontSize: 13.5,
                      fontWeight: opt == value ? FontWeight.w700 : FontWeight.w600,
                    )),
              ),
            ),
          ),
          if (opt != options.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}
