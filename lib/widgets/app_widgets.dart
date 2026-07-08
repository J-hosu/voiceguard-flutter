import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/risk_level.dart';

/// 흰 카드 (라운드+그림자, 좌측 색 스트라이프 옵션)
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? stripeColor;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.stripeColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: stripeColor != null
            ? Border(left: BorderSide(color: stripeColor!, width: 5))
            : null,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return InkWell(borderRadius: BorderRadius.circular(16), onTap: onTap, child: card);
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final String variant; // filled | outlined | white
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final double minHeight;
  final bool loading;
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.variant = 'filled',
    this.color,
    this.textColor,
    this.icon,
    this.minHeight = 52,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final primary = color ?? c.primary;
    Color bg = primary, fg = textColor ?? Colors.white;
    Border? border;
    if (variant == 'outlined') {
      bg = Colors.transparent;
      fg = textColor ?? primary;
      border = Border.all(color: primary, width: 1.5);
    } else if (variant == 'white') {
      bg = Colors.white;
      fg = textColor ?? primary;
    }
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: border?.top ?? BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: loading ? null : onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: loading
              ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 9)],
                    Text(label, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                  ],
                ),
        ),
      ),
    );
  }
}

class IconCircle extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final double size;
  final double? radius;
  final double? iconSize;
  const IconCircle({
    super.key,
    required this.icon,
    required this.color,
    required this.bg,
    this.size = 44,
    this.radius,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(radius ?? size * 0.28)),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: iconSize ?? size * 0.5),
    );
  }
}

/// 위험 등급 배지 (색+아이콘+텍스트)
class RiskBadge extends StatelessWidget {
  final RiskLevel level;
  final bool solid;
  const RiskBadge({super.key, required this.level, this.solid = false});

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final main = riskColor(level, c);
    final bg = solid ? main : riskColorFaint(level, c);
    final fg = solid ? Colors.white : riskColorText(level, c);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(riskIcon(level), size: 15, color: fg),
        const SizedBox(width: 5),
        Text(riskLabel(level), style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

class KeywordChip extends StatelessWidget {
  final String text;
  const KeywordChip({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(color: c.primaryFaint, borderRadius: BorderRadius.circular(22)),
      child: Text(text, style: TextStyle(color: c.primary, fontSize: 14, fontWeight: FontWeight.w600)),
    );
  }
}

class InfoBanner extends StatelessWidget {
  final String text;
  final IconData icon;
  const InfoBanner({super.key, required this.text, this.icon = Icons.info_outline});
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: c.primaryFaint, borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 16, color: c.primary),
        const SizedBox(width: 9),
        Expanded(child: Text(text, style: TextStyle(color: c.primary, fontSize: 12.5, height: 1.45))),
      ]),
    );
  }
}

/// 원형 위험도 게이지
class RiskGauge extends StatelessWidget {
  final double score;
  final double size;
  final Color color;
  final Color? textColor;
  final Color trackColor;
  final bool showPercent;
  const RiskGauge({
    super.key,
    required this.score,
    required this.color,
    this.size = 120,
    this.textColor,
    this.trackColor = const Color(0x24FFFFFF),
    this.showPercent = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(size: Size(size, size), painter: _GaugePainter(score, color, trackColor)),
        Text(
          '${toPercent(score)}${showPercent ? '%' : ''}',
          style: TextStyle(
            color: textColor ?? color,
            fontSize: size * 0.3,
            fontWeight: FontWeight.w800,
          ),
        ),
      ]),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double score;
  final Color color;
  final Color trackColor;
  _GaugePainter(this.score, this.color, this.trackColor);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.max(4.0, size.width * 0.1);
    final r = (size.width - stroke) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final prog = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r, track);
    final sweep = 2 * math.pi * score.clamp(0, 1);
    canvas.drawArc(Rect.fromCircle(center: center, radius: r), -math.pi / 2, sweep, false, prog);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.score != score || old.color != color;
}

/// 키워드 하이라이트 텍스트
Widget highlightedText(
  String text,
  List<String> keywords, {
  required Color baseColor,
  required Color highlightColor,
  Color? highlightBg,
  double fontSize = 13.5,
  double height = 1.5,
  FontWeight highlightWeight = FontWeight.w700,
}) {
  final valid = keywords.where((k) => k.isNotEmpty).toList()..sort((a, b) => b.length - a.length);
  if (valid.isEmpty) {
    return Text(text, style: TextStyle(color: baseColor, fontSize: fontSize, height: height));
  }
  final escaped = valid.map(RegExp.escape).join('|');
  final re = RegExp('($escaped)');
  final spans = <TextSpan>[];
  int last = 0;
  for (final m in re.allMatches(text)) {
    if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
    spans.add(TextSpan(
      text: m.group(0),
      style: TextStyle(color: highlightColor, backgroundColor: highlightBg, fontWeight: highlightWeight),
    ));
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  return Text.rich(
    TextSpan(style: TextStyle(color: baseColor, fontSize: fontSize, height: height), children: spans),
  );
}
