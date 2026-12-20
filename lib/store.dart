import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'journal.dart';
import 'l10n.dart';
import 'secure_journal.dart';

class JournalStore extends ChangeNotifier {
  JournalStore({JournalPersistence? file}) : _file = file ?? SecureJournalFile();

  final JournalPersistence _file;

  Journal journal = Journal.empty();
  bool ready = false;
  String? saveError;
  String? loadError;

  Future<void> _writeQueue = Future.value();

  Future<void> load() async {
    loadError = null;
    saveError = null;
    try {
      final raw = await _file.read();
      if (raw == null) {
        journal = Journal.empty();
      } else {
        final parsed = parseJournal(raw);
        if (parsed == null) {
          loadError = L.loadErrorParse;
          journal = Journal.empty();
        } else {
          journal = parsed;
        }
      }
    } catch (_) {
      loadError = L.loadErrorOpen;
      journal = Journal.empty();
    }
    ready = true;
    notifyListeners();
  }

  /// Applies [update] against the latest journal inside the write queue (no lost updates).
  Future<void> _commit(Journal Function(Journal current) update) {
    final done = _writeQueue.then((_) => _persist(update));
    _writeQueue = done.catchError((_) {});
    return done;
  }

  Future<void> _persist(Journal Function(Journal current) update) async {
    if (loadError != null) {
      saveError = L.saveErrorFix;
      notifyListeners();
      return;
    }
    final previous = journal;
    final next = update(previous);
    if (identical(next, previous)) return;

    // Apply optimistically so the UI matches what the user did; roll back if write fails.
    journal = next;
    saveError = null;
    notifyListeners();
    try {
      await _file.write(next.encode());
    } catch (_) {
      journal = previous;
      saveError = L.saveErrorWrite;
      notifyListeners();
    }
  }

  /// Wipe on-disk ciphertext + key, then persist [next]. Used by Erase so a
  /// missing keystore key can still be recovered intentionally.
  Future<void> _replaceAll(Journal next) {
    final done = _writeQueue.then((_) => _persistReplacement(next));
    _writeQueue = done.catchError((_) {});
    return done;
  }

  Future<void> _persistReplacement(Journal next) async {
    final previous = journal;
    final previousLoadError = loadError;
    journal = next;
    loadError = null;
    saveError = null;
    notifyListeners();
    var wiped = false;
    try {
      // Only wipe when the keystore key is missing — normal overwrite keeps the blob until write succeeds.
      if (await _file.needsWipeForRewrite()) {
        await _file.wipe();
        wiped = true;
      }
      await _file.write(next.encode());
    } catch (_) {
      journal = previous;
      loadError = previousLoadError;
      saveError = wiped ? L.saveErrorWiped : L.saveErrorWrite;
      notifyListeners();
      rethrow;
    }
  }

  List<Contraction> get contractions => journal.contractions;

  Future<void> addContraction({
    required DateTime start,
    required int durationSec,
    required Sensation sensation,
  }) {
    return _commit((current) {
      final contraction = Contraction(
        id: newId(),
        startMs: start.millisecondsSinceEpoch,
        durationSec: durationSec.clamp(minDurationSec, maxDurationSec),
        sensation: sensation,
      );
      final next = [...current.contractions, contraction]
        ..sort((a, b) => a.startMs.compareTo(b.startMs));
      return current.copyWith(contractions: next, lastSensation: sensation);
    });
  }

  Future<void> updateContraction(Contraction contraction) {
    return _commit((current) {
      if (!current.contractions.any((c) => c.id == contraction.id)) return current;
      final next = current.contractions
          .map((c) => c.id == contraction.id ? contraction : c)
          .toList()
        ..sort((a, b) => a.startMs.compareTo(b.startMs));
      return current.copyWith(contractions: next, lastSensation: contraction.sensation);
    });
  }

  Future<void> deleteContraction(String id) {
    return _commit((current) {
      if (!current.contractions.any((c) => c.id == id)) return current;
      return current.copyWith(contractions: current.contractions.where((c) => c.id != id).toList());
    });
  }

  Future<void> setLastSensation(Sensation sensation) =>
      _commit((current) => current.copyWith(lastSensation: sensation));

  Future<void> setLangOverride(String? lang) => _commit((current) {
        if (lang != null && lang != 'fr' && lang != 'en') return current;
        return current.copyWith(langOverride: lang, clearLang: lang == null);
      });

  Future<void> clearAll() => _replaceAll(Journal.empty());
}

class ContractionScope extends InheritedNotifier<JournalStore> {
  const ContractionScope({super.key, required JournalStore store, required super.child}) : super(notifier: store);

  static JournalStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ContractionScope>();
    assert(scope != null, 'ContractionScope is missing');
    return scope!.notifier!;
  }
}
