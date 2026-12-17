import 'package:contraction/main.dart';
import 'package:contraction/secure_journal.dart';
import 'package:contraction/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakePersistence implements JournalPersistence {
  String? _data;

  @override
  Future<String?> read() async => _data;

  @override
  Future<void> write(String plaintext) async {
    _data = plaintext;
  }

  @override
  Future<bool> needsWipeForRewrite() async => false;

  @override
  Future<void> wipe() async {
    _data = null;
  }
}

Future<JournalStore> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.localeTestValue = const Locale('fr');
  addTearDown(tester.platformDispatcher.clearLocaleTestValue);
  final store = JournalStore(file: FakePersistence());
  await store.load();
  await tester.pumpWidget(ContractionApp(store: store));
  await tester.pump();
  return store;
}

void main() {
  testWidgets('start/stop records a contraction and the summary updates', (tester) async {
    final store = await _pumpApp(tester);

    expect(find.text('Démarrer une contraction'), findsOneWidget);
    expect(find.textContaining('Aucune contraction pour le moment.'), findsOneWidget);

    await tester.tap(find.text('Démarrer une contraction'));
    await tester.pump();
    expect(find.textContaining('Arrêter ·'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.textContaining('Arrêter ·'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Démarrer une contraction'), findsOneWidget);
    expect(store.contractions, hasLength(1));
    expect(store.contractions.first.durationSec, greaterThanOrEqualTo(1));
    expect(find.text('Dernière heure'), findsOneWidget);
    expect(find.text('1 contraction'), findsWidgets);
    expect(find.text('En 10 minutes'), findsNothing);

    // Dispose the tree so the periodic ticker is cancelled.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no disclaimer paragraph on the home screen', (tester) async {
    await _pumpApp(tester);
    expect(find.textContaining('Journal uniquement'), findsNothing);
    expect(find.textContaining('avis médical'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
