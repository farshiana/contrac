import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'dates.dart';
import 'l10n.dart';
import 'look.dart';
import 'stats.dart';
import 'store.dart';

/// Shares the human-readable summary via the Android share sheet.
Future<void> shareTextSummary(BuildContext context, JournalStore store) async {
  final ok = await confirmAction(
    context,
    title: L.confirmShareTextTitle,
    body: L.confirmShareTextBody,
    action: L.actionShare,
  );
  if (!ok || !context.mounted) return;
  final now = DateTime.now();
  await SharePlus.instance.share(
    ShareParams(
      text: buildTextSummary(store.contractions, now),
      subject: L.exportSubject,
    ),
  );
}

/// Shares the full journal as a CSV file via the Android share sheet.
Future<void> shareCsv(BuildContext context, JournalStore store) async {
  final ok = await confirmAction(
    context,
    title: L.confirmShareCsvTitle,
    body: L.confirmShareCsvBody,
    action: L.actionShare,
  );
  if (!ok || !context.mounted) return;
  try {
    final dir = await getTemporaryDirectory();
    final today = toIsoDate(DateTime.now());
    final file = File('${dir.path}/contractions-$today.csv');
    await file.writeAsString(buildCsv(store.contractions));
    if (!context.mounted) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: L.csvSubject,
      ),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L.csvError)),
      );
    }
  }
}

Future<bool> eraseJournal(BuildContext context, JournalStore store) async {
  final ok = await confirmAction(
    context,
    title: L.confirmEraseTitle,
    body: L.confirmEraseBody,
    action: L.actionErase,
  );
  if (!ok) return false;
  try {
    await store.clearAll();
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L.eraseError)),
      );
    }
    return false;
  }
}
