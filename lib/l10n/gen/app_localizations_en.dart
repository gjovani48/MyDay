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
  String get tabJournal => 'Journal';

  @override
  String get tabTemplates => 'Templates';

  @override
  String get tabProfile => 'Profile';

  @override
  String get search => 'Search';

  @override
  String get newEntry => 'New page';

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
  String get thisWeek => 'This week';

  @override
  String homeDateLine(String date, int day) {
    return '$date · Day $day';
  }

  @override
  String get tagline => 'Every day deserves a page.';

  @override
  String dayNumber(int day) {
    return 'Day $day';
  }

  @override
  String pageNumber(int page) {
    return 'p. $page';
  }

  @override
  String get ofSevenDays => 'of 7 days';

  @override
  String weekSemantics(int count) {
    return '$count of 7 days written this week';
  }

  @override
  String get weekRising => 'Your week is rising';

  @override
  String get weekNotStarted => 'Write today to start your week';

  @override
  String get seeAll => 'See all';

  @override
  String get todaysPages => 'Today\'s pages';

  @override
  String progressOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String writtenAt(String group, String time) {
    return '$group · $time';
  }

  @override
  String get recentPages => 'Recent pages';

  @override
  String get homeEmptyTitle => 'Your first page is waiting';

  @override
  String get homeEmptyBody => 'It only takes a minute.';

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
  String get editorAnswerHint => 'Write here…';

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
  String get pageDeleted => 'Page deleted';

  @override
  String get undo => 'Undo';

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
  String get blockNumbers => 'Numbers';

  @override
  String get blockTable => 'Table';

  @override
  String get statLabelHint => 'Name';

  @override
  String get addNumber => 'Add number';

  @override
  String get removeLastNumber => 'Remove last number';

  @override
  String get tableColumnHint => 'Column';

  @override
  String get addRow => 'Add row';

  @override
  String get removeLastRow => 'Remove last row';

  @override
  String get hourAsleep => 'Asleep';

  @override
  String get hourBright => 'Bright';

  @override
  String get hourCalm => 'Calm';

  @override
  String get hourFocused => 'Focused';

  @override
  String get hourLoved => 'Loved';

  @override
  String get hourWindingDown => 'Winding down';

  @override
  String get hourNone => 'not coloured';

  @override
  String hourSemantics(int hour, String mood) {
    return '$hour:00, $mood';
  }

  @override
  String get blockOptions => 'Block options';

  @override
  String get blockMoveUp => 'Move up';

  @override
  String get blockMoveDown => 'Move down';

  @override
  String get blockRemove => 'Remove';

  @override
  String get close => 'Close';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get photo => 'Photo';

  @override
  String get photoCaptionHint => 'Add a caption';

  @override
  String get photoFullWidth => 'Full width';

  @override
  String get photoHalfWidth => 'Half width';

  @override
  String get photoNextFrame => 'Change frame';

  @override
  String get photoError =>
      'Couldn\'t add the photo. Check that MyDay is allowed to use your camera and photos in your phone\'s settings.';

  @override
  String get fromGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get noPhotosYet => 'Photos you add appear between your paragraphs.';

  @override
  String get tabFont => 'Font';

  @override
  String get tabBackground => 'Background';

  @override
  String get tabCover => 'Cover';

  @override
  String get tabPhotos => 'Photos';

  @override
  String get fontAndInk => 'Font and ink';

  @override
  String get fontSize => 'Text size';

  @override
  String get inkColor => 'Ink colour';

  @override
  String get saveDefaultStyle => 'Save as my default style';

  @override
  String get isDefaultStyle => 'This is your default style';

  @override
  String get saveDefaultStyleHelp =>
      'New blank pages start with this font, size, ink, background and cover frame. Templates keep their own look.';

  @override
  String get defaultStyleSetting => 'Default page style';

  @override
  String get defaultStyleSettingHelp =>
      'New blank pages use the style you saved.';

  @override
  String get defaultStyleReset => 'Reset';

  @override
  String get defaultStyleWasReset => 'Blank pages use MyDay\'s style again.';

  @override
  String get inkHelp =>
      'Only inks that are easy to read on this background are shown.';

  @override
  String get backgroundColors => 'Colours';

  @override
  String get backgroundGradients => 'Gradients';

  @override
  String get backgroundPapers => 'Paper';

  @override
  String get backgroundDesigns => 'Designs';

  @override
  String get backgroundPhoto => 'Your photo';

  @override
  String get coverChange => 'Change cover';

  @override
  String get coverReposition => 'Move and zoom';

  @override
  String get coverRemove => 'Remove cover';

  @override
  String get coverFrame => 'Frame';

  @override
  String get coverPhoto => 'Cover photo';

  @override
  String get coverFull => 'Edge to edge';

  @override
  String get coverRounded => 'Rounded';

  @override
  String get coverPolaroid => 'Polaroid';

  @override
  String get swatchInk => 'Ink';

  @override
  String get swatchBrick => 'Brick';

  @override
  String get swatchNavy => 'Navy';

  @override
  String get swatchForest => 'Forest';

  @override
  String get swatchPlum => 'Plum';

  @override
  String get swatchBrown => 'Brown';

  @override
  String get swatchCream => 'Cream';

  @override
  String get swatchButter => 'Butter';

  @override
  String get swatchBlush => 'Blush';

  @override
  String get swatchMint => 'Mint';

  @override
  String get swatchSky => 'Sky';

  @override
  String get swatchLavender => 'Lavender';

  @override
  String get swatchNight => 'Night';

  @override
  String get swatchWine => 'Wine';

  @override
  String get swatchSunset => 'Sunset';

  @override
  String get swatchDawn => 'Dawn';

  @override
  String get swatchMeadow => 'Meadow';

  @override
  String get swatchOcean => 'Ocean';

  @override
  String get swatchLilac => 'Lilac';

  @override
  String get swatchMidnight => 'Midnight';

  @override
  String get paperLined => 'Lined';

  @override
  String get paperDotted => 'Dotted';

  @override
  String get paperGrid => 'Grid';

  @override
  String get paperKraft => 'Kraft';

  @override
  String get shareStory => 'Share as a story';

  @override
  String get storyDayStamp => 'DAY';

  @override
  String get storyCoverAndQuote => 'Cover and quote';

  @override
  String get storyFullPage => 'Full page';

  @override
  String get storyCollage => 'Photo collage';

  @override
  String storyPreviewOf(String layout) {
    return 'Story preview, $layout';
  }

  @override
  String get storyDate => 'Date';

  @override
  String get storyMood => 'Mood';

  @override
  String get storyTag => 'MyDay tag';

  @override
  String get storyNextQuote => 'Another quote';

  @override
  String get storySave => 'Save';

  @override
  String get storyShare => 'Share';

  @override
  String get storySaved => 'Saved to Photos';

  @override
  String get storyNoAccess =>
      'MyDay isn\'t allowed to add to your photos. You can change this in your phone\'s settings.';

  @override
  String get storyFailed => 'Couldn\'t make the story. Please try again.';

  @override
  String get templatePickerTitle => 'Start a page';

  @override
  String get templatePickerHint => 'Pick a template or start blank.';

  @override
  String templateNote(int count) {
    return '$count ways\nto begin';
  }

  @override
  String get recentlyUsedTemplates => 'Recently used';

  @override
  String get allTemplates => 'All templates';

  @override
  String get blankPage => 'Blank page';

  @override
  String get blankPageHint => 'Your default style, nothing else';

  @override
  String get useThisTemplate => 'Use this template';

  @override
  String get groupAll => 'All';

  @override
  String get groupEveryday => 'Everyday';

  @override
  String get groupFeelings => 'Feelings';

  @override
  String get groupAdventures => 'Adventures';

  @override
  String get groupGrowth => 'Growth';

  @override
  String get groupMoments => 'Moments';

  @override
  String get groupLife => 'Life';

  @override
  String get groupPremium => 'Premium';

  @override
  String get premiumHint => 'Designed pages, made to be shared.';

  @override
  String get tagStoryReady => 'Story-ready';

  @override
  String get tagMinimal => 'Minimal';

  @override
  String get tagMoody => 'Moody';

  @override
  String get tagPlayful => 'Playful';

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
  String pagesThisYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages this year',
      one: '1 page this year',
      zero: 'No pages yet this year',
    );
    return '$_temp0';
  }

  @override
  String get openMonth => 'Open month calendar';

  @override
  String get journalNote => 'Good\nday :)';

  @override
  String photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String readMinutes(int count) {
    return '$count min read';
  }

  @override
  String get previousWeek => 'Previous week';

  @override
  String get nextWeek => 'Next week';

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
  String get dayHasPage => 'has a page';

  @override
  String get today => 'Today';

  @override
  String get searchHint => 'Search your diary';

  @override
  String get searchPrompt => 'Search by word, or filter by mood or month.';

  @override
  String get searchNoResults => 'No pages match';

  @override
  String get anyMonth => 'Any month';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameHint => 'What should we call you?';

  @override
  String get yourNameHelp => 'Used in your greeting. It stays on this phone.';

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
  String get aboutBody =>
      'A personal diary. Your pages stay on this phone, and in your own cloud backup if you sign in.';

  @override
  String get settingsBackup => 'Backup file';

  @override
  String get backupExport => 'Export backup file';

  @override
  String get backupExportHelp =>
      'All your pages and photos in one .myday file. Keep it in Files or send it to yourself.';

  @override
  String get backupImport => 'Import backup file';

  @override
  String get backupImportHelp =>
      'Add pages from a .myday file. Nothing on this phone is deleted.';

  @override
  String get backupImportTitle => 'Import this backup?';

  @override
  String backupImportBody(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: 'No pages',
    );
    return '$_temp0 from $date. Pages you already have stay. If a page is in both, the newer version is kept.';
  }

  @override
  String get backupImportConfirm => 'Import';

  @override
  String backupImported(int added, int updated) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'Added $added pages. ',
      one: 'Added 1 page. ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      updated,
      locale: localeName,
      other: 'Updated $updated pages.',
      one: 'Updated 1 page.',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backupImportNothingNew =>
      'Your diary already has everything in this backup.';

  @override
  String get backupNotMyDay =>
      'This file isn\'t a MyDay backup, or it\'s damaged.';

  @override
  String get backupExportFailed => 'Couldn\'t make the backup. Try again.';

  @override
  String get backupImportFailed =>
      'Couldn\'t import the backup. Nothing was changed.';

  @override
  String get settingsAccount => 'Account and cloud backup';

  @override
  String get accountSignedOutTitle => 'Back up to the cloud';

  @override
  String get accountSignedOutBody =>
      'Sign in to back up your pages automatically and get them back on a new phone.';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String get accountNoName => 'Your account';

  @override
  String get accountWithGoogle => 'Signed in with Google';

  @override
  String get signInTitle => 'Keep your diary safe';

  @override
  String get signInBody =>
      'Sign in to back up your pages and get them back on a new phone. MyDay works without an account too.';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInSkip => 'Continue without account';

  @override
  String get signInPhotosNote =>
      'Photos aren\'t in the cloud backup yet. To keep them, use Export backup file on Profile.';

  @override
  String get signInFailed =>
      'Couldn\'t sign in. Check your connection and try again.';

  @override
  String get cloudBackupNever => 'Not backed up yet';

  @override
  String get cloudBackupRunning => 'Backing up…';

  @override
  String get cloudBackupFailed => 'Couldn\'t back up. Trying again soon.';

  @override
  String cloudBackupDone(String time) {
    return 'Last backup: $time';
  }

  @override
  String get cloudBackupNow => 'Back up now';

  @override
  String get cloudBackupAuto => 'Automatic backup';

  @override
  String get cloudBackupAutoHelp => 'After you write, when you\'re online';

  @override
  String get cloudBackupNoPhotos => 'Photos aren\'t in the cloud backup yet.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody =>
      'Your pages stay on this phone. Cloud backup stops until you sign in again.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'This deletes your MyDay account and the backup of your pages in the cloud. It can\'t be undone.\n\nThe pages on this phone stay here, and MyDay keeps working without an account. Google will ask you to confirm it\'s you.';

  @override
  String get deletingAccount => 'Deleting your account…';

  @override
  String get accountDeleted =>
      'Your account is deleted. Your pages are still on this phone.';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete your account. Check your connection and try again.';

  @override
  String get deleteAccountWrongAccount =>
      'That\'s a different Google account. Nothing was deleted. Try again with the account you signed in with.';

  @override
  String get tourSkip => 'Skip';

  @override
  String get tourNext => 'Next';

  @override
  String get tourStart => 'Start writing';

  @override
  String tourStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get tour1Title => 'Every day deserves a page';

  @override
  String get tour1Body =>
      'MyDay is your diary. Write a few lines or a whole page about your day, your way.';

  @override
  String get tour2Title => 'Start from a template';

  @override
  String get tour2Body =>
      'Pick one of 54 page designs, from gratitude lists to run logs, or start with a blank page.';

  @override
  String get tour3Title => 'Make each page yours';

  @override
  String get tour3Body =>
      'Choose the font, paper and colours, and add a cover and photos. Everything stays editable.';

  @override
  String get tour4Title => 'Share it, keep it safe';

  @override
  String get tour4Body =>
      'Turn a page into a story to share. Your pages stay on this phone, and you can sign in to back them up.';

  @override
  String get tourArtNote => 'Day 1';

  @override
  String get profileReplayTour => 'Replay welcome tour';

  @override
  String get tipNewPage => 'Tap here to write your first page.';

  @override
  String get tipFont => 'Tap here to change the font, size and ink colour.';

  @override
  String get tipSaved =>
      'Saved. Every change is kept as you write, so there\'s no Save button.';

  @override
  String get tipShare => 'Share this page as a story, or save it to Photos.';

  @override
  String get tipGotIt => 'Got it';

  @override
  String get tipSkip => 'Skip tips';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get crashReportsSetting => 'Send crash reports';

  @override
  String get crashReportsSettingHelp =>
      'Helps fix problems. Reports never include your pages, photos or name.';

  @override
  String get appLockSetting => 'App lock';

  @override
  String get appLockSettingHelp =>
      'Ask for Face ID, fingerprint or your phone\'s passcode to open MyDay';

  @override
  String get appLockNotSetUp =>
      'Set up a passcode on your phone first, then turn on app lock.';

  @override
  String get appLockTurnOnReason => 'Turn on app lock for MyDay';

  @override
  String get appLockTurnOffReason => 'Turn off app lock for MyDay';

  @override
  String get appLockReason => 'Unlock your diary';

  @override
  String get appLockTitle => 'MyDay is locked';

  @override
  String get appLockBody => 'Your diary is private. Unlock to keep writing.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockLockedOut =>
      'Too many tries. Unlock your phone, then try again.';

  @override
  String get appLockFailed => 'Couldn\'t unlock. Try again.';

  @override
  String get cropPhotoTitle => 'Crop photo';

  @override
  String get photoCrop => 'Crop or rotate';

  @override
  String get photoReplace => 'Replace photo';
}
