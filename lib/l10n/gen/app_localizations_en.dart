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
  String get inkHelp =>
      'Only inks that are easy to read on this background are shown.';

  @override
  String get backgroundColors => 'Colours';

  @override
  String get backgroundGradients => 'Gradients';

  @override
  String get backgroundPapers => 'Paper';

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
  String get blankPage => 'Blank page';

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
