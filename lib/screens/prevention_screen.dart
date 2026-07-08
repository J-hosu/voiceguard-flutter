import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../data/info_content.dart';
import '../widgets/app_widgets.dart';

class PreventionScreen extends StatelessWidget {
  const PreventionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Scaffold(
      backgroundColor: c.primary,
      body: Column(children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton(
                  onPressed: () => context.canPop() ? context.pop() : context.go('/tabs'),
                  icon: const Icon(Icons.chevron_left, color: Colors.white),
                ),
                const Text('예방 정보', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              ]),
              const Padding(
                padding: EdgeInsets.only(left: 8, top: 4),
                child: Text('알아두면\n당하지 않습니다',
                    style: TextStyle(color: Colors.white, fontSize: 25, height: 1.3, fontWeight: FontWeight.w800)),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 9),
                child: Text('보이스피싱 3대 유형과 대응 요령',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: ListView(padding: const EdgeInsets.all(20), children: [
              ...kPreventionTypes.map((t) {
                final warn = t.tone == 'warning';
                final tc = warn ? c.warningText : c.danger;
                final tbg = warn ? c.warningFaint : c.dangerFaint;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    child: Row(children: [
                      IconCircle(icon: Icons.gpp_maybe, color: tc, bg: tbg, size: 42, radius: 12, iconSize: 21),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.title, style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(t.desc, style: TextStyle(color: c.textMuted, fontSize: 12)),
                        ]),
                      ),
                    ]),
                  ),
                );
              }),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: c.safeFaint, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.check_circle, size: 18, color: c.safeText),
                    const SizedBox(width: 7),
                    Text('3초 대응 원칙', style: TextStyle(color: c.safeText, fontSize: 15, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 7),
                  Text(kThreeSecondRule, style: TextStyle(color: c.safeText, fontSize: 12.5, height: 1.6, fontWeight: FontWeight.w500)),
                ]),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: '금융감독원 신고 $kFssReportNumber',
                icon: Icons.phone,
                minHeight: 54,
                onTap: () => launchUrl(Uri.parse('tel:$kFssReportNumber')),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
