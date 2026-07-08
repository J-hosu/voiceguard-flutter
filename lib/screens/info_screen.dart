import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../data/info_content.dart';
import '../widgets/app_widgets.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SafeArea(
      bottom: false,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('정보', style: TextStyle(color: c.text, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text('보이스피싱 대응 방법을 확인하세요', style: TextStyle(color: c.textMuted, fontSize: 13)),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
            // 지금 의심 통화 중이라면
            Container(
              decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.all(17),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.verified_user, color: Colors.white, size: 18),
                  SizedBox(width: 7),
                  Text('지금 의심 통화 중이라면',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 13),
                ...List.generate(kUrgentSteps.length, (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25), shape: BoxShape.circle),
                          child: Text('${i + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(kUrgentSteps[i],
                              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5, fontWeight: FontWeight.w600)),
                        ),
                      ]),
                    )),
              ]),
            ),
            const SizedBox(height: 16),
            Text('유형별 대응 방법', style: TextStyle(color: c.text, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...kTypeResponses.map((t) {
              final loan = t.title.contains('대출');
              final tc = loan ? c.warningText : c.danger;
              final tbg = loan ? c.warningFaint : c.dangerFaint;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      IconCircle(icon: Icons.gpp_maybe, color: tc, bg: tbg, size: 34, radius: 9, iconSize: 18),
                      const SizedBox(width: 10),
                      Text(t.title, style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 9),
                    Text(t.body, style: TextStyle(color: c.textSecondary, fontSize: 12.5, height: 1.6)),
                  ]),
                ),
              );
            }),
            AppCard(
              onTap: () => context.push('/prevention'),
              child: Row(children: [
                IconCircle(icon: Icons.verified_user, color: c.primary, bg: c.primaryFaint, size: 40, radius: 12, iconSize: 20),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('보이스피싱 예방 정보', style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('3대 유형과 3초 대응 원칙 알아보기', style: TextStyle(color: c.textMuted, fontSize: 12.5)),
                  ]),
                ),
                Icon(Icons.chevron_right, color: c.textMuted),
              ]),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: '금융감독원 신고 $kFssReportNumber',
              icon: Icons.phone,
              minHeight: 54,
              onTap: () => launchUrl(Uri.parse('tel:$kFssReportNumber')),
            ),
          ]),
        ),
      ]),
    );
  }
}
