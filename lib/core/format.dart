import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

extension Fmt on BuildContext {
  L10n get l => L10n.of(this);
  String get _loc => Localizations.localeOf(this).toLanguageTag();

  String n(num v) => NumberFormat.decimalPattern(_loc).format(v);
  String compact(num v) => v.abs() < 10000 ? n(v) : NumberFormat.compact(locale: _loc).format(v);
  String pct(double v) => NumberFormat.percentPattern(_loc).format(v);
  String rating(double v) => NumberFormat('0.0', _loc).format(v);
  String date(DateTime d) => DateFormat.yMMMd(_loc).format(d.toLocal());
  String dateTime(DateTime d) => DateFormat.yMMMd(_loc).add_Hm().format(d.toLocal());
  String time(DateTime d) => DateFormat.Hm(_loc).format(d.toLocal());

  /// Chart axis label for a server bucket ("2026-11-20", "2026-W47", "2026-11").
  String bucketLabel(String b, String bucket) {
    final d = DateTime.tryParse(b.length == 7 ? '$b-01' : b);
    if (d == null) return b.contains('W') ? b.substring(b.indexOf('W')) : b;
    return bucket == 'month' ? DateFormat.MMM(_loc).format(d) : DateFormat.MMMd(_loc).format(d);
  }

  String platformName(String p) => switch (p) {
        'ios' => l.platformIos,
        'macos' => l.platformMacos,
        'android' => l.platformAndroid,
        _ => p,
      };

  String storeName(String s) => s == 'googleplay' ? l.storeGooglePlay : l.storeAppStore;

  String periodName(int days) => switch (days) {
        7 => l.period7,
        30 => l.period30,
        90 => l.period90,
        _ => l.period365,
      };
}

/// Relative change, or null when the previous period had nothing to compare.
double? change(int now, int prev) => prev == 0 ? null : (now - prev) / prev;

String flag(String cc) {
  if (cc.length != 2) return '🌐';
  final a = cc.toUpperCase().codeUnits;
  return String.fromCharCodes([a[0] + 127397, a[1] + 127397]);
}

String countryName(BuildContext context, String cc) {
  // Small built-in list for the most common store countries; code otherwise.
  const en = {'US': 'United States', 'RU': 'Russia', 'CN': 'China', 'DE': 'Germany', 'GB': 'United Kingdom', 'PL': 'Poland', 'FR': 'France', 'JP': 'Japan', 'IN': 'India', 'BR': 'Brazil', 'CA': 'Canada', 'UA': 'Ukraine', 'BY': 'Belarus', 'KZ': 'Kazakhstan', 'TR': 'Türkiye', 'IT': 'Italy', 'ES': 'Spain', 'NL': 'Netherlands', 'KR': 'South Korea', 'AU': 'Australia'};
  const ru = {'US': 'США', 'RU': 'Россия', 'CN': 'Китай', 'DE': 'Германия', 'GB': 'Великобритания', 'PL': 'Польша', 'FR': 'Франция', 'JP': 'Япония', 'IN': 'Индия', 'BR': 'Бразилия', 'CA': 'Канада', 'UA': 'Украина', 'BY': 'Беларусь', 'KZ': 'Казахстан', 'TR': 'Турция', 'IT': 'Италия', 'ES': 'Испания', 'NL': 'Нидерланды', 'KR': 'Южная Корея', 'AU': 'Австралия'};
  final m = Localizations.localeOf(context).languageCode == 'ru' ? ru : en;
  return m[cc.toUpperCase()] ?? cc.toUpperCase();
}
