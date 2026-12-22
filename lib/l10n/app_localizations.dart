import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'NTimer'**
  String get appName;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your structured routines helper'**
  String get appSubtitle;

  /// No description provided for @menuTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get menuTimer;

  /// No description provided for @menuReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get menuReminders;

  /// No description provided for @presetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presetsTitle;

  /// No description provided for @noPresets.
  ///
  /// In en, this message translates to:
  /// **'No saved presets yet.'**
  String get noPresets;

  /// No description provided for @savePresetHint.
  ///
  /// In en, this message translates to:
  /// **'Save a preset from the timer setup screen.'**
  String get savePresetHint;

  /// No description provided for @deletePreset.
  ///
  /// In en, this message translates to:
  /// **'Delete Preset'**
  String get deletePreset;

  /// No description provided for @deletePresetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \'{name}\'?'**
  String deletePresetConfirm(String name);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @presetDeleted.
  ///
  /// In en, this message translates to:
  /// **'Preset deleted'**
  String get presetDeleted;

  /// No description provided for @renamePreset.
  ///
  /// In en, this message translates to:
  /// **'Rename Preset'**
  String get renamePreset;

  /// No description provided for @presetName.
  ///
  /// In en, this message translates to:
  /// **'Preset name'**
  String get presetName;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @segmentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 segment} other{{count} segments}}'**
  String segmentsCount(num count);

  /// No description provided for @repeatsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repeat} other{{count} repeats}}'**
  String repeatsCount(num count);

  /// No description provided for @timerTitle.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timerTitle;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesContent.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. What would you like to do?'**
  String get unsavedChangesContent;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @presetSaved.
  ///
  /// In en, this message translates to:
  /// **'Preset \"{name}\" saved'**
  String presetSaved(String name);

  /// No description provided for @savePresetTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Preset'**
  String get savePresetTitle;

  /// No description provided for @savePresetAsTitle.
  ///
  /// In en, this message translates to:
  /// **'Save Preset As'**
  String get savePresetAsTitle;

  /// No description provided for @addSegmentBeforeSaving.
  ///
  /// In en, this message translates to:
  /// **'Add at least one segment before saving.'**
  String get addSegmentBeforeSaving;

  /// No description provided for @noPresetToDelete.
  ///
  /// In en, this message translates to:
  /// **'No preset to delete.'**
  String get noPresetToDelete;

  /// No description provided for @deletePresetTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Preset'**
  String get deletePresetTitle;

  /// No description provided for @deletePresetWarning.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String deletePresetWarning(String name);

  /// No description provided for @presetDeletedWithName.
  ///
  /// In en, this message translates to:
  /// **'Preset \"{name}\" deleted'**
  String presetDeletedWithName(String name);

  /// No description provided for @loadedPreset.
  ///
  /// In en, this message translates to:
  /// **'Loaded \"{name}\"'**
  String loadedPreset(String name);

  /// No description provided for @chooseColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Color - {name}'**
  String chooseColorTitle(String name);

  /// No description provided for @editDurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Duration - {name}'**
  String editDurationTitle(String name);

  /// No description provided for @durationGreaterZero.
  ///
  /// In en, this message translates to:
  /// **'Duration must be greater than 0.'**
  String get durationGreaterZero;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @savePresetMenu.
  ///
  /// In en, this message translates to:
  /// **'Save Preset'**
  String get savePresetMenu;

  /// No description provided for @savePresetAsMenu.
  ///
  /// In en, this message translates to:
  /// **'Save Preset as...'**
  String get savePresetAsMenu;

  /// No description provided for @newPresetMenu.
  ///
  /// In en, this message translates to:
  /// **'New Preset'**
  String get newPresetMenu;

  /// No description provided for @deletePresetMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete Preset'**
  String get deletePresetMenu;

  /// No description provided for @noSegmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No segments yet.'**
  String get noSegmentsYet;

  /// No description provided for @addSegmentBtn.
  ///
  /// In en, this message translates to:
  /// **'ADD SEGMENT'**
  String get addSegmentBtn;

  /// No description provided for @workoutRepeats.
  ///
  /// In en, this message translates to:
  /// **'Workout Repeats'**
  String get workoutRepeats;

  /// No description provided for @addSegmentToStart.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one segment to start the timer.'**
  String get addSegmentToStart;

  /// No description provided for @segmentLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Segment Label'**
  String get segmentLabelHint;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit Reminder'**
  String get editReminder;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add Reminder'**
  String get addReminder;

  /// No description provided for @label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get label;

  /// No description provided for @labelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Morning Workout'**
  String get labelHint;

  /// No description provided for @enterLabelValidator.
  ///
  /// In en, this message translates to:
  /// **'Please enter a label'**
  String get enterLabelValidator;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @whenNotificationTriggers.
  ///
  /// In en, this message translates to:
  /// **'When notification triggers'**
  String get whenNotificationTriggers;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @anchorDateRecurrence.
  ///
  /// In en, this message translates to:
  /// **'Anchor date for recurrence'**
  String get anchorDateRecurrence;

  /// No description provided for @recurrence.
  ///
  /// In en, this message translates to:
  /// **'Recurrence'**
  String get recurrence;

  /// No description provided for @repeatEvery.
  ///
  /// In en, this message translates to:
  /// **'Repeat every'**
  String get repeatEvery;

  /// No description provided for @repeatEveryUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, other{Repeat every}}'**
  String repeatEveryUnit(String unit);

  /// No description provided for @invalidIntervalValidator.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get invalidIntervalValidator;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get day;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get week;

  /// No description provided for @weeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get weeks;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get month;

  /// No description provided for @months.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get months;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'year'**
  String get year;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @occursOn.
  ///
  /// In en, this message translates to:
  /// **'Occurs on'**
  String get occursOn;

  /// No description provided for @monthlyRule.
  ///
  /// In en, this message translates to:
  /// **'Monthly rule'**
  String get monthlyRule;

  /// No description provided for @onDayOfStartDate.
  ///
  /// In en, this message translates to:
  /// **'on day {day}'**
  String onDayOfStartDate(num day);

  /// No description provided for @setEndDate.
  ///
  /// In en, this message translates to:
  /// **'Set End Date'**
  String get setEndDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @recurrenceCeasesHint.
  ///
  /// In en, this message translates to:
  /// **'Recurrence ceases after this date'**
  String get recurrenceCeasesHint;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose Date'**
  String get chooseDate;

  /// No description provided for @saveChangesBtn.
  ///
  /// In en, this message translates to:
  /// **'SAVE CHANGES'**
  String get saveChangesBtn;

  /// No description provided for @createReminderBtn.
  ///
  /// In en, this message translates to:
  /// **'CREATE REMINDER'**
  String get createReminderBtn;

  /// No description provided for @reminderCreated.
  ///
  /// In en, this message translates to:
  /// **'Reminder \"{label}\" created'**
  String reminderCreated(String label);

  /// No description provided for @stayOnTrack.
  ///
  /// In en, this message translates to:
  /// **'Stay on track'**
  String get stayOnTrack;

  /// No description provided for @noRemindersScheduled.
  ///
  /// In en, this message translates to:
  /// **'No reminders scheduled yet.\nAdd a reminder and receive local notifications.'**
  String get noRemindersScheduled;

  /// No description provided for @deleteReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Reminder?'**
  String get deleteReminderTitle;

  /// No description provided for @deleteReminderConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{label}\"?'**
  String deleteReminderConfirm(String label);

  /// No description provided for @cancelUppercase.
  ///
  /// In en, this message translates to:
  /// **'CANCEL'**
  String get cancelUppercase;

  /// No description provided for @deleteUppercase.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get deleteUppercase;

  /// No description provided for @deletedReminder.
  ///
  /// In en, this message translates to:
  /// **'Deleted reminder \"{label}\"'**
  String deletedReminder(String label);

  /// No description provided for @reminderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reminder \"{label}\" updated'**
  String reminderUpdated(String label);

  /// No description provided for @prepareSegment.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get prepareSegment;

  /// No description provided for @workoutInProgress.
  ///
  /// In en, this message translates to:
  /// **'Workout in Progress'**
  String get workoutInProgress;

  /// No description provided for @remainingInSegment.
  ///
  /// In en, this message translates to:
  /// **'REMAINING IN SEGMENT'**
  String get remainingInSegment;

  /// No description provided for @totalTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'TOTAL TIME REMAINING'**
  String get totalTimeRemaining;

  /// No description provided for @round.
  ///
  /// In en, this message translates to:
  /// **'ROUND'**
  String get round;

  /// No description provided for @interval.
  ///
  /// In en, this message translates to:
  /// **'INTERVAL'**
  String get interval;

  /// No description provided for @workoutComplete.
  ///
  /// In en, this message translates to:
  /// **'WORKOUT COMPLETE!'**
  String get workoutComplete;

  /// No description provided for @awesomeJob.
  ///
  /// In en, this message translates to:
  /// **'Awesome job! You crushed your routine.'**
  String get awesomeJob;

  /// No description provided for @totalRepeatsStat.
  ///
  /// In en, this message translates to:
  /// **'Total Repeats'**
  String get totalRepeatsStat;

  /// No description provided for @roundsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 round} other{{count} rounds}}'**
  String roundsCount(num count);

  /// No description provided for @totalDurationStat.
  ///
  /// In en, this message translates to:
  /// **'Total Duration'**
  String get totalDurationStat;

  /// No description provided for @workoutIntervalsStat.
  ///
  /// In en, this message translates to:
  /// **'Workout Intervals'**
  String get workoutIntervalsStat;

  /// No description provided for @intervalsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 interval} other{{count} intervals}}'**
  String intervalsCount(num count);

  /// No description provided for @backToSetupBtn.
  ///
  /// In en, this message translates to:
  /// **'BACK TO SETUP'**
  String get backToSetupBtn;

  /// No description provided for @notificationTitle.
  ///
  /// In en, this message translates to:
  /// **'NTimer Reminder'**
  String get notificationTitle;

  /// Title of the scheduled reminder local notification
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get notificationReminderTitle;

  /// Name of the notification channel for reminders
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notificationChannelName;

  /// Description of the notification channel for reminders
  ///
  /// In en, this message translates to:
  /// **'NTimer reminders'**
  String get notificationChannelDescription;

  /// No description provided for @weekdayShortLetters.
  ///
  /// In en, this message translates to:
  /// **'M,T,W,T,F,S,S'**
  String get weekdayShortLetters;

  /// No description provided for @ordinals.
  ///
  /// In en, this message translates to:
  /// **'1st,2nd,3rd,4th,5th'**
  String get ordinals;

  /// No description provided for @freqDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get freqDaily;

  /// No description provided for @freqEveryDays.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} days'**
  String freqEveryDays(num interval);

  /// No description provided for @freqEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get freqEveryDay;

  /// No description provided for @freqEveryWeeksDaily.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} weeks daily'**
  String freqEveryWeeksDaily(num interval);

  /// No description provided for @freqWeeklyOn.
  ///
  /// In en, this message translates to:
  /// **'Weekly on {days}'**
  String freqWeeklyOn(String days);

  /// No description provided for @freqEveryWeeksOn.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} weeks on {days}'**
  String freqEveryWeeksOn(num interval, String days);

  /// No description provided for @freqMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get freqMonthly;

  /// No description provided for @freqEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} months'**
  String freqEveryMonths(num interval);

  /// No description provided for @freqMonthlyOnDay.
  ///
  /// In en, this message translates to:
  /// **'{freqText} on day {day}'**
  String freqMonthlyOnDay(String freqText, num day);

  /// No description provided for @freqMonthlyOnNth.
  ///
  /// In en, this message translates to:
  /// **'{freqText} on the {nth} {dow}'**
  String freqMonthlyOnNth(String freqText, String nth, String dow);

  /// No description provided for @freqMonthlyOnLast.
  ///
  /// In en, this message translates to:
  /// **'{freqText} on the last {dow}'**
  String freqMonthlyOnLast(String freqText, String dow);

  /// No description provided for @freqAnnuallyOn.
  ///
  /// In en, this message translates to:
  /// **'Annually on {date}'**
  String freqAnnuallyOn(String date);

  /// No description provided for @freqEveryYearsOn.
  ///
  /// In en, this message translates to:
  /// **'Every {interval} years on {date}'**
  String freqEveryYearsOn(num interval, String date);

  /// Default label for a work segment
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get presetWork;

  /// Default label for a rest segment
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get presetRest;

  /// Default label for a running segment
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get presetRun;

  /// Default label for a jumping segment
  ///
  /// In en, this message translates to:
  /// **'Jump'**
  String get presetJump;

  /// Default label for a drinking/hydration segment
  ///
  /// In en, this message translates to:
  /// **'Drink'**
  String get presetDrink;

  /// Default label for an eating segment
  ///
  /// In en, this message translates to:
  /// **'Eat'**
  String get presetEat;

  /// Default label for a singing segment
  ///
  /// In en, this message translates to:
  /// **'Sing'**
  String get presetSing;

  /// Default label for a sleeping/resting segment
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get presetSleep;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
