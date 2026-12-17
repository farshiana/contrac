import 'package:material_ui/material_ui.dart';

const paper = Color(0xFFF3EEE6);
const ink = Color(0xFF1C1916);
const accent = Color(0xFF8A3B52);

/// Non-medical disclaimer for the Play Store listing (docs/play-data-safety.md).
const storeDisclaimer =
    'Journal uniquement. L’application ne dit pas si ce sont de « vraies » contractions, ne prédit rien et ne remplace pas un avis médical. En cas de doute, contactez votre maternité ou votre sage-femme.';

ThemeData contractionTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
  ).copyWith(
    primary: dark ? paper : accent,
    onPrimary: dark ? ink : const Color(0xFFFBF6F1),
    surface: dark ? const Color(0xFF241F1C) : paper,
    onSurface: dark ? paper : ink,
    surfaceContainerLowest: dark ? const Color(0xFF2C2724) : const Color(0xFFFBF8F3),
    surfaceContainerHighest: dark ? const Color(0xFF3A322D) : const Color(0xFFE9E1D5),
    outlineVariant: dark ? const Color(0xFF4A433C) : const Color(0xFFD9D0C4),
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: scheme.surface,
    fontFamily: 'Outfit',
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: 'Outfit',
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
      ],
    ),
  );
  return result ?? false;
}
