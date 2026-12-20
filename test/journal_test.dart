import 'package:contraction/journal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('journal round-trips through JSON', () {
    final start = DateTime(2026, 11, 26, 14, 32, 10);
    final journal = Journal(
      lastSensation: Sensation.tresForte,
      contractions: [
        Contraction(
          id: 'a',
          startMs: start.millisecondsSinceEpoch,
          durationSec: 45,
          sensation: Sensation.douloureuse,
        ),
      ],
    );
    final parsed = parseJournal(journal.encode());
    expect(parsed, isNotNull);
    expect(parsed!.lastSensation, Sensation.tresForte);
    expect(parsed.contractions, hasLength(1));
    expect(parsed.contractions.first.id, 'a');
    expect(parsed.contractions.first.durationSec, 45);
    expect(parsed.contractions.first.sensation, Sensation.douloureuse);
  });

  test('lang override round-trips and is validated', () {
    final j = Journal(contractions: [], langOverride: 'en');
    expect(parseJournal(j.encode())!.langOverride, 'en');
    expect(parseJournal('{"version":1,"contractions":[],"lang":"de"}')!.langOverride, isNull);
    expect(parseJournal('{"version":1,"contractions":[]}')!.langOverride, isNull);
  });

  test('parse sorts contractions by start', () {
    final later = DateTime(2026, 11, 26, 15, 0);
    final earlier = DateTime(2026, 11, 26, 14, 0);
    final journal = Journal(
      contractions: [
        Contraction(id: 'b', startMs: later.millisecondsSinceEpoch, durationSec: 30, sensation: Sensation.serrage),
        Contraction(id: 'a', startMs: earlier.millisecondsSinceEpoch, durationSec: 30, sensation: Sensation.serrage),
      ],
    );
    final parsed = parseJournal(journal.encode())!;
    expect(parsed.contractions.first.id, 'a');
  });

  test('parse rejects invalid payloads', () {
    expect(parseJournal('not json'), isNull);
    expect(parseJournal('{"version":2}'), isNull);
    expect(parseJournal('{"version":1,"contractions":"nope"}'), isNull);
  });

  test('invalid contraction entries are skipped, not fatal', () {
    String entry(Object start, Object duration, Object sensation) =>
        '{"id":"x","start":$start,"duration":$duration,"sensation":"$sensation"}';
    final payload =
        '{"version":1,"contractions":[${entry(1, 30, 'serrage')},${entry(1793000000000, 99999, 'serrage')},'
        '${entry(1793000000000, 30, 'fausse')},${entry(1793000000000, 30, 'serrage')}]}';
    final parsed = parseJournal(payload)!;
    expect(parsed.contractions, hasLength(1));
    expect(parsed.contractions.first.sensation, Sensation.serrage);
  });

}
