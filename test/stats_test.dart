import 'package:contraction/dates.dart';
import 'package:contraction/journal.dart';
import 'package:contraction/l10n.dart';
import 'package:contraction/stats.dart';
import 'package:flutter_test/flutter_test.dart';

Contraction c(DateTime start, int durationSec, {Sensation sensation = Sensation.douloureuse}) {
  return Contraction(
    id: 'id-${start.millisecondsSinceEpoch}',
    startMs: start.millisecondsSinceEpoch,
    durationSec: durationSec,
    sensation: sensation,
  );
}

void main() {
  final now = DateTime(2026, 11, 26, 15, 0, 0);

  test('gaps are start-to-start in seconds', () {
    final list = [
      c(DateTime(2026, 11, 26, 14, 0), 30),
      c(DateTime(2026, 11, 26, 14, 5), 45),
      c(DateTime(2026, 11, 26, 14, 12, 30), 60),
    ];
    expect(gapsSec(list), [300, 450]);
  });

  test('statsInWindow counts and averages over the last hour', () {
    final list = [
      c(DateTime(2026, 11, 26, 13, 30), 30), // outside the 60 min window
      c(DateTime(2026, 11, 26, 14, 10), 40),
      c(DateTime(2026, 11, 26, 14, 20), 50),
      c(DateTime(2026, 11, 26, 14, 50), 60),
      c(DateTime(2026, 11, 26, 15, 30), 60), // in the future: ignored
    ];
    final stats = statsInWindow(list, now, const Duration(minutes: 60));
    expect(stats.count, 3);
    expect(stats.avgDurationSec, 50);
    // Only gaps with both contractions inside the window: 14:20 (600 s), 14:50 (1800 s).
    // The 14:10 gap from 13:30 (outside the window) is not counted.
    expect(stats.avgIntervalSec, (600 + 1800) / 2);
  });

  test('a single contraction in the window gives no average interval', () {
    final list = [
      c(DateTime(2026, 11, 26, 13, 15), 30), // 1 h 45 before the only in-window one
      c(DateTime(2026, 11, 26, 14, 50), 45),
    ];
    final stats = statsInWindow(list, now, const Duration(minutes: 60));
    expect(stats.count, 1);
    expect(stats.avgDurationSec, 45);
    expect(stats.avgIntervalSec, isNull);
  });

  test('countInWindow over 10 minutes', () {
    final list = [
      c(DateTime(2026, 11, 26, 14, 40), 30),
      c(DateTime(2026, 11, 26, 14, 55), 30),
      c(DateTime(2026, 11, 26, 14, 59), 30),
    ];
    expect(countInWindow(list, now, const Duration(minutes: 10)), 2);
  });

  test('lastGapsInWindow returns the most recent in-window gaps', () {
    final list = [
      c(DateTime(2026, 11, 26, 13, 0), 30), // outside the 60 min window
      c(DateTime(2026, 11, 26, 14, 0), 30),
      c(DateTime(2026, 11, 26, 14, 5), 30),
      c(DateTime(2026, 11, 26, 14, 12), 30),
      c(DateTime(2026, 11, 26, 14, 20), 30),
    ];
    // Wide window: all gaps. 60 min window: only gaps with both ends inside.
    expect(lastGapsInWindow(list, now, const Duration(days: 1), 3), [300, 420, 480]);
    expect(lastGapsInWindow(list, now, const Duration(minutes: 60), 3), [300, 420, 480]);
    expect(lastGapsInWindow(list, now, const Duration(minutes: 60), 10), [300, 420, 480]);
    expect(lastGapsInWindow(list, now, const Duration(minutes: 15), 3), isEmpty);
  });

  test('long intervals format in hours and days', () {
    expect(formatIntervalSec(453 * 60), '7 h 33');
    expect(formatIntervalSec(90 * 60), '1 h 30');
    expect(formatIntervalSec(24 * 3600), '1 j');
    expect(formatIntervalSec(51 * 3600), '2 j 3 h');
    expect(formatIntervalSec(45), '45 s');
    expect(formatIntervalSec(6 * 60), '6 min');
    expect(formatIntervalSec(5 * 60 + 26), '5 min');
    expect(formatIntervalSec(5 * 60 + 40), '6 min');
  });

  test('future-dated entries are excluded from stats but kept in the CSV', () {
    final withFuture = [
      c(DateTime(2026, 11, 26, 14, 10), 30),
      c(DateTime(2026, 11, 26, 14, 50), 30),
      c(DateTime(2026, 11, 26, 15, 30), 30), // future: excluded from stats
    ];
    expect(statsInWindow(withFuture, now, const Duration(minutes: 60)).avgIntervalSec, 2400);
    expect(lastGapsInWindow(withFuture, now, const Duration(minutes: 60), 3), [2400]);
    final csv = buildCsv(withFuture);
    expect(csv.split('\n'), hasLength(4)); // header + 3 rows, future one included
    expect(csv.split('\n')[3].split(',')[3], '2400');
  });

  test('identical timestamps produce no interval', () {
    final t = DateTime(2026, 11, 26, 14, 10);
    final list = [c(t, 30), c(t, 45)];
    expect(statsInWindow(list, now, const Duration(minutes: 60)).avgIntervalSec, isNull);
    expect(lastGapsInWindow(list, now, const Duration(minutes: 60), 3), isEmpty);
    expect(buildCsv(list).split('\n')[2].split(',')[3], isEmpty);
  });

  test('empty journal gives empty stats', () {
    final stats = statsInWindow([], now, const Duration(minutes: 60));
    expect(stats.count, 0);
    expect(stats.avgDurationSec, isNull);
    expect(stats.avgIntervalSec, isNull);
    expect(lastGapsInWindow([], now, const Duration(minutes: 60), 3), isEmpty);
  });

  test('CSV has header, ISO times and interval', () {
    final list = [
      c(DateTime(2026, 11, 26, 14, 0, 0), 45, sensation: Sensation.serrage),
      c(DateTime(2026, 11, 26, 14, 6, 10), 60, sensation: Sensation.tresForte),
    ];
    final csv = buildCsv(list);
    final lines = csv.split('\n');
    expect(lines.first, 'debut,fin,duree_s,intervalle_s,sensation');
    expect(lines[1], '2026-11-26T14:00:00,2026-11-26T14:00:45,45,,Serrage');
    expect(lines[2], '2026-11-26T14:06:10,2026-11-26T14:07:10,60,370,Très forte');
  });

  test('CSV switches to English when L.english', () {
    L.english = true;
    try {
      final list = [
        c(DateTime(2026, 11, 26, 14, 0, 0), 45, sensation: Sensation.serrage),
        c(DateTime(2026, 11, 26, 14, 6, 10), 60, sensation: Sensation.tresForte),
      ];
      final lines = buildCsv(list).split('\n');
      expect(lines.first, 'start,end,duration_s,interval_s,sensation');
      expect(lines[1], '2026-11-26T14:00:00,2026-11-26T14:00:45,45,,Tightening');
      expect(lines[2], '2026-11-26T14:06:10,2026-11-26T14:07:10,60,370,Severe');
    } finally {
      L.english = false;
    }
  });

  test('text summary switches to English when L.english', () {
    L.english = true;
    try {
      final list = [
        c(DateTime(2026, 11, 26, 14, 40), 40),
        c(DateTime(2026, 11, 26, 14, 46), 50),
      ];
      final text = buildTextSummary(list, now);
      expect(text, contains('Contraction journal — exported on'));
      expect(text, contains('Last hour: 2 contractions'));
      expect(text, contains('Last 3 intervals: 6 min'));
      expect(formatIntervalSec(453 * 60), '7 hr 33');
    } finally {
      L.english = false;
    }
  });

  test('text summary is only the summary, no per-contraction list', () {
    final list = [
      c(DateTime(2026, 11, 26, 14, 40), 40),
      c(DateTime(2026, 11, 26, 14, 46), 50),
      c(DateTime(2026, 11, 26, 14, 52), 60),
    ];
    final text = buildTextSummary(list, now);
    expect(text, contains('Dernière heure : 3 contractions'));
    expect(text, contains('durée moyenne 50 s'));
    expect(text, contains('intervalle moyen 6 min'));
    expect(text, contains('1 contraction en 10 minutes'));
    expect(text, contains('3 derniers intervalles : 6, 6 min'));
    expect(text, isNot(contains('14:52')));
    expect(text.split('\n'), hasLength(4));
  });
}
