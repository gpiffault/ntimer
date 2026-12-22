// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'NTimer';

  @override
  String get appSubtitle => 'Le temps passe, et pose des traces...';

  @override
  String get menuTimer => 'Minuteur';

  @override
  String get menuReminders => 'Rappels';

  @override
  String get presetsTitle => 'Préréglages';

  @override
  String get noPresets => 'Aucun préréglage enregistré pour le moment.';

  @override
  String get savePresetHint =>
      'Enregistrez un préréglage depuis l\'écran de configuration.';

  @override
  String get deletePreset => 'Supprimer le préréglage';

  @override
  String deletePresetConfirm(String name) {
    return 'Supprimer \'$name\' ?';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get presetDeleted => 'Préréglage supprimé';

  @override
  String get renamePreset => 'Renommer le préréglage';

  @override
  String get presetName => 'Nom du préréglage';

  @override
  String get rename => 'Renommer';

  @override
  String segmentsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segments',
      one: '1 segment',
    );
    return '$_temp0';
  }

  @override
  String repeatsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count répétitions',
      one: '1 répétition',
    );
    return '$_temp0';
  }

  @override
  String get timerTitle => 'Minuteur';

  @override
  String get unsavedChangesTitle => 'Modifications non enregistrées';

  @override
  String get unsavedChangesContent =>
      'Vous avez des modifications non enregistrées. Que voulez-vous faire ?';

  @override
  String get discard => 'Abandonner';

  @override
  String get save => 'Enregistrer';

  @override
  String presetSaved(String name) {
    return 'Préréglage \"$name\" enregistré';
  }

  @override
  String get savePresetTitle => 'Enregistrer';

  @override
  String get savePresetAsTitle => 'Enregistrer sous';

  @override
  String get addSegmentBeforeSaving =>
      'Ajoutez au moins un segment avant d\'enregistrer.';

  @override
  String get noPresetToDelete => 'Aucun préréglage à supprimer.';

  @override
  String get deletePresetTitle => 'Supprimer';

  @override
  String deletePresetWarning(String name) {
    return 'Supprimer \"$name\" ? Cette action est irréversible.';
  }

  @override
  String presetDeletedWithName(String name) {
    return 'Préréglage \"$name\" supprimé';
  }

  @override
  String loadedPreset(String name) {
    return '\"$name\" chargé';
  }

  @override
  String chooseColorTitle(String name) {
    return 'Choisir la couleur - $name';
  }

  @override
  String editDurationTitle(String name) {
    return 'Modifier la durée - $name';
  }

  @override
  String get durationGreaterZero => 'La durée doit être supérieure à 0.';

  @override
  String get confirm => 'Confirmer';

  @override
  String get savePresetMenu => 'Enregistrer';

  @override
  String get savePresetAsMenu => 'Enregistrer sous...';

  @override
  String get newPresetMenu => 'Nouveau';

  @override
  String get deletePresetMenu => 'Supprimer';

  @override
  String get noSegmentsYet => 'Pas encore de segments.';

  @override
  String get addSegmentBtn => 'AJOUTER UN SEGMENT';

  @override
  String get workoutRepeats => 'Répétitions';

  @override
  String get addSegmentToStart =>
      'Veuillez ajouter au moins un segment pour démarrer le minuteur.';

  @override
  String get segmentLabelHint => 'Nom du segment';

  @override
  String get editReminder => 'Modifier le rappel';

  @override
  String get addReminder => 'Ajouter un rappel';

  @override
  String get label => 'Nom';

  @override
  String get labelHint => 'ex. Séance du matin';

  @override
  String get enterLabelValidator => 'Veuillez saisir un nom';

  @override
  String get reminderTime => 'Heure du rappel';

  @override
  String get whenNotificationTriggers => 'Quand la notification se déclenche';

  @override
  String get startDate => 'Date de début';

  @override
  String get anchorDateRecurrence => 'Date d\'ancrage pour la récurrence';

  @override
  String get recurrence => 'Récurrence';

  @override
  String get repeatEvery => 'Répéter toutes les';

  @override
  String repeatEveryUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'week': 'Répéter toutes les',
      'year': 'Répéter toutes les',
      'other': 'Répéter tous les',
    });
    return '$_temp0';
  }

  @override
  String get invalidIntervalValidator => 'Invalide';

  @override
  String get day => 'jour';

  @override
  String get days => 'jours';

  @override
  String get week => 'semaine';

  @override
  String get weeks => 'semaines';

  @override
  String get month => 'mois';

  @override
  String get months => 'mois';

  @override
  String get year => 'année';

  @override
  String get years => 'années';

  @override
  String get occursOn => 'Se produit le';

  @override
  String get monthlyRule => 'Règle mensuelle';

  @override
  String onDayOfStartDate(num day) {
    return 'le $day du mois';
  }

  @override
  String get setEndDate => 'Définir la date de fin';

  @override
  String get endDate => 'Date de fin';

  @override
  String get recurrenceCeasesHint => 'La récurrence s\'arrête après cette date';

  @override
  String get chooseDate => 'Choisir une date';

  @override
  String get saveChangesBtn => 'ENREGISTRER LES MODIFICATIONS';

  @override
  String get createReminderBtn => 'CRÉER LE RAPPEL';

  @override
  String reminderCreated(String label) {
    return 'Rappel \"$label\" créé';
  }

  @override
  String get stayOnTrack => 'Restez sur la bonne voie';

  @override
  String get noRemindersScheduled =>
      'Aucun rappel programmé pour le moment.\nAjoutez un rappel pour recevoir des notifications locales.';

  @override
  String get deleteReminderTitle => 'Supprimer le rappel ?';

  @override
  String deleteReminderConfirm(String label) {
    return 'Voulez-vous vraiment supprimer le rappel \"$label\" ?';
  }

  @override
  String get cancelUppercase => 'ANNULER';

  @override
  String get deleteUppercase => 'SUPPRIMER';

  @override
  String deletedReminder(String label) {
    return 'Rappel \"$label\" supprimé';
  }

  @override
  String reminderUpdated(String label) {
    return 'Rappel \"$label\" mis à jour';
  }

  @override
  String get prepareSegment => 'Préparation';

  @override
  String get workoutInProgress => 'Séance en cours';

  @override
  String get remainingInSegment => 'TEMPS RESTANT DANS LE SEGMENT';

  @override
  String get totalTimeRemaining => 'TEMPS TOTAL RESTANT';

  @override
  String get round => 'CYCLE';

  @override
  String get interval => 'INTERVALLE';

  @override
  String get workoutComplete => 'SÉANCE TERMINÉE !';

  @override
  String get awesomeJob =>
      'Excellent travail ! Vous avez terminé votre séance.';

  @override
  String get totalRepeatsStat => 'Nombre de cycles';

  @override
  String roundsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cycles',
      one: '1 cycle',
    );
    return '$_temp0';
  }

  @override
  String get totalDurationStat => 'Durée totale';

  @override
  String get workoutIntervalsStat => 'Intervalles de la séance';

  @override
  String intervalsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intervalles',
      one: '1 intervalle',
    );
    return '$_temp0';
  }

  @override
  String get backToSetupBtn => 'RETOUR À LA CONFIGURATION';

  @override
  String get notificationTitle => 'Rappel NTimer';

  @override
  String get notificationReminderTitle => 'Rappel';

  @override
  String get notificationChannelName => 'Rappels';

  @override
  String get notificationChannelDescription => 'Rappels NTimer';

  @override
  String get weekdayShortLetters => 'L,M,M,J,V,S,D';

  @override
  String get ordinals => '1er,2e,3e,4e,5e';

  @override
  String get freqDaily => 'Quotidien';

  @override
  String freqEveryDays(num interval) {
    return 'Tous les $interval jours';
  }

  @override
  String get freqEveryDay => 'Tous les jours';

  @override
  String freqEveryWeeksDaily(num interval) {
    return 'Tous les jours toutes les $interval semaines';
  }

  @override
  String freqWeeklyOn(String days) {
    return 'Chaque semaine le $days';
  }

  @override
  String freqEveryWeeksOn(num interval, String days) {
    return 'Toutes les $interval semaines le $days';
  }

  @override
  String get freqMonthly => 'Mensuel';

  @override
  String freqEveryMonths(num interval) {
    return 'Tous les $interval mois';
  }

  @override
  String freqMonthlyOnDay(String freqText, num day) {
    return '$freqText le $day';
  }

  @override
  String freqMonthlyOnNth(String freqText, String nth, String dow) {
    return '$freqText le $nth $dow';
  }

  @override
  String freqMonthlyOnLast(String freqText, String dow) {
    return '$freqText le dernier $dow';
  }

  @override
  String freqAnnuallyOn(String date) {
    return 'Annuel le $date';
  }

  @override
  String freqEveryYearsOn(num interval, String date) {
    return 'Tous les $interval ans le $date';
  }

  @override
  String get presetWork => 'Travail';

  @override
  String get presetRest => 'Repos';

  @override
  String get presetRun => 'Course';

  @override
  String get presetJump => 'Saut';

  @override
  String get presetDrink => 'Boire';

  @override
  String get presetEat => 'Manger';

  @override
  String get presetSing => 'Chanter';

  @override
  String get presetSleep => 'Dormir';
}
