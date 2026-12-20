// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MyDay';

  @override
  String get tabHome => 'Home';

  @override
  String get tabCalendar => 'Calendar';

  @override
  String get tabSearch => 'Search';

  @override
  String get tabSettings => 'Settings';

  @override
  String get newEntry => 'New entry';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-day streak',
      one: '1-day streak',
    );
    return '$_temp0';
  }

  @override
  String get howWasYourDay => 'How was your day?';

  @override
  String get howWasYourDayHint => 'Tap to start today\'s page';

  @override
  String get recentPages => 'Recent pages';

  @override
  String get homeEmptyTitle => 'Your diary is empty';

  @override
  String get homeEmptyBody => 'Write your first page. It only takes a minute.';

  @override
  String get startWriting => 'Start writing';

  @override
  String get untitled => 'Untitled';

  @override
  String get noWordsYet => 'No words yet';

  @override
  String get loadError => 'Something went wrong. Please try again.';

  @override
  String get mood1 => 'Awful';

  @override
  String get mood2 => 'Bad';

  @override
  String get mood3 => 'Okay';

  @override
  String get mood4 => 'Good';

  @override
  String get mood5 => 'Great';

  @override
  String get addMood => 'Add mood';

  @override
  String get moodPickerTitle => 'How did today feel?';

  @override
  String moodSemantics(String mood) {
    return 'Mood: $mood';
  }

  @override
  String get clearMood => 'Clear mood';

  @override
  String get editorTitleHint => 'Title';

  @override
  String get editorBodyHint => 'Write about your day…';

  @override
  String get editorHeadingHint => 'Heading';

  @override
  String get editorChecklistHint => 'To do';

  @override
  String get editorRatingHint => 'What are you rating?';

  @override
  String get saving => 'Saving…';

  @override
  String get saved => 'Saved';

  @override
  String get saveFailed => 'Couldn\'t save';

  @override
  String get back => 'Back';

  @override
  String get changeDate => 'Change date';

  @override
  String get moreOptions => 'More options';

  @override
  String get deleteEntry => 'Delete page';

  @override
  String get deleteEntryConfirmTitle => 'Delete this page?';

  @override
  String get deleteEntryConfirmBody => 'It will be removed from your diary.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get addBlock => 'Add block';

  @override
  String get blockParagraph => 'Paragraph';

  @override
  String get blockHeading => 'Heading';

  @override
  String get blockChecklist => 'Checklist';

  @override
  String get blockRating => 'Rating';

  @override
  String get blockDivider => 'Divider';

  @override
  String get blockOptions => 'Block options';

  @override
  String get blockMoveUp => 'Move up';

  @override
  String get blockMoveDown => 'Move down';

  @override
  String get blockRemove => 'Remove';

  @override
  String get photoComingSoon => 'Photo';

  @override
  String get checklistItemDone => 'Done';

  @override
  String get addChecklistItem => 'Add item';

  @override
  String get removeChecklistItem => 'Remove item';

  @override
  String ratingValue(int value) {
    return '$value of 5';
  }

  @override
  String setRating(int value) {
    return 'Rate $value of 5';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get nothingWrittenThisDay => 'Nothing written on this day';

  @override
  String get writeAboutThisDay => 'Write about this day';

  @override
  String dayPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: 'no pages',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Today';

  @override
  String get searchHint => 'Search your diary';

  @override
  String get searchPrompt => 'Search by word, or filter by mood or month.';

  @override
  String get searchNoResults => 'No pages match';

  @override
  String get anyMood => 'Any mood';

  @override
  String get anyMonth => 'Any month';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'Match phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsAbout => 'About MyDay';

  @override
  String get aboutBody => 'A personal diary. Your pages stay on this phone.';
}
