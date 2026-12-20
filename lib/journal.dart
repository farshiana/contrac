import 'dart:convert';
import 'dart:math';

enum Sensation { serrage, douloureuse, tresForte }

const maxContractions = 20000;
/// 1 s .. 4 h
const minDurationSec = 1;
const maxDurationSec = 4 * 60 * 60;
/// Start dates between 2000 and 2100 are accepted (retroactive entries).
final int minStartMs = DateTime(2000).millisecondsSinceEpoch;
final int maxStartMs = DateTime(2100).millisecondsSinceEpoch;

class Contraction {
  const Contraction({
    required this.id,
    required this.startMs,
    required this.durationSec,
    required this.sensation,
  });

  final String id;
  final int startMs;
  final int durationSec;
  final Sensation sensation;

  DateTime get start => DateTime.fromMillisecondsSinceEpoch(startMs);
  DateTime get end => start.add(Duration(seconds: durationSec));

  Contraction copyWith({
    String? id,
    int? startMs,
    int? durationSec,
    Sensation? sensation,
  }) {
    return Contraction(
      id: id ?? this.id,
      startMs: startMs ?? this.startMs,
      durationSec: durationSec ?? this.durationSec,
      sensation: sensation ?? this.sensation,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'start': startMs,
        'duration': durationSec,
        'sensation': sensation.name,
      };
}

class Journal {
  const Journal({
    required this.contractions,
    this.lastSensation = Sensation.serrage,
    this.langOverride,
  });

  /// Sorted by ascending start.
  final List<Contraction> contractions;
  final Sensation lastSensation;
  /// 'fr' | 'en' | null (null = follow system locale).
  final String? langOverride;

  factory Journal.empty() => const Journal(contractions: []);

  Journal copyWith({
    List<Contraction>? contractions,
    Sensation? lastSensation,
    String? langOverride,
    bool clearLang = false,
  }) {
    return Journal(
      contractions: contractions ?? this.contractions,
      lastSensation: lastSensation ?? this.lastSensation,
      langOverride: clearLang ? null : langOverride ?? this.langOverride,
    );
  }

  Map<String, Object?> toJson() => {
        'version': 1,
        'contractions': contractions.map((c) => c.toJson()).toList(),
        'lastSensation': lastSensation.name,
        'lang': langOverride,
      };

  String encode() => jsonEncode(toJson());
}

Journal? parseJournal(Object? value) {
  if (value is String) {
    if (value.length > 2000000) return null;
    try {
      value = jsonDecode(value);
    } catch (_) {
      return null;
    }
  }
  if (value is! Map) return null;
  if (value['version'] != 1) return null;
  final rawList = value['contractions'];
  if (rawList is! List) return null;

  final contractions = <Contraction>[];
  final seenIds = <String>{};
  for (final item in rawList.take(maxContractions)) {
    final contraction = _contraction(item, seenIds: seenIds);
    if (contraction != null) contractions.add(contraction);
  }
  contractions.sort((a, b) => a.startMs.compareTo(b.startMs));

  final lastSensation = switch (value['lastSensation']) {
    'douloureuse' => Sensation.douloureuse,
    'tresForte' => Sensation.tresForte,
    _ => Sensation.serrage,
  };
  final lang = value['lang'];
  final langOverride = lang == 'fr' || lang == 'en' ? lang : null;

  return Journal(
    contractions: contractions,
    lastSensation: lastSensation,
    langOverride: langOverride,
  );
}

Contraction? _contraction(Object? value, {required Set<String> seenIds}) {
  if (value is! Map) return null;
  final start = value['start'];
  final duration = value['duration'];
  if (start is! int || start < minStartMs || start > maxStartMs) return null;
  if (duration is! int || duration < minDurationSec || duration > maxDurationSec) return null;
  final sensation = switch (value['sensation']) {
    'serrage' => Sensation.serrage,
    'douloureuse' => Sensation.douloureuse,
    'tresForte' => Sensation.tresForte,
    _ => null,
  };
  if (sensation == null) return null;
  final rawId = value['id'];
  final candidate = rawId is String && rawId.isNotEmpty && rawId.length <= 80 ? rawId : null;
  final id = candidate != null && !seenIds.contains(candidate) ? candidate : newId();
  seenIds.add(id);
  return Contraction(
    id: id,
    startMs: start,
    durationSec: duration,
    sensation: sensation,
  );
}

String newId() => '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
