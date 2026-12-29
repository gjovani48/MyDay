import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MyDay'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get tabJournal;

  /// No description provided for @tabTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get tabTemplates;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New page'**
  String get newEntry;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1-day streak} other{{count}-day streak}}'**
  String streakDays(int count);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @homeDateLine.
  ///
  /// In en, this message translates to:
  /// **'{date} · Day {day}'**
  String homeDateLine(String date, int day);

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Every day deserves a page.'**
  String get tagline;

  /// No description provided for @dayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dayNumber(int day);

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'p. {page}'**
  String pageNumber(int page);

  /// No description provided for @ofSevenDays.
  ///
  /// In en, this message translates to:
  /// **'of 7 days'**
  String get ofSevenDays;

  /// No description provided for @weekSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count} of 7 days written this week'**
  String weekSemantics(int count);

  /// No description provided for @weekRising.
  ///
  /// In en, this message translates to:
  /// **'Your week is rising'**
  String get weekRising;

  /// No description provided for @weekNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Write today to start your week'**
  String get weekNotStarted;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @todaysPages.
  ///
  /// In en, this message translates to:
  /// **'Today\'s pages'**
  String get todaysPages;

  /// No description provided for @progressOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String progressOf(int done, int total);

  /// No description provided for @writtenAt.
  ///
  /// In en, this message translates to:
  /// **'{group} · {time}'**
  String writtenAt(String group, String time);

  /// No description provided for @recentPages.
  ///
  /// In en, this message translates to:
  /// **'Recent pages'**
  String get recentPages;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your first page is waiting'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'It only takes a minute.'**
  String get homeEmptyBody;

  /// No description provided for @startWriting.
  ///
  /// In en, this message translates to:
  /// **'Start writing'**
  String get startWriting;

  /// No description provided for @untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// No description provided for @noWordsYet.
  ///
  /// In en, this message translates to:
  /// **'No words yet'**
  String get noWordsYet;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get loadError;

  /// No description provided for @mood1.
  ///
  /// In en, this message translates to:
  /// **'Awful'**
  String get mood1;

  /// No description provided for @mood2.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get mood2;

  /// No description provided for @mood3.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get mood3;

  /// No description provided for @mood4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get mood4;

  /// No description provided for @mood5.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get mood5;

  /// No description provided for @addMood.
  ///
  /// In en, this message translates to:
  /// **'Add mood'**
  String get addMood;

  /// No description provided for @moodPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'How did today feel?'**
  String get moodPickerTitle;

  /// No description provided for @moodSemantics.
  ///
  /// In en, this message translates to:
  /// **'Mood: {mood}'**
  String moodSemantics(String mood);

  /// No description provided for @clearMood.
  ///
  /// In en, this message translates to:
  /// **'Clear mood'**
  String get clearMood;

  /// No description provided for @editorTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get editorTitleHint;

  /// No description provided for @editorBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Write about your day…'**
  String get editorBodyHint;

  /// No description provided for @editorAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Write here…'**
  String get editorAnswerHint;

  /// No description provided for @editorHeadingHint.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get editorHeadingHint;

  /// No description provided for @editorChecklistHint.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get editorChecklistHint;

  /// No description provided for @editorRatingHint.
  ///
  /// In en, this message translates to:
  /// **'What are you rating?'**
  String get editorRatingHint;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save'**
  String get saveFailed;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @changeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get changeDate;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete page'**
  String get deleteEntry;

  /// No description provided for @deleteEntryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this page?'**
  String get deleteEntryConfirmTitle;

  /// No description provided for @deleteEntryConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from your diary.'**
  String get deleteEntryConfirmBody;

  /// No description provided for @pageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Page deleted'**
  String get pageDeleted;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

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

  /// No description provided for @addBlock.
  ///
  /// In en, this message translates to:
  /// **'Add block'**
  String get addBlock;

  /// No description provided for @blockParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get blockParagraph;

  /// No description provided for @blockHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get blockHeading;

  /// No description provided for @blockChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get blockChecklist;

  /// No description provided for @blockRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get blockRating;

  /// No description provided for @blockDivider.
  ///
  /// In en, this message translates to:
  /// **'Divider'**
  String get blockDivider;

  /// No description provided for @blockNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get blockNumbers;

  /// No description provided for @blockTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get blockTable;

  /// No description provided for @statLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get statLabelHint;

  /// No description provided for @addNumber.
  ///
  /// In en, this message translates to:
  /// **'Add number'**
  String get addNumber;

  /// No description provided for @removeLastNumber.
  ///
  /// In en, this message translates to:
  /// **'Remove last number'**
  String get removeLastNumber;

  /// No description provided for @tableColumnHint.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get tableColumnHint;

  /// No description provided for @addRow.
  ///
  /// In en, this message translates to:
  /// **'Add row'**
  String get addRow;

  /// No description provided for @removeLastRow.
  ///
  /// In en, this message translates to:
  /// **'Remove last row'**
  String get removeLastRow;

  /// No description provided for @hourAsleep.
  ///
  /// In en, this message translates to:
  /// **'Asleep'**
  String get hourAsleep;

  /// No description provided for @hourBright.
  ///
  /// In en, this message translates to:
  /// **'Bright'**
  String get hourBright;

  /// No description provided for @hourCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get hourCalm;

  /// No description provided for @hourFocused.
  ///
  /// In en, this message translates to:
  /// **'Focused'**
  String get hourFocused;

  /// No description provided for @hourLoved.
  ///
  /// In en, this message translates to:
  /// **'Loved'**
  String get hourLoved;

  /// No description provided for @hourWindingDown.
  ///
  /// In en, this message translates to:
  /// **'Winding down'**
  String get hourWindingDown;

  /// No description provided for @hourNone.
  ///
  /// In en, this message translates to:
  /// **'not coloured'**
  String get hourNone;

  /// No description provided for @hourSemantics.
  ///
  /// In en, this message translates to:
  /// **'{hour}:00, {mood}'**
  String hourSemantics(int hour, String mood);

  /// No description provided for @blockOptions.
  ///
  /// In en, this message translates to:
  /// **'Block options'**
  String get blockOptions;

  /// No description provided for @blockMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get blockMoveUp;

  /// No description provided for @blockMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get blockMoveDown;

  /// No description provided for @blockRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get blockRemove;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @photoCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a caption'**
  String get photoCaptionHint;

  /// No description provided for @photoFullWidth.
  ///
  /// In en, this message translates to:
  /// **'Full width'**
  String get photoFullWidth;

  /// No description provided for @photoHalfWidth.
  ///
  /// In en, this message translates to:
  /// **'Half width'**
  String get photoHalfWidth;

  /// No description provided for @photoNextFrame.
  ///
  /// In en, this message translates to:
  /// **'Change frame'**
  String get photoNextFrame;

  /// No description provided for @photoError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add the photo. Check that MyDay is allowed to use your camera and photos in your phone\'s settings.'**
  String get photoError;

  /// No description provided for @fromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get fromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @noPhotosYet.
  ///
  /// In en, this message translates to:
  /// **'Photos you add appear between your paragraphs.'**
  String get noPhotosYet;

  /// No description provided for @tabFont.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get tabFont;

  /// No description provided for @tabBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get tabBackground;

  /// No description provided for @tabCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get tabCover;

  /// No description provided for @tabPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get tabPhotos;

  /// No description provided for @fontAndInk.
  ///
  /// In en, this message translates to:
  /// **'Font and ink'**
  String get fontAndInk;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get fontSize;

  /// No description provided for @inkColor.
  ///
  /// In en, this message translates to:
  /// **'Ink colour'**
  String get inkColor;

  /// No description provided for @saveDefaultStyle.
  ///
  /// In en, this message translates to:
  /// **'Save as my default style'**
  String get saveDefaultStyle;

  /// No description provided for @isDefaultStyle.
  ///
  /// In en, this message translates to:
  /// **'This is your default style'**
  String get isDefaultStyle;

  /// No description provided for @saveDefaultStyleHelp.
  ///
  /// In en, this message translates to:
  /// **'New blank pages start with this font, size, ink, background and cover frame. Templates keep their own look.'**
  String get saveDefaultStyleHelp;

  /// No description provided for @defaultStyleSetting.
  ///
  /// In en, this message translates to:
  /// **'Default page style'**
  String get defaultStyleSetting;

  /// No description provided for @defaultStyleSettingHelp.
  ///
  /// In en, this message translates to:
  /// **'New blank pages use the style you saved.'**
  String get defaultStyleSettingHelp;

  /// No description provided for @defaultStyleReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get defaultStyleReset;

  /// No description provided for @defaultStyleWasReset.
  ///
  /// In en, this message translates to:
  /// **'Blank pages use MyDay\'s style again.'**
  String get defaultStyleWasReset;

  /// No description provided for @inkHelp.
  ///
  /// In en, this message translates to:
  /// **'Only inks that are easy to read on this background are shown.'**
  String get inkHelp;

  /// No description provided for @backgroundColors.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get backgroundColors;

  /// No description provided for @backgroundGradients.
  ///
  /// In en, this message translates to:
  /// **'Gradients'**
  String get backgroundGradients;

  /// No description provided for @backgroundPapers.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get backgroundPapers;

  /// No description provided for @backgroundDesigns.
  ///
  /// In en, this message translates to:
  /// **'Designs'**
  String get backgroundDesigns;

  /// No description provided for @backgroundPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get backgroundPhoto;

  /// No description provided for @coverChange.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get coverChange;

  /// No description provided for @coverReposition.
  ///
  /// In en, this message translates to:
  /// **'Move and zoom'**
  String get coverReposition;

  /// No description provided for @coverRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove cover'**
  String get coverRemove;

  /// No description provided for @coverFrame.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get coverFrame;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover photo'**
  String get coverPhoto;

  /// No description provided for @coverFull.
  ///
  /// In en, this message translates to:
  /// **'Edge to edge'**
  String get coverFull;

  /// No description provided for @coverRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get coverRounded;

  /// No description provided for @coverPolaroid.
  ///
  /// In en, this message translates to:
  /// **'Polaroid'**
  String get coverPolaroid;

  /// No description provided for @swatchInk.
  ///
  /// In en, this message translates to:
  /// **'Ink'**
  String get swatchInk;

  /// No description provided for @swatchBrick.
  ///
  /// In en, this message translates to:
  /// **'Brick'**
  String get swatchBrick;

  /// No description provided for @swatchNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get swatchNavy;

  /// No description provided for @swatchForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get swatchForest;

  /// No description provided for @swatchPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get swatchPlum;

  /// No description provided for @swatchBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get swatchBrown;

  /// No description provided for @swatchCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get swatchCream;

  /// No description provided for @swatchButter.
  ///
  /// In en, this message translates to:
  /// **'Butter'**
  String get swatchButter;

  /// No description provided for @swatchBlush.
  ///
  /// In en, this message translates to:
  /// **'Blush'**
  String get swatchBlush;

  /// No description provided for @swatchMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get swatchMint;

  /// No description provided for @swatchSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get swatchSky;

  /// No description provided for @swatchLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get swatchLavender;

  /// No description provided for @swatchNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get swatchNight;

  /// No description provided for @swatchWine.
  ///
  /// In en, this message translates to:
  /// **'Wine'**
  String get swatchWine;

  /// No description provided for @swatchSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get swatchSunset;

  /// No description provided for @swatchDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get swatchDawn;

  /// No description provided for @swatchMeadow.
  ///
  /// In en, this message translates to:
  /// **'Meadow'**
  String get swatchMeadow;

  /// No description provided for @swatchOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get swatchOcean;

  /// No description provided for @swatchLilac.
  ///
  /// In en, this message translates to:
  /// **'Lilac'**
  String get swatchLilac;

  /// No description provided for @swatchMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get swatchMidnight;

  /// No description provided for @paperLined.
  ///
  /// In en, this message translates to:
  /// **'Lined'**
  String get paperLined;

  /// No description provided for @paperDotted.
  ///
  /// In en, this message translates to:
  /// **'Dotted'**
  String get paperDotted;

  /// No description provided for @paperGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get paperGrid;

  /// No description provided for @paperKraft.
  ///
  /// In en, this message translates to:
  /// **'Kraft'**
  String get paperKraft;

  /// No description provided for @shareStory.
  ///
  /// In en, this message translates to:
  /// **'Share as a story'**
  String get shareStory;

  /// No description provided for @storyDayStamp.
  ///
  /// In en, this message translates to:
  /// **'DAY'**
  String get storyDayStamp;

  /// No description provided for @storyCoverAndQuote.
  ///
  /// In en, this message translates to:
  /// **'Cover and quote'**
  String get storyCoverAndQuote;

  /// No description provided for @storyFullPage.
  ///
  /// In en, this message translates to:
  /// **'Full page'**
  String get storyFullPage;

  /// No description provided for @storyCollage.
  ///
  /// In en, this message translates to:
  /// **'Photo collage'**
  String get storyCollage;

  /// No description provided for @storyPreviewOf.
  ///
  /// In en, this message translates to:
  /// **'Story preview, {layout}'**
  String storyPreviewOf(String layout);

  /// No description provided for @storyDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get storyDate;

  /// No description provided for @storyMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get storyMood;

  /// No description provided for @storyTag.
  ///
  /// In en, this message translates to:
  /// **'MyDay tag'**
  String get storyTag;

  /// No description provided for @storyNextQuote.
  ///
  /// In en, this message translates to:
  /// **'Another quote'**
  String get storyNextQuote;

  /// No description provided for @storySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get storySave;

  /// No description provided for @storyShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get storyShare;

  /// No description provided for @storySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to Photos'**
  String get storySaved;

  /// No description provided for @storyNoAccess.
  ///
  /// In en, this message translates to:
  /// **'MyDay isn\'t allowed to add to your photos. You can change this in your phone\'s settings.'**
  String get storyNoAccess;

  /// No description provided for @storyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the story. Please try again.'**
  String get storyFailed;

  /// No description provided for @templatePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a page'**
  String get templatePickerTitle;

  /// No description provided for @templatePickerHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a template or start blank.'**
  String get templatePickerHint;

  /// No description provided for @templateNote.
  ///
  /// In en, this message translates to:
  /// **'{count} ways\nto begin'**
  String templateNote(int count);

  /// No description provided for @recentlyUsedTemplates.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get recentlyUsedTemplates;

  /// No description provided for @allTemplates.
  ///
  /// In en, this message translates to:
  /// **'All templates'**
  String get allTemplates;

  /// No description provided for @blankPage.
  ///
  /// In en, this message translates to:
  /// **'Blank page'**
  String get blankPage;

  /// No description provided for @blankPageHint.
  ///
  /// In en, this message translates to:
  /// **'Your default style, nothing else'**
  String get blankPageHint;

  /// No description provided for @useThisTemplate.
  ///
  /// In en, this message translates to:
  /// **'Use this template'**
  String get useThisTemplate;

  /// No description provided for @groupAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get groupAll;

  /// No description provided for @groupEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get groupEveryday;

  /// No description provided for @groupFeelings.
  ///
  /// In en, this message translates to:
  /// **'Feelings'**
  String get groupFeelings;

  /// No description provided for @groupAdventures.
  ///
  /// In en, this message translates to:
  /// **'Adventures'**
  String get groupAdventures;

  /// No description provided for @groupGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get groupGrowth;

  /// No description provided for @groupMoments.
  ///
  /// In en, this message translates to:
  /// **'Moments'**
  String get groupMoments;

  /// No description provided for @groupLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get groupLife;

  /// No description provided for @groupPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get groupPremium;

  /// No description provided for @premiumHint.
  ///
  /// In en, this message translates to:
  /// **'Designed pages, made to be shared.'**
  String get premiumHint;

  /// No description provided for @tagStoryReady.
  ///
  /// In en, this message translates to:
  /// **'Story-ready'**
  String get tagStoryReady;

  /// No description provided for @tagMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get tagMinimal;

  /// No description provided for @tagMoody.
  ///
  /// In en, this message translates to:
  /// **'Moody'**
  String get tagMoody;

  /// No description provided for @tagPlayful.
  ///
  /// In en, this message translates to:
  /// **'Playful'**
  String get tagPlayful;

  /// No description provided for @checklistItemDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get checklistItemDone;

  /// No description provided for @addChecklistItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addChecklistItem;

  /// No description provided for @removeChecklistItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get removeChecklistItem;

  /// No description provided for @ratingValue.
  ///
  /// In en, this message translates to:
  /// **'{value} of 5'**
  String ratingValue(int value);

  /// No description provided for @setRating.
  ///
  /// In en, this message translates to:
  /// **'Rate {value} of 5'**
  String setRating(int value);

  /// No description provided for @pagesThisYear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pages yet this year} =1{1 page this year} other{{count} pages this year}}'**
  String pagesThisYear(int count);

  /// No description provided for @openMonth.
  ///
  /// In en, this message translates to:
  /// **'Open month calendar'**
  String get openMonth;

  /// No description provided for @journalNote.
  ///
  /// In en, this message translates to:
  /// **'Good\nday :)'**
  String get journalNote;

  /// No description provided for @photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String photoCount(int count);

  /// No description provided for @readMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min read'**
  String readMinutes(int count);

  /// No description provided for @previousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get previousWeek;

  /// No description provided for @nextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get nextWeek;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @nothingWrittenThisDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing written on this day'**
  String get nothingWrittenThisDay;

  /// No description provided for @writeAboutThisDay.
  ///
  /// In en, this message translates to:
  /// **'Write about this day'**
  String get writeAboutThisDay;

  /// No description provided for @dayPageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no pages} =1{1 page} other{{count} pages}}'**
  String dayPageCount(int count);

  /// No description provided for @dayHasPage.
  ///
  /// In en, this message translates to:
  /// **'has a page'**
  String get dayHasPage;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search your diary'**
  String get searchHint;

  /// No description provided for @searchPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search by word, or filter by mood or month.'**
  String get searchPrompt;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No pages match'**
  String get searchNoResults;

  /// No description provided for @anyMonth.
  ///
  /// In en, this message translates to:
  /// **'Any month'**
  String get anyMonth;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourNameHint.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get yourNameHint;

  /// No description provided for @yourNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Used in your greeting. It stays on this phone.'**
  String get yourNameHelp;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About MyDay'**
  String get settingsAbout;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A personal diary. Your pages stay on this phone, and in your own cloud backup if you sign in.'**
  String get aboutBody;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get settingsBackup;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup file'**
  String get backupExport;

  /// No description provided for @backupExportHelp.
  ///
  /// In en, this message translates to:
  /// **'All your pages and photos in one .myday file. Keep it in Files or send it to yourself.'**
  String get backupExportHelp;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup file'**
  String get backupImport;

  /// No description provided for @backupImportHelp.
  ///
  /// In en, this message translates to:
  /// **'Add pages from a .myday file. Nothing on this phone is deleted.'**
  String get backupImportHelp;

  /// No description provided for @backupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import this backup?'**
  String get backupImportTitle;

  /// No description provided for @backupImportBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pages} =1{1 page} other{{count} pages}} from {date}. Pages you already have stay. If a page is in both, the newer version is kept.'**
  String backupImportBody(int count, String date);

  /// No description provided for @backupImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get backupImportConfirm;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'{added, plural, =0{} =1{Added 1 page. } other{Added {added} pages. }}{updated, plural, =0{} =1{Updated 1 page.} other{Updated {updated} pages.}}'**
  String backupImported(int added, int updated);

  /// No description provided for @backupImportNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Your diary already has everything in this backup.'**
  String get backupImportNothingNew;

  /// No description provided for @backupNotMyDay.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a MyDay backup, or it\'s damaged.'**
  String get backupNotMyDay;

  /// No description provided for @backupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make the backup. Try again.'**
  String get backupExportFailed;

  /// No description provided for @backupImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import the backup. Nothing was changed.'**
  String get backupImportFailed;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account and cloud backup'**
  String get settingsAccount;

  /// No description provided for @accountSignedOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up to the cloud'**
  String get accountSignedOutTitle;

  /// No description provided for @accountSignedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your pages automatically and get them back on a new phone.'**
  String get accountSignedOutBody;

  /// No description provided for @accountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignIn;

  /// No description provided for @accountNoName.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get accountNoName;

  /// No description provided for @accountWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Signed in with Google'**
  String get accountWithGoogle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your diary safe'**
  String get signInTitle;

  /// No description provided for @signInBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your pages and get them back on a new phone. MyDay works without an account too.'**
  String get signInBody;

  /// No description provided for @signInGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInGoogle;

  /// No description provided for @signInSkip.
  ///
  /// In en, this message translates to:
  /// **'Continue without account'**
  String get signInSkip;

  /// No description provided for @signInPhotosNote.
  ///
  /// In en, this message translates to:
  /// **'Photos aren\'t in the cloud backup yet. To keep them, use Export backup file on Profile.'**
  String get signInPhotosNote;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Check your connection and try again.'**
  String get signInFailed;

  /// No description provided for @cloudBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Not backed up yet'**
  String get cloudBackupNever;

  /// No description provided for @cloudBackupRunning.
  ///
  /// In en, this message translates to:
  /// **'Backing up…'**
  String get cloudBackupRunning;

  /// No description provided for @cloudBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t back up. Trying again soon.'**
  String get cloudBackupFailed;

  /// No description provided for @cloudBackupDone.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {time}'**
  String cloudBackupDone(String time);

  /// No description provided for @cloudBackupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get cloudBackupNow;

  /// No description provided for @cloudBackupAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get cloudBackupAuto;

  /// No description provided for @cloudBackupAutoHelp.
  ///
  /// In en, this message translates to:
  /// **'After you write, when you\'re online'**
  String get cloudBackupAutoHelp;

  /// No description provided for @cloudBackupNoPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos aren\'t in the cloud backup yet.'**
  String get cloudBackupNoPhotos;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your pages stay on this phone. Cloud backup stops until you sign in again.'**
  String get signOutBody;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes your MyDay account and the backup of your pages in the cloud. It can\'t be undone.\n\nThe pages on this phone stay here, and MyDay keeps working without an account. Google will ask you to confirm it\'s you.'**
  String get deleteAccountBody;

  /// No description provided for @deletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get deletingAccount;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account is deleted. Your pages are still on this phone.'**
  String get accountDeleted;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Check your connection and try again.'**
  String get deleteAccountFailed;

  /// No description provided for @deleteAccountWrongAccount.
  ///
  /// In en, this message translates to:
  /// **'That\'s a different Google account. Nothing was deleted. Try again with the account you signed in with.'**
  String get deleteAccountWrongAccount;

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'Start writing'**
  String get tourStart;

  /// No description provided for @tourStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String tourStep(int step, int total);

  /// No description provided for @tour1Title.
  ///
  /// In en, this message translates to:
  /// **'Every day deserves a page'**
  String get tour1Title;

  /// No description provided for @tour1Body.
  ///
  /// In en, this message translates to:
  /// **'MyDay is your diary. Write a few lines or a whole page about your day, your way.'**
  String get tour1Body;

  /// No description provided for @tour2Title.
  ///
  /// In en, this message translates to:
  /// **'Start from a template'**
  String get tour2Title;

  /// No description provided for @tour2Body.
  ///
  /// In en, this message translates to:
  /// **'Pick one of 54 page designs, from gratitude lists to run logs, or start with a blank page.'**
  String get tour2Body;

  /// No description provided for @tour3Title.
  ///
  /// In en, this message translates to:
  /// **'Make each page yours'**
  String get tour3Title;

  /// No description provided for @tour3Body.
  ///
  /// In en, this message translates to:
  /// **'Choose the font, paper and colours, and add a cover and photos. Everything stays editable.'**
  String get tour3Body;

  /// No description provided for @tour4Title.
  ///
  /// In en, this message translates to:
  /// **'Share it, keep it safe'**
  String get tour4Title;

  /// No description provided for @tour4Body.
  ///
  /// In en, this message translates to:
  /// **'Turn a page into a story to share. Your pages stay on this phone, and you can sign in to back them up.'**
  String get tour4Body;

  /// No description provided for @tourArtNote.
  ///
  /// In en, this message translates to:
  /// **'Day 1'**
  String get tourArtNote;

  /// No description provided for @profileReplayTour.
  ///
  /// In en, this message translates to:
  /// **'Replay welcome tour'**
  String get profileReplayTour;

  /// No description provided for @tipNewPage.
  ///
  /// In en, this message translates to:
  /// **'Tap here to write your first page.'**
  String get tipNewPage;

  /// No description provided for @tipFont.
  ///
  /// In en, this message translates to:
  /// **'Tap here to change the font, size and ink colour.'**
  String get tipFont;

  /// No description provided for @tipSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Every change is kept as you write, so there\'s no Save button.'**
  String get tipSaved;

  /// No description provided for @tipShare.
  ///
  /// In en, this message translates to:
  /// **'Share this page as a story, or save it to Photos.'**
  String get tipShare;

  /// No description provided for @tipGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get tipGotIt;

  /// No description provided for @tipSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip tips'**
  String get tipSkip;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @crashReportsSetting.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get crashReportsSetting;

  /// No description provided for @crashReportsSettingHelp.
  ///
  /// In en, this message translates to:
  /// **'Helps fix problems. Reports never include your pages, photos or name.'**
  String get crashReportsSettingHelp;

  /// No description provided for @appLockSetting.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLockSetting;

  /// No description provided for @appLockSettingHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask for Face ID, fingerprint or your phone\'s passcode to open MyDay'**
  String get appLockSettingHelp;

  /// No description provided for @appLockNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up a passcode on your phone first, then turn on app lock.'**
  String get appLockNotSetUp;

  /// No description provided for @appLockTurnOnReason.
  ///
  /// In en, this message translates to:
  /// **'Turn on app lock for MyDay'**
  String get appLockTurnOnReason;

  /// No description provided for @appLockTurnOffReason.
  ///
  /// In en, this message translates to:
  /// **'Turn off app lock for MyDay'**
  String get appLockTurnOffReason;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock your diary'**
  String get appLockReason;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'MyDay is locked'**
  String get appLockTitle;

  /// No description provided for @appLockBody.
  ///
  /// In en, this message translates to:
  /// **'Your diary is private. Unlock to keep writing.'**
  String get appLockBody;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @appLockLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Unlock your phone, then try again.'**
  String get appLockLockedOut;

  /// No description provided for @appLockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unlock. Try again.'**
  String get appLockFailed;

  /// No description provided for @cropPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get cropPhotoTitle;

  /// No description provided for @photoCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop or rotate'**
  String get photoCrop;

  /// No description provided for @photoReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get photoReplace;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
