import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'dates.dart';
import 'export.dart';
import 'journal.dart';
import 'l10n.dart';
import 'look.dart';
import 'stats.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = JournalStore();
  await store.load();
  runApp(ContractionApp(store: store));
}

class ContractionApp extends StatelessWidget {
  const ContractionApp({super.key, required this.store});

  final JournalStore store;

  @override
  Widget build(BuildContext context) {
    return ContractionScope(
      store: store,
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          // FR by default; EN if the in-app override says so or the system locale is English.
          L.english = L.englishFor(
            store.journal.langOverride,
            WidgetsBinding.instance.platformDispatcher.locale.languageCode,
          );
          return MaterialApp(
            title: 'Contrac',
            debugShowCheckedModeBanner: false,
            theme: contractionTheme(Brightness.light),
            darkTheme: contractionTheme(Brightness.dark),
            home: const HomePage(),
          );
        },
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime? _activeStart;
  Timer? _ticker;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Drives the elapsed timer and the 60 min / 10 min summary windows.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _setWakelock(false);
    super.dispose();
  }

  void _setWakelock(bool on) {
    try {
      if (on) {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
    } catch (_) {
      // Screen keep-awake is best-effort (e.g. unsupported platform in tests).
    }
  }

  void _startContraction() {
    setState(() => _activeStart = DateTime.now());
    _setWakelock(true);
  }

  void _stopContraction(JournalStore store, Sensation sensation) {
    final start = _activeStart;
    if (start == null) return;
    final durationSec = DateTime.now().difference(start).inSeconds.clamp(minDurationSec, maxDurationSec);
    setState(() => _activeStart = null);
    _setWakelock(false);
    store.addContraction(start: start, durationSec: durationSec, sensation: sensation);
  }

  @override
  Widget build(BuildContext context) {
    final store = ContractionScope.of(context);
    final theme = Theme.of(context);
    final active = _activeStart != null;
    final elapsed = active ? _now.difference(_activeStart!).inSeconds : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contrac'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'text':
                  await shareTextSummary(context, store);
                case 'csv':
                  await shareCsv(context, store);
                case 'erase':
                  await eraseJournal(context, store);
                case 'lang':
                  await _showLangDialog(context, store);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'text', child: Text(L.menuShareText)),
              PopupMenuItem(value: 'csv', child: Text(L.menuShareCsv)),
              const PopupMenuDivider(),
              PopupMenuItem(value: 'lang', child: Text(L.menuLang)),
              PopupMenuItem(value: 'erase', child: Text(L.menuErase)),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (store.loadError != null) ...[
              const SizedBox(height: 12),
              Text(store.loadError!, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => eraseJournal(context, store),
                child: Text(L.menuErase),
              ),
            ],
            if (store.saveError != null) ...[
              const SizedBox(height: 12),
              Text(store.saveError!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 4),
            _SectionHeader(L.summaryTitle),
            const SizedBox(height: 8),
            _SummaryCard(contractions: store.contractions, now: _now),
            const SizedBox(height: 20),
            _SectionHeader(L.sectionNew),
            const SizedBox(height: 8),
            Text(L.sensationTitle, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            _SensationPicker(
              selected: store.journal.lastSensation,
              onSelected: (s) => store.setLastSensation(s),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: active ? () => _stopContraction(store, store.journal.lastSensation) : _startContraction,
                icon: Icon(active ? Icons.stop : Icons.play_arrow),
                label: Text(active ? '${L.btnStop} · ${formatDurationSec(elapsed)}' : L.btnStart),
                style: FilledButton.styleFrom(
                  backgroundColor: active ? theme.colorScheme.error : theme.colorScheme.primary,
                  foregroundColor: active ? theme.colorScheme.onError : theme.colorScheme.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: () => _showRetroactiveDialog(context, store),
                icon: const Icon(Icons.history),
                label: Text(L.btnAddPast),
              ),
            ),
            const SizedBox(height: 20),
            _SectionHeader(L.sectionHistory),
            const SizedBox(height: 4),
            _JournalList(
              contractions: store.contractions,
              onEdit: (c) => _showEditDialog(context, store, c),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.contractions, required this.now});

  final List<Contraction> contractions;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final hour = statsInWindow(contractions, now, const Duration(minutes: 60));
    final last3 = lastGapsInWindow(contractions, now, const Duration(minutes: 60), 3);
    String intervalText(double? v) => v == null ? '—' : formatIntervalSec(v.round());
    String durationText(double? v) => v == null ? '—' : formatDurationSec(v.round());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order: average interval, average duration, count, last intervals.
            _SummaryRow(label: L.lblInterval, value: intervalText(hour.avgIntervalSec)),
            _SummaryRow(label: L.lblDuration, value: durationText(hour.avgDurationSec)),
            _SummaryRow(
              label: L.lblLastHour,
              value: hour.count == 0 ? '—' : L.contractions(hour.count),
            ),
            _SummaryRow(label: L.lblLast3, value: formatIntervalList(last3)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SensationPicker extends StatelessWidget {
  const _SensationPicker({required this.selected, required this.onSelected, this.dense = false});

  final Sensation selected;
  final ValueChanged<Sensation> onSelected;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    // Row (never wraps) with natural chip widths, left-aligned.
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        for (var i = 0; i < Sensation.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          ChoiceChip(
            label: Text(L.sensationLabel(Sensation.values[i].name)),
            selected: Sensation.values[i] == selected,
            onSelected: (_) => onSelected(Sensation.values[i]),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            labelPadding: EdgeInsets.symmetric(horizontal: dense ? 2 : 4),
            labelStyle: dense ? Theme.of(context).textTheme.bodySmall : null,
          ),
        ],
      ],
    );
  }
}

class _JournalList extends StatelessWidget {
  const _JournalList({required this.contractions, required this.onEdit});

