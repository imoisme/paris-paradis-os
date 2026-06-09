import 'package:intl/intl.dart';

final _int = NumberFormat.decimalPattern('en');

String fmtInt(num v) => _int.format(v.round());
String fmtAED(num v) => 'AED ${_int.format(v.round())}';
String fmtAEDk(num v) {
  if (v >= 1000000) return 'AED ${(v / 1000000).toStringAsFixed(2)}M';
  if (v >= 1000) return 'AED ${(v / 1000).toStringAsFixed(0)}k';
  return 'AED ${v.round()}';
}

String fmtM(num v) => '${(v / 1000000).toStringAsFixed(2)}M';
String fmtPct(double v, {int dp = 0}) => '${(v * 100).toStringAsFixed(dp)}%';

String fmtClock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = d.inSeconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

String fmtMinSec(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

String fmtSigned(int sec) {
  final sign = sec > 0 ? '+' : (sec < 0 ? '−' : '');
  final a = sec.abs();
  return '$sign${a ~/ 60}:${(a % 60).toString().padLeft(2, '0')}';
}
