String _pad(int n) => n < 10 ? '0$n' : '$n';

/// ISO → "오늘 14:20" / "어제 09:12" / "4월 17일"
String formatRelativeDate(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  final now = DateTime.now();
  final startOf = (DateTime x) => DateTime(x.year, x.month, x.day);
  final dayDiff = startOf(now).difference(startOf(d)).inDays;
  final hm = '${_pad(d.hour)}:${_pad(d.minute)}';
  if (dayDiff == 0) return '오늘 $hm';
  if (dayDiff == 1) return '어제 $hm';
  if (d.year == now.year) return '${d.month}월 ${d.day}일';
  return '${d.year}. ${d.month}. ${d.day}';
}

String formatShortDate(String? iso) {
  if (iso == null) return '';
  final d = DateTime.tryParse(iso);
  if (d == null) return '';
  return '${d.year.toString().substring(2)}.${_pad(d.month)}.${_pad(d.day)}';
}

/// 초 → "01:12"
String formatDuration(int totalSeconds) {
  final s = totalSeconds < 0 ? 0 : totalSeconds;
  return '${_pad(s ~/ 60)}:${_pad(s % 60)}';
}

String formatPhone(String? raw) {
  if (raw == null || raw.isEmpty) return '알 수 없음';
  final d = raw.replaceAll(RegExp(r'\D'), '');
  if (d.length == 11) return '${d.substring(0, 3)}-${d.substring(3, 7)}-${d.substring(7)}';
  if (d.length == 10) return '${d.substring(0, 3)}-${d.substring(3, 6)}-${d.substring(6)}';
  return raw;
}