  final List<Contraction> contractions;
  final ValueChanged<Contraction> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (contractions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          L.emptyList,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }
    // Grouped by day, newest day first, newest contraction first within a day.
    final desc = contractions.reversed.toList();
    final children = <Widget>[];
    DateTime? currentDay;
    for (var i = 0; i < desc.length; i++) {
      final c = desc[i];
      final day = dateOnly(c.start);
      if (currentDay == null || day != currentDay) {
        currentDay = day;
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Text(formatDayHeader(day), style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
        ));
      }
      final ascIndex = contractions.length - 1 - i;
      final rawGap = ascIndex == 0 ? 0 : c.startMs - contractions[ascIndex - 1].startMs;
      final gap = rawGap <= 0 ? null : (rawGap / 1000).round();
      children.add(ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: const Icon(Icons.water_drop_outlined),
        title: Text('${formatTime(c.start)} · ${formatDurationSec(c.durationSec)} · ${L.sensationLabel(c.sensation.name)}'),
        subtitle: gap == null ? null : Text('${L.sincePrevious}${formatIntervalSec(gap)}'),
        onTap: () => onEdit(c),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

Future<void> _showLangDialog(BuildContext context, JournalStore store) async {
  final current = store.journal.langOverride ?? 'system';
  // 'system' stands for the null override; dismissing the dialog returns null
  // and must not change anything.
  final choice = await showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(L.langDialogTitle),
      children: [
        RadioGroup<String>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(context, v),
          child: Column(
            children: [
              RadioListTile<String>(value: 'system', title: Text(L.langSystem)),
              RadioListTile<String>(value: 'fr', title: Text(L.langFr)),
              RadioListTile<String>(value: 'en', title: Text(L.langEn)),
            ],
          ),
        ),
      ],
    ),
  );
  if (choice != null && choice != current) {
    await store.setLangOverride(choice == 'system' ? null : choice);
  }
}

Future<void> _showRetroactiveDialog(BuildContext context, JournalStore store) async {
  final now = DateTime.now();
  final result = await showDialog<_ContractionFormResult>(
    context: context,
    builder: (context) => _ContractionFormDialog(
      initialStart: now,
      initialDurationSec: 60,
      initialSensation: store.journal.lastSensation,
      title: L.dialogAdd,
      confirmLabel: L.dialogAdd,
    ),
  );
  if (result == null || !context.mounted) return;
  await store.addContraction(
    start: result.start,
    durationSec: result.durationSec,
    sensation: result.sensation,
  );
}

