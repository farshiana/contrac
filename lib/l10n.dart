/// FR/EN strings. [L.english] is recomputed on every rebuild from the journal's
/// language override when set, otherwise from the system locale (English only
/// when the system locale is English; French otherwise).
class L {
  static bool english = false;

  static bool get en => english;

  /// Effective language: journal override if set, otherwise the system locale.
  static bool englishFor(String? langOverride, String systemLanguageCode) {
    if (langOverride != null) return langOverride == 'en';
    return systemLanguageCode == 'en';
  }

  // ---- units (used by dates.dart) ----
  static String get secUnit => 's';
  static String get minUnit => 'min';
  static String get hourUnit => en ? 'hr' : 'h';
  static String get dayUnit => en ? 'd' : 'j';

  // ---- dates ----
  static String get todayPrefix => en ? 'Today · ' : "Aujourd'hui · ";
  static String get yesterdayPrefix => en ? 'Yesterday · ' : 'Hier · ';
  static List<String> get weekdays => en
      ? const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
      : const ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
  static List<String> get months => en
      ? const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
      : const ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];

  // ---- app shell ----
  static String get menuLang => en ? 'Language' : 'Langue';
  static String get langDialogTitle => en ? 'App language' : 'Langue de l’application';
  static String get langSystem => en ? 'System' : 'Système';
  static String get langFr => 'Français';
  static String get langEn => 'English';
  static String get menuShareText => en ? 'Share summary (text)' : 'Partager le résumé (texte)';
  static String get menuShareCsv => en ? 'Share journal (CSV)' : 'Partager le journal (CSV)';
  static String get menuErase => en ? 'Erase journal' : 'Effacer le journal';

  // ---- sections ----
  static String get summaryTitle => en ? 'Last hour summary' : 'Résumé dernière heure';
  static String get sectionNew => en ? 'New contraction' : 'Nouvelle contraction';
  static String get sectionHistory => en ? 'History' : 'Historique';
  static String get lblInterval => en ? 'Average interval' : 'Intervalle moyen';
  static String get lblDuration => en ? 'Average duration' : 'Durée moyenne';
  static String get lblLastHour => en ? 'Last hour' : 'Dernière heure';
  static String get lblTenMin => en ? 'In 10 minutes' : 'En 10 minutes';
  static String get lblLast3 => en ? 'Last 3 intervals' : '3 derniers intervalles';
  static String contractions(int n) => en
      ? '$n contraction${n == 1 ? '' : 's'}'
      : '$n contraction${n == 1 ? '' : 's'}';

  // ---- main actions ----
  static String get sensationTitle => en ? 'Sensation' : 'Sensation';
  static String sensationLabel(String name) => switch (name) {
        'serrage' => en ? 'Tightening' : 'Serrage',
        'douloureuse' => en ? 'Painful' : 'Douloureuse',
        'tresForte' => en ? 'Severe' : 'Très forte',
        _ => name,
      };
  static String get btnStart => en ? 'Start a contraction' : 'Démarrer une contraction';
  static String get btnStop => en ? 'Stop' : 'Arrêter';
  static String get btnAddPast => en ? 'Add a past contraction' : 'Ajouter une contraction passée';
  static String get emptyList => en
      ? 'No contractions yet. Tap "Start a contraction" when the next one begins.'
      : 'Aucune contraction pour le moment. Appuyez sur « Démarrer une contraction » au début de la prochaine.';
  static String get sincePrevious => en ? 'since previous ' : 'depuis précédente ';

  // ---- form dialog ----
  static String get dialogAdd => en ? 'Add' : 'Ajouter';
  static String get dialogEdit => en ? 'Edit' : 'Modifier';
  static String get dialogSave => en ? 'Save' : 'Enregistrer';
  static String get dialogCancel => en ? 'Cancel' : 'Annuler';
  static String get dialogDeleteTooltip => en ? 'Delete' : 'Supprimer';
  static String get confirmDeleteTitle => en ? 'Delete this contraction?' : 'Supprimer cette contraction ?';
  static String get confirmDeleteBody => en
      ? 'It will be removed from the journal and intervals will be recalculated.'
      : 'Elle disparaîtra du journal et les intervalles seront recalculés.';
  static String get durationLabel => en ? 'Duration (seconds)' : 'Durée (secondes)';
  static String get durationHint => en ? 'e.g. 45' : 'ex. 45';

  // ---- store errors ----
  static String get loadErrorParse => en
      ? 'The encrypted journal on this phone could not be read. Erase it to start fresh.'
      : 'Le journal chiffré sur ce téléphone n’a pas pu être lu. Effacez-le pour repartir à zéro.';
  static String get loadErrorOpen => en
      ? 'The encrypted journal on this phone could not be opened. Erase it to start fresh.'
      : 'Le journal chiffré sur ce téléphone n’a pas pu être ouvert. Effacez-le pour repartir à zéro.';
  static String get saveErrorFix => en
      ? 'Fix the journal before saving. Erase it to start fresh.'
      : 'Corrigez le journal avant d’enregistrer. Effacez-le pour repartir à zéro.';
  static String get saveErrorWrite => en
      ? 'This phone could not save the journal.'
      : 'Ce téléphone n’a pas pu enregistrer le journal.';
  static String get saveErrorWiped => en
      ? 'The journal was erased but could not be rewritten. Try erasing again.'
      : 'Le journal a été effacé mais n’a pas pu être réécrit. Réessayez d’effacer.';

  // ---- export / erase confirms ----
  static String get confirmShareTextTitle => en ? 'Share a text summary?' : 'Partager un résumé en texte ?';
  static String get confirmShareTextBody => en
      ? 'The shared text is not encrypted. Anyone or any app that receives it can read it.'
      : 'Le texte envoyé n’est pas chiffré. Toute personne ou application qui le reçoit peut le lire.';
  static String get confirmShareCsvTitle => en ? 'Share a CSV file?' : 'Partager un fichier CSV ?';
  static String get confirmShareCsvBody => en
      ? 'The CSV file is not encrypted. Anyone or any app that receives it can read your contractions.'
      : 'Le fichier CSV n’est pas chiffré. Toute personne ou application qui le reçoit peut lire vos contractions.';
  static String get actionShare => en ? 'Share' : 'Partager';
  static String get csvError => en ? 'This phone could not prepare the CSV file.' : 'Ce téléphone n’a pas pu préparer le fichier CSV.';
  static String get confirmEraseTitle => en ? 'Erase the journal?' : 'Effacer le journal ?';
  static String get confirmEraseBody => en
      ? 'All contractions will be removed from this phone. An export you already shared stays with its recipient.'
      : 'Toutes les contractions seront supprimées de ce téléphone. Un export que vous avez déjà partagé reste chez son destinataire.';
  static String get actionErase => en ? 'Erase' : 'Effacer';
  static String get eraseError => en ? 'This phone could not erase the journal.' : 'Ce téléphone n’a pas pu effacer le journal.';
  static String get exportSubject => en ? 'Contraction journal' : 'Journal de contractions';
  static String get csvSubject => en ? 'Contraction journal (CSV)' : 'Journal de contractions (CSV)';

  // ---- text export ----
  static String get exportHeader => en ? 'Contraction journal — exported on ' : 'Journal de contractions — exporté le ';
  static String summaryLine(int count, String avgDuration, String avgInterval, int tenMin) => en
      ? 'Last hour: ${contractions(count)}, average duration $avgDuration, average interval $avgInterval, ${contractions(tenMin)} in 10 minutes.'
      : 'Dernière heure : ${contractions(count)}, durée moyenne $avgDuration, intervalle moyen $avgInterval, ${contractions(tenMin)} en 10 minutes.';
  static String get last3Line => en ? 'Last 3 intervals: ' : '3 derniers intervalles : ';
}
