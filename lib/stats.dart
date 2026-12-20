import 'dates.dart';
import 'journal.dart';
import 'l10n.dart';

/// Arithmetic only — no interpretation, no thresholds, no advice.
class WindowStats {
  const WindowStats({
    required this.count,
    required this.avgDurationSec,
    required this.avgIntervalSec,
  });

  final int count;
  final double? avgDurationSec;
  final double? avgIntervalSec;
}

/// Start-to-start gaps in seconds, oldest first. [asc] must be sorted by start.
List<int> gapsSec(List<Contraction> asc) {
  final out = <int>[];
  for (var i = 1; i < asc.length; i++) {
    out.add(((asc[i].startMs - asc[i - 1].startMs) / 1000).round());
  }
  return out;
}

/// Contractions that started inside [window] before [now]. The average interval
/// is start-to-start and only counts gaps where both contractions fall inside
/// the window (otherwise a single in-window contraction would report a
/// misleading multi-hour "average").
WindowStats statsInWindow(List<Contraction> asc, DateTime now, Duration window) {
  final fromMs = now.subtract(window).millisecondsSinceEpoch;
  final nowMs = now.millisecondsSinceEpoch;
  var count = 0;
  var durationSum = 0;
  var gapSum = 0;
  var gapCount = 0;
  for (var i = 0; i < asc.length; i++) {
    final c = asc[i];
    if (c.startMs > nowMs) break;
    if (c.startMs >= fromMs) {
      count++;
      durationSum += c.durationSec;
      if (i > 0 && asc[i - 1].startMs >= fromMs) {
        final diff = c.startMs - asc[i - 1].startMs;
        if (diff > 0) {
          gapSum += (diff / 1000).round();
          gapCount++;
        }
      }
    }
  }
  return WindowStats(
    count: count,
    avgDurationSec: count == 0 ? null : durationSum / count,
    avgIntervalSec: gapCount == 0 ? null : gapSum / gapCount,
  );
}

int countInWindow(List<Contraction> asc, DateTime now, Duration window) =>
    statsInWindow(asc, now, window).count;

/// The [n] most recent start-to-start gaps where both contractions fall inside
/// [window] before [now], oldest first.
List<int> lastGapsInWindow(List<Contraction> asc, DateTime now, Duration window, int n) {
  final fromMs = now.subtract(window).millisecondsSinceEpoch;
  final nowMs = now.millisecondsSinceEpoch;
  final gaps = <int>[];
  for (var i = 1; i < asc.length; i++) {
    final prev = asc[i - 1];
    final c = asc[i];
    if (c.startMs > nowMs) break;
    if (c.startMs >= fromMs && prev.startMs >= fromMs) {
      final diff = c.startMs - prev.startMs;
      if (diff > 0) gaps.add((diff / 1000).round());
    }
  }
  if (gaps.length <= n) return gaps;
  return gaps.sublist(gaps.length - n);
}

String _isoLocal(DateTime value) =>
    '${toIsoDate(value)}T${formatTime(value)}:${value.second.toString().padLeft(2, '0')}';

/// CSV export: start, end, duration, interval since previous, sensation.
/// Header and sensation labels follow the app language.
String buildCsv(List<Contraction> asc) {
  final lines = <String>[
    L.en
        ? 'start,end,duration_s,interval_s,sensation'
        : 'debut,fin,duree_s,intervalle_s,sensation',
  ];
  for (var i = 0; i < asc.length; i++) {
    final c = asc[i];
    final rawGap = i == 0 ? 0 : c.startMs - asc[i - 1].startMs;
    final gap = rawGap <= 0 ? '' : (rawGap / 1000).round().toString();
    lines.add([
      _isoLocal(c.start),
      _isoLocal(c.end),
      c.durationSec.toString(),
      gap,
      L.sensationLabel(c.sensation.name),
    ].join(','));
  }
  return lines.join('\n');
}

String _avgDurationText(double? seconds) {
  if (seconds == null) return '—';
  return formatDurationSec(seconds.round());
}

String _avgIntervalText(double? seconds) {
  if (seconds == null) return '—';
  return formatIntervalSec(seconds.round());
}

/// Human-readable summary only, e.g. for sharing with a midwife.
String buildTextSummary(List<Contraction> asc, DateTime now) {
  final hour = statsInWindow(asc, now, const Duration(minutes: 60));
  final tenMin = countInWindow(asc, now, const Duration(minutes: 10));
  final last3 = lastGapsInWindow(asc, now, const Duration(minutes: 60), 3);
  return [
    '${L.exportHeader}${formatDateTime(now)}',
    '',
    L.summaryLine(hour.count, _avgDurationText(hour.avgDurationSec), _avgIntervalText(hour.avgIntervalSec), tenMin),
    '${L.last3Line}${formatIntervalList(last3)}.',
  ].join('\n');
}