Future<void> _showEditDialog(BuildContext context, JournalStore store, Contraction contraction) async {
  final result = await showDialog<_ContractionFormResult>(
    context: context,
    builder: (context) => _ContractionFormDialog(
      initialStart: contraction.start,
      initialDurationSec: contraction.durationSec,
      initialSensation: contraction.sensation,
      title: L.dialogEdit,
      confirmLabel: L.dialogSave,
      contractionId: contraction.id,
    ),
  );
  if (result == null || !context.mounted) return;
  if (result.delete) {
    final ok = await confirmAction(
      context,
      title: L.confirmDeleteTitle,
      body: L.confirmDeleteBody,
      action: L.dialogDeleteTooltip,
    );
    if (ok) await store.deleteContraction(contraction.id);
    return;
  }
  await store.updateContraction(contraction.copyWith(
    startMs: result.start.millisecondsSinceEpoch,
    durationSec: result.durationSec,
    sensation: result.sensation,
  ));
}

class _ContractionFormResult {
  const _ContractionFormResult({
    required this.start,
    required this.durationSec,
    required this.sensation,
    this.delete = false,
  });

  final DateTime start;
  final int durationSec;
  final Sensation sensation;
  final bool delete;
}

class _ContractionFormDialog extends StatefulWidget {
  const _ContractionFormDialog({
    required this.initialStart,
    required this.initialDurationSec,
    required this.initialSensation,
    required this.title,
    required this.confirmLabel,
    this.contractionId,
  });

  final DateTime initialStart;
  final int initialDurationSec;
  final Sensation initialSensation;
  final String title;
  final String confirmLabel;
  final String? contractionId;

  @override
  State<_ContractionFormDialog> createState() => _ContractionFormDialogState();
}

class _ContractionFormDialogState extends State<_ContractionFormDialog> {
  late DateTime _date;
  late TimeOfDay _time;
  late TextEditingController _durationController;
  late Sensation _sensation;

  @override
  void initState() {
    super.initState();
    _date = dateOnly(widget.initialStart);
    _time = TimeOfDay.fromDateTime(widget.initialStart);
    _durationController = TextEditingController(text: widget.initialDurationSec.toString());
    _sensation = widget.initialSensation;
  }

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  DateTime get _start => DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  int? get _durationSec {
    final parsed = int.tryParse(_durationController.text.trim());
    if (parsed == null) return null;
    return parsed.clamp(minDurationSec, maxDurationSec);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Wider dialog so the title, date/time row and actions stay on one line each.
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(20, 16, 8, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      title: Row(
        children: [
          Expanded(child: Text(widget.title)),
          if (widget.contractionId != null)
            IconButton(
              tooltip: L.dialogDeleteTooltip,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => Navigator.pop(
                context,
                _ContractionFormResult(
                  start: _start,
                  durationSec: _durationSec ?? minDurationSec,
                  sensation: _sensation,
                  delete: true,
                ),
              ),
            ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                        locale: Locale(L.english ? 'en' : 'fr'),
                      );
                      if (picked != null) setState(() => _date = dateOnly(picked));
                    },
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(formatDateCompact(_date)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _time,
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
                          child: child!,
                        ),
                      );
                      if (picked != null) setState(() => _time = picked);
                    },
                    icon: const Icon(Icons.schedule, size: 18),
                    label: Text(_time.format(context)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(L.durationLabel, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: L.durationHint,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                for (var i = 0; i < 4; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  ActionChip(
                    label: Text(formatDurationSec([30, 45, 60, 90][i])),
                    onPressed: () => setState(() => _durationController.text = [30, 45, 60, 90][i].toString()),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(L.sensationTitle, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            _SensationPicker(selected: _sensation, onSelected: (s) => setState(() => _sensation = s), dense: true),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(L.dialogCancel)),
        FilledButton(
          onPressed: _durationSec == null
              ? null
              : () => Navigator.pop(
                    context,
                    _ContractionFormResult(
                      start: _start,
                      durationSec: _durationSec!,
                      sensation: _sensation,
                    ),
                  ),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
