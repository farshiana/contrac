import 'l10n.dart';

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

DateTime todayDate() => dateOnly(DateTime.now());

String toIsoDate(DateTime value) {
  final date = dateOnly(value);
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime? parseIsoDate(String value) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

DateTime addDays(DateTime value, int days) {
  final date = dateOnly(value);
  return DateTime(date.year, date.month, date.day + days);
}

String formatDayHeader(DateTime day, {DateTime? today}) {
  final date = dateOnly(day);
  final now = dateOnly(today ?? DateTime.now());
  final label = '${L.weekdays[date.weekday - 1]} ${date.day} ${L.months[date.month - 1]}';
  if (date == now) return '${L.todayPrefix}$label';
  if (date == addDays(now, -1)) return '${L.yesterdayPrefix}$label';
  final year = date.year == now.year ? '' : ' ${date.year}';
  return '$label$year';
}

String formatTime(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

String formatDateShort(DateTime value) {
  final date = dateOnly(value);
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

/// Compact "26/11/26" for tight dialog buttons.
String formatDateCompact(DateTime value) {
  final date = dateOnly(value);
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${(date.year % 100).toString().padLeft(2, '0')}';
}

String formatDateTime(DateTime value) => '${formatDateShort(value)} ${formatTime(value)}';

/// "45 s", "2 min", "2 min 05 s", "7 h 33", "2 j 3 h" (units from [L])
String formatDurationSec(int seconds) {
  if (seconds < 60) return '$seconds ${L.secUnit}';
  if (seconds < 3600) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    if (rest == 0) return '$minutes ${L.minUnit}';
    return '$minutes ${L.minUnit} ${rest.toString().padLeft(2, '0')} ${L.secUnit}';
  }
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  if (hours < 24) {
    if (minutes == 0) return '$hours ${L.hourUnit}';
    return '$hours ${L.hourUnit} ${minutes.toString().padLeft(2, '0')}';
  }
  final days = hours ~/ 24;
  final restHours = hours % 24;
  if (restHours == 0) return '$days ${L.dayUnit}';
  return '$days ${L.dayUnit} $restHours ${L.hourUnit}';
}

/// Compact list for the summary: "6, 6 min" when all gaps are minutes,
/// otherwise full forms "5 min, 7 h 33".
String formatIntervalList(List<int> gaps) {
  if (gaps.isEmpty) return '—';
  if (gaps.every((g) => g >= 60 && g < 3600)) {
    return '${gaps.map((g) => (g / 60).round()).join(', ')} ${L.minUnit}';
  }
  return gaps.map(formatIntervalSec).join(', ');
}

/// Intervals are rounded to the nearest minute: "45 s", "5 min", "7 h 33", "2 j 3 h".
String formatIntervalSec(int seconds) {
  if (seconds < 60) return '$seconds ${L.secUnit}';
  final totalMinutes = (seconds / 60).round();
  if (totalMinutes < 60) return '$totalMinutes ${L.minUnit}';
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours < 24) {
    if (minutes == 0) return '$hours ${L.hourUnit}';
    return '$hours ${L.hourUnit} ${minutes.toString().padLeft(2, '0')}';
  }
  final days = hours ~/ 24;
  final restHours = hours % 24;
  if (restHours == 0) return '$days ${L.dayUnit}';
  return '$days ${L.dayUnit} $restHours ${L.hourUnit}';
}
