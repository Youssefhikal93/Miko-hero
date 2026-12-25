import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_so.dart';
import 'app_localizations_sv.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('ar'),
    Locale('en'),
    Locale('so'),
    Locale('sv'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Iam - hero'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @library.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @createFirstStory.
  ///
  /// In en, this message translates to:
  /// **'Create a first story'**
  String get createFirstStory;

  /// No description provided for @profileIncompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'This castle needs a hero!'**
  String get profileIncompleteTitle;

  /// No description provided for @profileIncompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Add a child, and every story here will be about them.'**
  String get profileIncompleteBody;

  /// No description provided for @setUpProfile.
  ///
  /// In en, this message translates to:
  /// **'Add a profile'**
  String get setUpProfile;

  /// No description provided for @readingAs.
  ///
  /// In en, this message translates to:
  /// **'Reading as'**
  String get readingAs;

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

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get greetingNight;

  /// No description provided for @greetingDraftsWaiting.
  ///
  /// In en, this message translates to:
  /// **'New stories are waiting for a parent to read them.'**
  String get greetingDraftsWaiting;

  /// No description provided for @greetingCreateStory.
  ///
  /// In en, this message translates to:
  /// **'Tonight\'s story has not been written yet.'**
  String get greetingCreateStory;

  /// No description provided for @keepReading.
  ///
  /// In en, this message translates to:
  /// **'Keep reading'**
  String get keepReading;

  /// No description provided for @newStory.
  ///
  /// In en, this message translates to:
  /// **'New story'**
  String get newStory;

  /// No description provided for @readingBadgesEarned.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total}'**
  String readingBadgesEarned(int earned, int total);

  /// No description provided for @draftsWaitingForReview.
  ///
  /// In en, this message translates to:
  /// **'Drafts waiting for review: {count}'**
  String draftsWaitingForReview(int count);

  /// No description provided for @draftsWaitingHint.
  ///
  /// In en, this message translates to:
  /// **'Parent only · hidden from the shelf'**
  String get draftsWaitingHint;

  /// No description provided for @onTheShelf.
  ///
  /// In en, this message translates to:
  /// **'On the shelf'**
  String get onTheShelf;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit hero profile'**
  String get editProfile;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Hero profile'**
  String get profileTitle;

  /// No description provided for @profilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Hero profiles'**
  String get profilesTitle;

  /// No description provided for @profilesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add one private profile for each child who can star in a story.'**
  String get profilesSubtitle;

  /// No description provided for @addProfile.
  ///
  /// In en, this message translates to:
  /// **'Add profile'**
  String get addProfile;

  /// No description provided for @manageProfiles.
  ///
  /// In en, this message translates to:
  /// **'Manage hero profiles'**
  String get manageProfiles;

  /// No description provided for @profileCount.
  ///
  /// In en, this message translates to:
  /// **'Profiles: {count}'**
  String profileCount(int count);

  /// No description provided for @noProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'No hero profiles yet'**
  String get noProfilesTitle;

  /// No description provided for @noProfilesBody.
  ///
  /// In en, this message translates to:
  /// **'Add the first child profile to start creating personalized stories.'**
  String get noProfilesBody;

  /// No description provided for @profileIntro.
  ///
  /// In en, this message translates to:
  /// **'This child\'s information stays on this device and is never committed to the app\'s source code.'**
  String get profileIntro;

  /// No description provided for @childName.
  ///
  /// In en, this message translates to:
  /// **'Child\'s name'**
  String get childName;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @genderTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this hero a girl or a boy?'**
  String get genderTitle;

  /// No description provided for @girl.
  ///
  /// In en, this message translates to:
  /// **'Girl'**
  String get girl;

  /// No description provided for @boy.
  ///
  /// In en, this message translates to:
  /// **'Boy'**
  String get boy;

  /// No description provided for @genderRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose Girl or Boy.'**
  String get genderRequired;

  /// No description provided for @genderNotSet.
  ///
  /// In en, this message translates to:
  /// **'Girl/Boy not selected'**
  String get genderNotSet;

  /// No description provided for @referencePhoto.
  ///
  /// In en, this message translates to:
  /// **'Reference photo'**
  String get referencePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get choosePhoto;

  /// No description provided for @replacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get replacePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get saveProfile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the child\'s name.'**
  String get nameRequired;

  /// No description provided for @ageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an age from 1 to 17.'**
  String get ageInvalid;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get birthDate;

  /// No description provided for @chooseBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Choose birth date'**
  String get chooseBirthDate;

  /// No description provided for @changeBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get changeBirthDate;

  /// No description provided for @birthDateHelper.
  ///
  /// In en, this message translates to:
  /// **'The age used in stories updates itself every birthday.'**
  String get birthDateHelper;

  /// No description provided for @birthDateLegacyAge.
  ///
  /// In en, this message translates to:
  /// **'Saved age: {age}. Choose a birth date so it stays correct.'**
  String birthDateLegacyAge(int age);

  /// No description provided for @birthDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the child\'s birth date.'**
  String get birthDateRequired;

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo smaller than 2 MB.'**
  String get photoTooLarge;

  /// No description provided for @photoReadFailed.
  ///
  /// In en, this message translates to:
  /// **'The selected photo could not be read.'**
  String get photoReadFailed;

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a reference photo.'**
  String get photoRequired;

  /// No description provided for @createStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New story'**
  String get createStoryTitle;

  /// No description provided for @whoIsTheHero.
  ///
  /// In en, this message translates to:
  /// **'Who is the hero'**
  String get whoIsTheHero;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @heroAgeGender.
  ///
  /// In en, this message translates to:
  /// **'{age} · {gender}'**
  String heroAgeGender(int age, String gender);

  /// No description provided for @whatHappens.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get whatHappens;

  /// No description provided for @lessonHint.
  ///
  /// In en, this message translates to:
  /// **'And the lesson it teaches'**
  String get lessonHint;

  /// No description provided for @howLong.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get howLong;

  /// No description provided for @pages.
  ///
  /// In en, this message translates to:
  /// **'pages'**
  String get pages;

  /// No description provided for @textPerPage.
  ///
  /// In en, this message translates to:
  /// **'Words on each page'**
  String get textPerPage;

  /// No description provided for @textLittle.
  ///
  /// In en, this message translates to:
  /// **'A little'**
  String get textLittle;

  /// No description provided for @textSome.
  ///
  /// In en, this message translates to:
  /// **'Some'**
  String get textSome;

  /// No description provided for @textLots.
  ///
  /// In en, this message translates to:
  /// **'A lot'**
  String get textLots;

  /// No description provided for @sentencesPerPage.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} sentences'**
  String sentencesPerPage(int min, int max);

  /// No description provided for @storyMood.
  ///
  /// In en, this message translates to:
  /// **'How it feels'**
  String get storyMood;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @moodCheerful.
  ///
  /// In en, this message translates to:
  /// **'Cheerful'**
  String get moodCheerful;

  /// No description provided for @moodAdventurous.
  ///
  /// In en, this message translates to:
  /// **'Adventurous'**
  String get moodAdventurous;

  /// No description provided for @readingMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{About one minute to read} other{About {count} minutes to read}}'**
  String readingMinutes(int count);

  /// No description provided for @storyMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'A real moment (optional)'**
  String get storyMemoryTitle;

  /// No description provided for @storyMemoryIntro.
  ///
  /// In en, this message translates to:
  /// **'These words are sent with the story. If you choose saved people, you are asked first whether their photos may be sent too.'**
  String get storyMemoryIntro;

  /// No description provided for @storyMemoryEvent.
  ///
  /// In en, this message translates to:
  /// **'A real event'**
  String get storyMemoryEvent;

  /// No description provided for @storyMemoryEventHint.
  ///
  /// In en, this message translates to:
  /// **'The first day of school'**
  String get storyMemoryEventHint;

  /// No description provided for @storyMemoryObject.
  ///
  /// In en, this message translates to:
  /// **'A favourite thing'**
  String get storyMemoryObject;

  /// No description provided for @storyMemoryObjectHint.
  ///
  /// In en, this message translates to:
  /// **'A red backpack'**
  String get storyMemoryObjectHint;

  /// No description provided for @personRoleMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get personRoleMother;

  /// No description provided for @personRoleFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get personRoleFather;

  /// No description provided for @personRoleSister.
  ///
  /// In en, this message translates to:
  /// **'Sister'**
  String get personRoleSister;

  /// No description provided for @personRoleBrother.
  ///
  /// In en, this message translates to:
  /// **'Brother'**
  String get personRoleBrother;

  /// No description provided for @personRoleGrandmother.
  ///
  /// In en, this message translates to:
  /// **'Grandmother'**
  String get personRoleGrandmother;

  /// No description provided for @personRoleGrandfather.
  ///
  /// In en, this message translates to:
  /// **'Grandfather'**
  String get personRoleGrandfather;

  /// No description provided for @storyMemoryPeople.
  ///
  /// In en, this message translates to:
  /// **'Who comes along?'**
  String get storyMemoryPeople;

  /// No description provided for @storyMemoryName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get storyMemoryName;

  /// No description provided for @storyMemoryOthers.
  ///
  /// In en, this message translates to:
  /// **'Somebody else'**
  String get storyMemoryOthers;

  /// No description provided for @storyMemoryAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get storyMemoryAddPerson;

  /// No description provided for @storyMemoryRemovePerson.
  ///
  /// In en, this message translates to:
  /// **'Remove {role}'**
  String storyMemoryRemovePerson(String role);

  /// No description provided for @storyPersonAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get storyPersonAddPhoto;

  /// No description provided for @storyPersonAddPhotoOf.
  ///
  /// In en, this message translates to:
  /// **'Add photo of {name}'**
  String storyPersonAddPhotoOf(String name);

  /// No description provided for @storyPersonEdit.
  ///
  /// In en, this message translates to:
  /// **'Change {name}'**
  String storyPersonEdit(String name);

  /// No description provided for @storyPeopleFull.
  ///
  /// In en, this message translates to:
  /// **'{count} people can come along. {name} is saved for another story.'**
  String storyPeopleFull(int count, String name);

  /// No description provided for @personRoleFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get personRoleFriend;

  /// No description provided for @storyMemoryPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String storyMemoryPeopleCount(int count);

  /// No description provided for @storyMemoryPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Details sent with the story'**
  String get storyMemoryPreviewTitle;

  /// No description provided for @storyMemoryPreviewEvent.
  ///
  /// In en, this message translates to:
  /// **'Event: {event}'**
  String storyMemoryPreviewEvent(String event);

  /// No description provided for @storyMemoryPreviewObject.
  ///
  /// In en, this message translates to:
  /// **'Favourite thing: {object}'**
  String storyMemoryPreviewObject(String object);

  /// No description provided for @storyMemoryPreviewPerson.
  ///
  /// In en, this message translates to:
  /// **'{name}, {role}'**
  String storyMemoryPreviewPerson(String name, String role);

  /// No description provided for @birthdayBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Birthday book'**
  String get birthdayBookTitle;

  /// No description provided for @birthdayBookIntro.
  ///
  /// In en, this message translates to:
  /// **'A story that celebrates a birthday. Only the age and the highlights are sent. The dedication stays on this device.'**
  String get birthdayBookIntro;

  /// No description provided for @birthdayAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age being celebrated'**
  String get birthdayAgeLabel;

  /// No description provided for @birthdayAgeYears.
  ///
  /// In en, this message translates to:
  /// **'{age, plural, =1{1 year} other{{age} years}}'**
  String birthdayAgeYears(int age);

  /// No description provided for @birthdayYounger.
  ///
  /// In en, this message translates to:
  /// **'One year younger'**
  String get birthdayYounger;

  /// No description provided for @birthdayOlder.
  ///
  /// In en, this message translates to:
  /// **'One year older'**
  String get birthdayOlder;

  /// No description provided for @birthdayHighlightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Highlights of the year (up to 5)'**
  String get birthdayHighlightsTitle;

  /// No description provided for @birthdayHighlightLabel.
  ///
  /// In en, this message translates to:
  /// **'Highlight'**
  String get birthdayHighlightLabel;

  /// No description provided for @birthdayHighlightHint.
  ///
  /// In en, this message translates to:
  /// **'Learned to ride a bike'**
  String get birthdayHighlightHint;

  /// No description provided for @birthdayHighlightRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this highlight'**
  String get birthdayHighlightRemove;

  /// No description provided for @birthdayHighlightAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a highlight'**
  String get birthdayHighlightAdd;

  /// No description provided for @birthdayFromBooks.
  ///
  /// In en, this message translates to:
  /// **'From earlier books'**
  String get birthdayFromBooks;

  /// No description provided for @birthdayDedicationLabel.
  ///
  /// In en, this message translates to:
  /// **'Dedication (optional)'**
  String get birthdayDedicationLabel;

  /// No description provided for @birthdayDedicationHint.
  ///
  /// In en, this message translates to:
  /// **'Happy birthday from all of us'**
  String get birthdayDedicationHint;

  /// No description provided for @birthdayPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Birthday details sent with the story'**
  String get birthdayPreviewTitle;

  /// No description provided for @birthdayPreviewAge.
  ///
  /// In en, this message translates to:
  /// **'Celebrating age {age}'**
  String birthdayPreviewAge(int age);

  /// No description provided for @birthdayPreviewHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight: {text}'**
  String birthdayPreviewHighlight(String text);

  /// No description provided for @birthdayPreviewDedication.
  ///
  /// In en, this message translates to:
  /// **'Dedication, kept on this device: {text}'**
  String birthdayPreviewDedication(String text);

  /// No description provided for @lookAndLanguage.
  ///
  /// In en, this message translates to:
  /// **'Look and language'**
  String get lookAndLanguage;

  /// No description provided for @storyLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get storyLanguageEnglish;

  /// No description provided for @storyLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get storyLanguageArabic;

  /// No description provided for @storyLanguageSwedish.
  ///
  /// In en, this message translates to:
  /// **'Svenska'**
  String get storyLanguageSwedish;

  /// No description provided for @storyLanguageSomali.
  ///
  /// In en, this message translates to:
  /// **'Soomaali'**
  String get storyLanguageSomali;

  /// No description provided for @writeTheStory.
  ///
  /// In en, this message translates to:
  /// **'Write the story'**
  String get writeTheStory;

  /// No description provided for @demoGeneratorLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoGeneratorLabel;

  /// No description provided for @localAiGeneratorLabel.
  ///
  /// In en, this message translates to:
  /// **'Local AI'**
  String get localAiGeneratorLabel;

  /// No description provided for @profileSelectionRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose which child will be the hero.'**
  String get profileSelectionRequired;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Adventure theme'**
  String get theme;

  /// No description provided for @themeHint.
  ///
  /// In en, this message translates to:
  /// **'For example: a moon garden'**
  String get themeHint;

  /// No description provided for @moral.
  ///
  /// In en, this message translates to:
  /// **'Lesson or value'**
  String get moral;

  /// No description provided for @pictureBookStyle.
  ///
  /// In en, this message translates to:
  /// **'Picture book'**
  String get pictureBookStyle;

  /// No description provided for @watercolorStyle.
  ///
  /// In en, this message translates to:
  /// **'Watercolor'**
  String get watercolorStyle;

  /// No description provided for @threeDStyle.
  ///
  /// In en, this message translates to:
  /// **'Colorful 3D'**
  String get threeDStyle;

  /// No description provided for @classicWatercolorStyle.
  ///
  /// In en, this message translates to:
  /// **'Classic watercolor'**
  String get classicWatercolorStyle;

  /// No description provided for @paperCutoutStyle.
  ///
  /// In en, this message translates to:
  /// **'Paper cutout'**
  String get paperCutoutStyle;

  /// No description provided for @coloredPencilStyle.
  ///
  /// In en, this message translates to:
  /// **'Colored pencil'**
  String get coloredPencilStyle;

  /// No description provided for @cozy3dStyle.
  ///
  /// In en, this message translates to:
  /// **'Cozy 3D'**
  String get cozy3dStyle;

  /// No description provided for @scandinavianStyle.
  ///
  /// In en, this message translates to:
  /// **'Scandinavian'**
  String get scandinavianStyle;

  /// No description provided for @arabicStorybookStyle.
  ///
  /// In en, this message translates to:
  /// **'Arabic storybook'**
  String get arabicStorybookStyle;

  /// No description provided for @demoModeNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo mode creates a clearly marked sample story with no PC and no AI. Switch the story generator to Local AI in settings to write on your family PC.'**
  String get demoModeNotice;

  /// No description provided for @themeRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the adventure theme.'**
  String get themeRequired;

  /// No description provided for @moralRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a lesson or value.'**
  String get moralRequired;

  /// No description provided for @generatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Building the adventure'**
  String get generatingTitle;

  /// No description provided for @generatingBody.
  ///
  /// In en, this message translates to:
  /// **'Writing pages and preparing the private local book…'**
  String get generatingBody;

  /// No description provided for @storyCreated.
  ///
  /// In en, this message translates to:
  /// **'The story is ready'**
  String get storyCreated;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'The shelf'**
  String get libraryTitle;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this device'**
  String get librarySubtitle;

  /// No description provided for @libraryStoredWithPc.
  ///
  /// In en, this message translates to:
  /// **'Synced with the family PC'**
  String get libraryStoredWithPc;

  /// No description provided for @searchStoryTitles.
  ///
  /// In en, this message translates to:
  /// **'Search titles'**
  String get searchStoryTitles;

  /// No description provided for @clearStorySearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearStorySearch;

  /// No description provided for @emptyLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'The bookshelf is waiting'**
  String get emptyLibraryTitle;

  /// No description provided for @emptyLibraryBody.
  ///
  /// In en, this message translates to:
  /// **'Create a first adventure and it will appear here.'**
  String get emptyLibraryBody;

  /// No description provided for @openStory.
  ///
  /// In en, this message translates to:
  /// **'Open story'**
  String get openStory;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this story?'**
  String get deleteStoryTitle;

  /// No description provided for @deleteStoryBody.
  ///
  /// In en, this message translates to:
  /// **'The story will be permanently removed from this device.'**
  String get deleteStoryBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get confirmDelete;

  /// No description provided for @readStory.
  ///
  /// In en, this message translates to:
  /// **'Read story'**
  String get readStory;

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPage;

  /// No description provided for @pageProgress.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String pageProgress(int current, int total);

  /// No description provided for @readToMe.
  ///
  /// In en, this message translates to:
  /// **'Read to me'**
  String get readToMe;

  /// No description provided for @playNarration.
  ///
  /// In en, this message translates to:
  /// **'Play narration'**
  String get playNarration;

  /// No description provided for @pauseNarration.
  ///
  /// In en, this message translates to:
  /// **'Pause narration'**
  String get pauseNarration;

  /// No description provided for @resumeNarration.
  ///
  /// In en, this message translates to:
  /// **'Continue narration'**
  String get resumeNarration;

  /// No description provided for @stopNarration.
  ///
  /// In en, this message translates to:
  /// **'Stop narration'**
  String get stopNarration;

  /// No description provided for @narrationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No compatible voice is installed for this language.'**
  String get narrationUnavailable;

  /// No description provided for @narrationRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record your voice'**
  String get narrationRecordTitle;

  /// No description provided for @narrationRecordIntro.
  ///
  /// In en, this message translates to:
  /// **'Read each page aloud. Recordings stay on this device. They are never uploaded, printed in the PDF or saved in a story file.'**
  String get narrationRecordIntro;

  /// No description provided for @narrationRecordedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pages recorded yet} =1{1 page recorded} other{{count} pages recorded}}'**
  String narrationRecordedCount(int count);

  /// No description provided for @narrationRecordingNow.
  ///
  /// In en, this message translates to:
  /// **'Recording... {seconds} s'**
  String narrationRecordingNow(int seconds);

  /// No description provided for @narrationRecordReview.
  ///
  /// In en, this message translates to:
  /// **'Listen, then keep it or try again.'**
  String get narrationRecordReview;

  /// No description provided for @narrationRecordOutdated.
  ///
  /// In en, this message translates to:
  /// **'The page words changed. Record it again.'**
  String get narrationRecordOutdated;

  /// No description provided for @narrationRecordSaved.
  ///
  /// In en, this message translates to:
  /// **'Recorded. Your voice reads this page.'**
  String get narrationRecordSaved;

  /// No description provided for @narrationRecordNone.
  ///
  /// In en, this message translates to:
  /// **'No recording. The device voice reads this page.'**
  String get narrationRecordNone;

  /// No description provided for @narrationRecordStart.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get narrationRecordStart;

  /// No description provided for @narrationRecordReplace.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get narrationRecordReplace;

  /// No description provided for @narrationRecordStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get narrationRecordStop;

  /// No description provided for @narrationRecordKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get narrationRecordKeep;

  /// No description provided for @narrationRecordListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get narrationRecordListen;

  /// No description provided for @narrationRecordRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get narrationRecordRetry;

  /// No description provided for @narrationRecordDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get narrationRecordDelete;

  /// No description provided for @narrationRecordDenied.
  ///
  /// In en, this message translates to:
  /// **'The microphone is blocked. Allow it in the browser settings, then try again.'**
  String get narrationRecordDenied;

  /// No description provided for @narrationRecordNoMic.
  ///
  /// In en, this message translates to:
  /// **'No microphone was found on this device.'**
  String get narrationRecordNoMic;

  /// No description provided for @narrationRecordUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This browser cannot record here. Open the app in Safari, Chrome or Firefox over a secure link.'**
  String get narrationRecordUnsupported;

  /// No description provided for @narrationRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording did not work. Please try again.'**
  String get narrationRecordFailed;

  /// No description provided for @narrationRecordInterrupted.
  ///
  /// In en, this message translates to:
  /// **'The recording stopped because the app was no longer on screen. Please record this page again.'**
  String get narrationRecordInterrupted;

  /// No description provided for @narrationRecordSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be saved on this device.'**
  String get narrationRecordSaveFailed;

  /// No description provided for @narrationRecordEntry.
  ///
  /// In en, this message translates to:
  /// **'Record your voice'**
  String get narrationRecordEntry;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings and privacy'**
  String get settingsTitle;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Local and private'**
  String get privacyTitle;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'Profile details, photos, and stories stay in local device storage unless you manually export an encrypted backup. No analytics or paid cloud service is used.'**
  String get privacyBody;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all local data'**
  String get deleteAllData;

  /// No description provided for @deleteAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete everything?'**
  String get deleteAllTitle;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'All profiles, family members, photos, and stories will be permanently deleted from this device.'**
  String get deleteAllBody;

  /// No description provided for @allDataDeleted.
  ///
  /// In en, this message translates to:
  /// **'All local data was deleted'**
  String get allDataDeleted;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Iam - hero'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'A private family storybook. Stories are written by a local Ollama model and pictures are drawn by ComfyUI, both on your own PC.'**
  String get aboutBody;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @swedish.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get swedish;

  /// No description provided for @somali.
  ///
  /// In en, this message translates to:
  /// **'Somali'**
  String get somali;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO'**
  String get demoBadge;

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'{age} years old'**
  String yearsOld(int age);

  /// No description provided for @storyByHero.
  ///
  /// In en, this message translates to:
  /// **'An adventure starring {name}'**
  String storyByHero(String name);

  /// No description provided for @myKingdom.
  ///
  /// In en, this message translates to:
  /// **'My Kingdom'**
  String get myKingdom;

  /// No description provided for @kingdomTitle.
  ///
  /// In en, this message translates to:
  /// **'My Kingdom'**
  String get kingdomTitle;

  /// No description provided for @kingdomSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick your look and see your badges.'**
  String get kingdomSubtitle;

  /// No description provided for @activeHero.
  ///
  /// In en, this message translates to:
  /// **'Active hero'**
  String get activeHero;

  /// No description provided for @chooseHero.
  ///
  /// In en, this message translates to:
  /// **'Choose a child'**
  String get chooseHero;

  /// No description provided for @editHeroProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit name and profile'**
  String get editHeroProfile;

  /// No description provided for @addAnotherHero.
  ///
  /// In en, this message translates to:
  /// **'Add another hero'**
  String get addAnotherHero;

  /// No description provided for @parentSecurityTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent protection'**
  String get parentSecurityTitle;

  /// No description provided for @parentSecurityBody.
  ///
  /// In en, this message translates to:
  /// **'An optional local PIN protects profiles, My Kingdom, settings, and deletion. It is not a replacement for device security.'**
  String get parentSecurityBody;

  /// No description provided for @parentPin.
  ///
  /// In en, this message translates to:
  /// **'Parent PIN'**
  String get parentPin;

  /// No description provided for @parentPinConfigured.
  ///
  /// In en, this message translates to:
  /// **'A parent PIN is enabled on this device.'**
  String get parentPinConfigured;

  /// No description provided for @parentPinNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'No parent PIN is set. Parent controls are currently open.'**
  String get parentPinNotConfigured;

  /// No description provided for @setParentPin.
  ///
  /// In en, this message translates to:
  /// **'Set parent PIN'**
  String get setParentPin;

  /// No description provided for @newStoryReadFirst.
  ///
  /// In en, this message translates to:
  /// **'Read a book first'**
  String get newStoryReadFirst;

  /// No description provided for @newStoryReadFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to read a book!'**
  String get newStoryReadFirstTitle;

  /// No description provided for @newStoryReadFirstBody.
  ///
  /// In en, this message translates to:
  /// **'Some books are waiting for you. Read one, then make a new story.'**
  String get newStoryReadFirstBody;

  /// No description provided for @newStoryGrownUp.
  ///
  /// In en, this message translates to:
  /// **'A grown-up has a story to check'**
  String get newStoryGrownUp;

  /// No description provided for @newStoryGrownUpBody.
  ///
  /// In en, this message translates to:
  /// **'A new story is waiting for a grown-up to look at. Ask them, then come back.'**
  String get newStoryGrownUpBody;

  /// No description provided for @unreadLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Books to read before a new story'**
  String get unreadLimitTitle;

  /// No description provided for @unreadLimitBody.
  ///
  /// In en, this message translates to:
  /// **'A child with this many unread books reads one before making a new story.'**
  String get unreadLimitBody;

  /// No description provided for @unreadLimitValue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Off} one{1 unread book} other{{count} unread books}}'**
  String unreadLimitValue(int count);

  /// No description provided for @unreadLimitChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Unread books before a pause'**
  String get unreadLimitChooseTitle;

  /// No description provided for @unreadLimitNoPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a parent PIN first'**
  String get unreadLimitNoPinTitle;

  /// No description provided for @unreadLimitNoPinBody.
  ///
  /// In en, this message translates to:
  /// **'Only a parent should change this. Create a parent PIN on this page, then come back.'**
  String get unreadLimitNoPinBody;

  /// No description provided for @changeParentPin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changeParentPin;

  /// No description provided for @removeParentPin.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN'**
  String get removeParentPin;

  /// No description provided for @lockParentArea.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get lockParentArea;

  /// No description provided for @parentAreaLocked.
  ///
  /// In en, this message translates to:
  /// **'Parent area locked'**
  String get parentAreaLocked;

  /// No description provided for @enterParentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the local parent PIN to continue.'**
  String get enterParentPin;

  /// No description provided for @incorrectParentPin.
  ///
  /// In en, this message translates to:
  /// **'That PIN is incorrect.'**
  String get incorrectParentPin;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @newParentPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get newParentPin;

  /// No description provided for @confirmParentPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmParentPin;

  /// No description provided for @parentPinRequirements.
  ///
  /// In en, this message translates to:
  /// **'Use 4 to 8 digits.'**
  String get parentPinRequirements;

  /// No description provided for @parentPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs do not match.'**
  String get parentPinMismatch;

  /// No description provided for @saveParentPin.
  ///
  /// In en, this message translates to:
  /// **'Save PIN'**
  String get saveParentPin;

  /// No description provided for @parentPinSaved.
  ///
  /// In en, this message translates to:
  /// **'Parent PIN saved'**
  String get parentPinSaved;

  /// No description provided for @parentPinRemoved.
  ///
  /// In en, this message translates to:
  /// **'Parent PIN removed'**
  String get parentPinRemoved;

  /// No description provided for @removeParentPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove parent PIN?'**
  String get removeParentPinTitle;

  /// No description provided for @removeParentPinBody.
  ///
  /// In en, this message translates to:
  /// **'Parent controls will remain open on this device until a new PIN is set.'**
  String get removeParentPinBody;

  /// No description provided for @parentPinLockedSeconds.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s.'**
  String parentPinLockedSeconds(int seconds);

  /// No description provided for @parentPinLockedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {minutes} min.'**
  String parentPinLockedMinutes(int minutes);

  /// No description provided for @changeParentPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Change parent PIN'**
  String get changeParentPinTitle;

  /// No description provided for @currentParentPin.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get currentParentPin;

  /// No description provided for @parentPinChanged.
  ///
  /// In en, this message translates to:
  /// **'Parent PIN changed'**
  String get parentPinChanged;

  /// No description provided for @forgotParentPinBody.
  ///
  /// In en, this message translates to:
  /// **'There is no PIN recovery. If the PIN is forgotten, the only option is deleting all app data; an encrypted backup then restores the family content, because a backup never contains the PIN.'**
  String get forgotParentPinBody;

  /// No description provided for @encryptedBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup'**
  String get encryptedBackupTitle;

  /// No description provided for @encryptedBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Save a password-protected file and restore it on another device. The backup password is never stored, so keep it safe.'**
  String get encryptedBackupBody;

  /// No description provided for @exportEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get exportEncryptedBackup;

  /// No description provided for @restoreEncryptedBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get restoreEncryptedBackup;

  /// No description provided for @createBackupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a backup password'**
  String get createBackupPasswordTitle;

  /// No description provided for @enterBackupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the backup password'**
  String get enterBackupPasswordTitle;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPassword;

  /// No description provided for @confirmBackupPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm backup password'**
  String get confirmBackupPassword;

  /// No description provided for @backupPasswordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters. This password cannot be recovered.'**
  String get backupPasswordRequirements;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The backup passwords do not match.'**
  String get backupPasswordMismatch;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @backupReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup ready'**
  String get backupReadyTitle;

  /// No description provided for @backupReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Choose Download backup to save the encrypted file.'**
  String get backupReadyBody;

  /// No description provided for @downloadBackup.
  ///
  /// In en, this message translates to:
  /// **'Download backup'**
  String get downloadBackup;

  /// No description provided for @saveBackupDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save encrypted Iam - hero backup'**
  String get saveBackupDialogTitle;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup saved'**
  String get backupSaved;

  /// No description provided for @restoreFileName.
  ///
  /// In en, this message translates to:
  /// **'Selected file: {name}'**
  String restoreFileName(String name);

  /// No description provided for @confirmRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace local family data?'**
  String get confirmRestoreTitle;

  /// No description provided for @confirmRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'This backup contains {profiles} profiles and {stories} stories. Restoring replaces the profiles, stories, active hero, and app language currently on this device.'**
  String confirmRestoreBody(int profiles, int stories);

  /// No description provided for @restoreNow.
  ///
  /// In en, this message translates to:
  /// **'Restore now'**
  String get restoreNow;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup restored'**
  String get backupRestored;

  /// No description provided for @backupWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is wrong or the backup was changed.'**
  String get backupWrongPassword;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a supported Iam - hero backup.'**
  String get backupInvalid;

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This backup is too large to open safely.'**
  String get backupTooLarge;

  /// No description provided for @backupFileReadFailed.
  ///
  /// In en, this message translates to:
  /// **'The selected backup could not be read.'**
  String get backupFileReadFailed;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup action could not be completed.'**
  String get backupFailed;

  /// No description provided for @backupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was created by a newer version of the app.'**
  String get backupNewerVersion;

  /// No description provided for @backupChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'What should the backup hold?'**
  String get backupChoiceTitle;

  /// No description provided for @backupWithPicturesOption.
  ///
  /// In en, this message translates to:
  /// **'With pictures ({count, plural, =1{1 picture} other{{count} pictures}}): about {size}'**
  String backupWithPicturesOption(int count, String size);

  /// No description provided for @backupWithoutPicturesOption.
  ///
  /// In en, this message translates to:
  /// **'Without pictures: about {size}'**
  String backupWithoutPicturesOption(String size);

  /// No description provided for @backupPicturesTooBig.
  ///
  /// In en, this message translates to:
  /// **'With pictures it would be about {size}, which is too big for one file. Save it without pictures, or share your books one at a time.'**
  String backupPicturesTooBig(String size);

  /// No description provided for @backupWithPicturesButton.
  ///
  /// In en, this message translates to:
  /// **'With pictures'**
  String get backupWithPicturesButton;

  /// No description provided for @backupWithoutPicturesButton.
  ///
  /// In en, this message translates to:
  /// **'Without pictures'**
  String get backupWithoutPicturesButton;

  /// No description provided for @confirmRestorePictures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The backup also holds 1 picture.} other{The backup also holds {count} pictures.}}'**
  String confirmRestorePictures(int count);

  /// No description provided for @fileStorageFull.
  ///
  /// In en, this message translates to:
  /// **'This device has no room for the pictures. Nothing was changed.'**
  String get fileStorageFull;

  /// No description provided for @storyPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Story preferences and safety'**
  String get storyPreferencesTitle;

  /// No description provided for @storyPreferencesBody.
  ///
  /// In en, this message translates to:
  /// **'Choose what inspires {name}\'s stories and what AI must avoid.'**
  String storyPreferencesBody(String name);

  /// No description provided for @editStoryPreferences.
  ///
  /// In en, this message translates to:
  /// **'Edit story preferences'**
  String get editStoryPreferences;

  /// No description provided for @defaultStoryLanguage.
  ///
  /// In en, this message translates to:
  /// **'Default story language'**
  String get defaultStoryLanguage;

  /// No description provided for @defaultStoryLanguageValue.
  ///
  /// In en, this message translates to:
  /// **'Default language: {language}'**
  String defaultStoryLanguageValue(String language);

  /// No description provided for @favoriteThings.
  ///
  /// In en, this message translates to:
  /// **'Favorite things'**
  String get favoriteThings;

  /// No description provided for @favoriteThingsHint.
  ///
  /// In en, this message translates to:
  /// **'For example: trains, cats, stars'**
  String get favoriteThingsHint;

  /// No description provided for @favoriteThingsValue.
  ///
  /// In en, this message translates to:
  /// **'Favorite things: {value}'**
  String favoriteThingsValue(String value);

  /// No description provided for @recurringWorld.
  ///
  /// In en, this message translates to:
  /// **'Recurring world'**
  String get recurringWorld;

  /// No description provided for @recurringWorldHint.
  ///
  /// In en, this message translates to:
  /// **'For example: The Golden Cloud Kingdom'**
  String get recurringWorldHint;

  /// No description provided for @recurringWorldValue.
  ///
  /// In en, this message translates to:
  /// **'Recurring world: {value}'**
  String recurringWorldValue(String value);

  /// No description provided for @safetyControls.
  ///
  /// In en, this message translates to:
  /// **'Topics to avoid'**
  String get safetyControls;

  /// No description provided for @safetyControlsHint.
  ///
  /// In en, this message translates to:
  /// **'These exclusions will be passed to future story requests.'**
  String get safetyControlsHint;

  /// No description provided for @safetyRulesValue.
  ///
  /// In en, this message translates to:
  /// **'Safety exclusions: {count}'**
  String safetyRulesValue(int count);

  /// No description provided for @avoidFrighteningContent.
  ///
  /// In en, this message translates to:
  /// **'Frightening content'**
  String get avoidFrighteningContent;

  /// No description provided for @avoidViolence.
  ///
  /// In en, this message translates to:
  /// **'Violence or injury'**
  String get avoidViolence;

  /// No description provided for @avoidBullying.
  ///
  /// In en, this message translates to:
  /// **'Bullying or exclusion'**
  String get avoidBullying;

  /// No description provided for @avoidGriefAndLoss.
  ///
  /// In en, this message translates to:
  /// **'Grief or loss'**
  String get avoidGriefAndLoss;

  /// No description provided for @savePreferences.
  ///
  /// In en, this message translates to:
  /// **'Save preferences'**
  String get savePreferences;

  /// No description provided for @storyPreferencesSaved.
  ///
  /// In en, this message translates to:
  /// **'Story preferences saved for {name}'**
  String storyPreferencesSaved(String name);

  /// No description provided for @savedPreferencesInUse.
  ///
  /// In en, this message translates to:
  /// **'Using {name}\'s saved preferences and {count} safety exclusions.'**
  String savedPreferencesInUse(String name, int count);

  /// No description provided for @reviewStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent story review'**
  String get reviewStoriesTitle;

  /// No description provided for @reviewStoriesBody.
  ///
  /// In en, this message translates to:
  /// **'Generated drafts stay out of the child library until you read and approve them.'**
  String get reviewStoriesBody;

  /// No description provided for @reviewStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Review this story'**
  String get reviewStoryTitle;

  /// No description provided for @reviewStoryBody.
  ///
  /// In en, this message translates to:
  /// **'Check the request and every page before making the story visible in the library.'**
  String get reviewStoryBody;

  /// No description provided for @reviewDraftCount.
  ///
  /// In en, this message translates to:
  /// **'Review drafts ({count})'**
  String reviewDraftCount(int count);

  /// No description provided for @approveStory.
  ///
  /// In en, this message translates to:
  /// **'Approve story'**
  String get approveStory;

  /// No description provided for @storyApproved.
  ///
  /// In en, this message translates to:
  /// **'Story approved and added to the library'**
  String get storyApproved;

  /// No description provided for @deleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get deleteDraft;

  /// No description provided for @deleteDraftTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this draft?'**
  String get deleteDraftTitle;

  /// No description provided for @deleteDraftBody.
  ///
  /// In en, this message translates to:
  /// **'This generated draft will be permanently removed from this device.'**
  String get deleteDraftBody;

  /// No description provided for @reviewHero.
  ///
  /// In en, this message translates to:
  /// **'Hero: {value}'**
  String reviewHero(String value);

  /// No description provided for @reviewTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme: {value}'**
  String reviewTheme(String value);

  /// No description provided for @reviewMoral.
  ///
  /// In en, this message translates to:
  /// **'Moral: {value}'**
  String reviewMoral(String value);

  /// No description provided for @reviewPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String reviewPageNumber(int number);

  /// No description provided for @reviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit words'**
  String get reviewEdit;

  /// No description provided for @reviewTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reviewTitleLabel;

  /// No description provided for @reviewLessonLabel.
  ///
  /// In en, this message translates to:
  /// **'Lesson for the child'**
  String get reviewLessonLabel;

  /// No description provided for @reviewLessonHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown to the child after the last page. Leave it empty to show nothing.'**
  String get reviewLessonHelper;

  /// No description provided for @reviewQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Question to talk about'**
  String get reviewQuestionLabel;

  /// No description provided for @readerLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'What we learned'**
  String get readerLessonTitle;

  /// No description provided for @readerLessonQuestion.
  ///
  /// In en, this message translates to:
  /// **'Let\'s talk'**
  String get readerLessonQuestion;

  /// No description provided for @reviewSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get reviewSaveChanges;

  /// No description provided for @reviewDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get reviewDiscardChanges;

  /// No description provided for @reviewFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This cannot be empty.'**
  String get reviewFieldRequired;

  /// No description provided for @reviewChangesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get reviewChangesSaved;

  /// No description provided for @reviewPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get reviewPreview;

  /// No description provided for @reviewPreviewBanner.
  ///
  /// In en, this message translates to:
  /// **'Preview only. This is not saved as reading.'**
  String get reviewPreviewBanner;

  /// No description provided for @reviewVersions.
  ///
  /// In en, this message translates to:
  /// **'Earlier versions'**
  String get reviewVersions;

  /// No description provided for @reviewNoVersions.
  ///
  /// In en, this message translates to:
  /// **'No earlier versions yet.'**
  String get reviewNoVersions;

  /// No description provided for @reviewRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get reviewRestore;

  /// No description provided for @reviewVersionRestored.
  ///
  /// In en, this message translates to:
  /// **'Earlier version restored'**
  String get reviewVersionRestored;

  /// No description provided for @reviewPictureMayNotFit.
  ///
  /// In en, this message translates to:
  /// **'The picture may not match these words.'**
  String get reviewPictureMayNotFit;

  /// No description provided for @reviewPicturesMayNotFit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One page may need a new picture.} other{{count} pages may need new pictures.}}'**
  String reviewPicturesMayNotFit(int count);

  /// No description provided for @rewriteButton.
  ///
  /// In en, this message translates to:
  /// **'Rewrite a page'**
  String get rewriteButton;

  /// No description provided for @rewriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewrite a page'**
  String get rewriteTitle;

  /// No description provided for @rewriteChoosePage.
  ///
  /// In en, this message translates to:
  /// **'Which page should be written again?'**
  String get rewriteChoosePage;

  /// No description provided for @rewriteEndingPage.
  ///
  /// In en, this message translates to:
  /// **'Page {number}, the ending'**
  String rewriteEndingPage(int number);

  /// No description provided for @rewriteShorter.
  ///
  /// In en, this message translates to:
  /// **'Shorter'**
  String get rewriteShorter;

  /// No description provided for @rewriteSimpler.
  ///
  /// In en, this message translates to:
  /// **'Simpler'**
  String get rewriteSimpler;

  /// No description provided for @rewriteFunnier.
  ///
  /// In en, this message translates to:
  /// **'Funnier'**
  String get rewriteFunnier;

  /// No description provided for @rewriteOwn.
  ///
  /// In en, this message translates to:
  /// **'My own words'**
  String get rewriteOwn;

  /// No description provided for @rewriteOwnLabel.
  ///
  /// In en, this message translates to:
  /// **'What should change?'**
  String get rewriteOwnLabel;

  /// No description provided for @rewriteGo.
  ///
  /// In en, this message translates to:
  /// **'Rewrite this page'**
  String get rewriteGo;

  /// No description provided for @rewriteOtherPage.
  ///
  /// In en, this message translates to:
  /// **'Choose another page'**
  String get rewriteOtherPage;

  /// No description provided for @rewriteWorking.
  ///
  /// In en, this message translates to:
  /// **'Writing the page. This can take a minute.'**
  String get rewriteWorking;

  /// No description provided for @rewriteCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get rewriteCurrent;

  /// No description provided for @rewriteNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get rewriteNew;

  /// No description provided for @rewriteKeepNew.
  ///
  /// In en, this message translates to:
  /// **'Keep the new words'**
  String get rewriteKeepNew;

  /// No description provided for @rewriteKeepCurrent.
  ///
  /// In en, this message translates to:
  /// **'Keep the words I have'**
  String get rewriteKeepCurrent;

  /// No description provided for @rewriteSaved.
  ///
  /// In en, this message translates to:
  /// **'The page was changed. The earlier version is under Earlier versions.'**
  String get rewriteSaved;

  /// No description provided for @rewriteQuota.
  ///
  /// In en, this message translates to:
  /// **'The free writing limit is used up for now. Nothing was changed. Try again later.'**
  String get rewriteQuota;

  /// No description provided for @rewriteFailed.
  ///
  /// In en, this message translates to:
  /// **'The page could not be rewritten. Nothing was changed.'**
  String get rewriteFailed;

  /// No description provided for @rewriteStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nothing was changed.'**
  String get rewriteStopped;

  /// No description provided for @translateStoryAction.
  ///
  /// In en, this message translates to:
  /// **'Two languages'**
  String get translateStoryAction;

  /// No description provided for @translateIntro.
  ///
  /// In en, this message translates to:
  /// **'Add the story in a second language and print both on the same page. You read every page before it can be printed.'**
  String get translateIntro;

  /// No description provided for @translateLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Second language'**
  String get translateLanguageLabel;

  /// No description provided for @translateTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title in {language}'**
  String translateTitleLabel(String language);

  /// No description provided for @translatePageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {number} in {language}'**
  String translatePageLabel(int number, String language);

  /// No description provided for @translateOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original, {language}'**
  String translateOriginal(String language);

  /// No description provided for @translateAsk.
  ///
  /// In en, this message translates to:
  /// **'Translate it for me'**
  String get translateAsk;

  /// No description provided for @translateReplaceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Replace the words in the boxes with a new translation?'**
  String get translateReplaceQuestion;

  /// No description provided for @translateReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get translateReplace;

  /// No description provided for @translateWorking.
  ///
  /// In en, this message translates to:
  /// **'Translating the book. This can take a minute.'**
  String get translateWorking;

  /// No description provided for @translateDraftNote.
  ///
  /// In en, this message translates to:
  /// **'This is a draft. Read every page and fix any word before you mark it as reviewed.'**
  String get translateDraftNote;

  /// No description provided for @translateMissingPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page is empty. Fill it in before printing.} other{{count} pages are empty. Fill them in before printing.}}'**
  String translateMissingPages(int count);

  /// No description provided for @translateTitleMissing.
  ///
  /// In en, this message translates to:
  /// **'The title is empty. Fill it in before printing.'**
  String get translateTitleMissing;

  /// No description provided for @translateSave.
  ///
  /// In en, this message translates to:
  /// **'Save the words'**
  String get translateSave;

  /// No description provided for @translateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. It must still be reviewed before it can be printed.'**
  String get translateSaved;

  /// No description provided for @translateUnsaved.
  ///
  /// In en, this message translates to:
  /// **'There are changes that are not saved. Save the words first.'**
  String get translateUnsaved;

  /// No description provided for @translateReview.
  ///
  /// In en, this message translates to:
  /// **'I have read every page. Mark as reviewed.'**
  String get translateReview;

  /// No description provided for @translateReviewedSaved.
  ///
  /// In en, this message translates to:
  /// **'Marked as reviewed. It can now be printed.'**
  String get translateReviewedSaved;

  /// No description provided for @translateReviewedState.
  ///
  /// In en, this message translates to:
  /// **'Reviewed. It can be printed.'**
  String get translateReviewedState;

  /// No description provided for @translateNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Not reviewed. It cannot be printed yet.'**
  String get translateNeedsReview;

  /// No description provided for @translateOriginalChanged.
  ///
  /// In en, this message translates to:
  /// **'The story changed after the review. Read it again and review it again.'**
  String get translateOriginalChanged;

  /// No description provided for @translateRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this translation'**
  String get translateRemove;

  /// No description provided for @translateRemoveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove this translation? Its words are deleted.'**
  String get translateRemoveQuestion;

  /// No description provided for @translateQuota.
  ///
  /// In en, this message translates to:
  /// **'The free writing limit is used up for now. Nothing was changed. Try again later.'**
  String get translateQuota;

  /// No description provided for @translateFailed.
  ///
  /// In en, this message translates to:
  /// **'The book could not be translated. Nothing was changed.'**
  String get translateFailed;

  /// No description provided for @translateStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nothing was changed.'**
  String get translateStopped;

  /// No description provided for @pdfOptionsTwoLanguagesHeading.
  ///
  /// In en, this message translates to:
  /// **'Two languages'**
  String get pdfOptionsTwoLanguagesHeading;

  /// No description provided for @pdfOptionsTwoLanguagesNote.
  ///
  /// In en, this message translates to:
  /// **'A two-language book prints on A4, with both texts under the picture.'**
  String get pdfOptionsTwoLanguagesNote;

  /// No description provided for @pdfOptionsOneLanguage.
  ///
  /// In en, this message translates to:
  /// **'{language} only'**
  String pdfOptionsOneLanguage(String language);

  /// No description provided for @pdfOptionsTwoLanguages.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String pdfOptionsTwoLanguages(String first, String second);

  /// No description provided for @reviewVersionSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {when}'**
  String reviewVersionSaved(String when);

  /// No description provided for @noDrafts.
  ///
  /// In en, this message translates to:
  /// **'No stories are waiting for review.'**
  String get noDrafts;

  /// No description provided for @moreStoryActions.
  ///
  /// In en, this message translates to:
  /// **'More story actions'**
  String get moreStoryActions;

  /// No description provided for @storyPageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pages'**
  String storyPageCount(int count);

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @manageCollections.
  ///
  /// In en, this message translates to:
  /// **'Manage collections'**
  String get manageCollections;

  /// No description provided for @seriesBookLabel.
  ///
  /// In en, this message translates to:
  /// **'Book {number}'**
  String seriesBookLabel(int number);

  /// No description provided for @continueStory.
  ///
  /// In en, this message translates to:
  /// **'Continue this story'**
  String get continueStory;

  /// No description provided for @moreOfThisStory.
  ///
  /// In en, this message translates to:
  /// **'More of this story'**
  String get moreOfThisStory;

  /// No description provided for @moreOfThisStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 book in this story} other{{count} books in this story}}'**
  String moreOfThisStoryTitle(int count);

  /// No description provided for @seriesContinuityTitle.
  ///
  /// In en, this message translates to:
  /// **'Book {number} after “{title}”'**
  String seriesContinuityTitle(int number, String title);

  /// No description provided for @seriesContinuityIntro.
  ///
  /// In en, this message translates to:
  /// **'These parts of the earlier book are told to the writer. Switch off or change anything you do not want.'**
  String get seriesContinuityIntro;

  /// No description provided for @seriesPeopleHeading.
  ///
  /// In en, this message translates to:
  /// **'Who comes back'**
  String get seriesPeopleHeading;

  /// No description provided for @seriesPlacesHeading.
  ///
  /// In en, this message translates to:
  /// **'Where it happens'**
  String get seriesPlacesHeading;

  /// No description provided for @seriesEventsHeading.
  ///
  /// In en, this message translates to:
  /// **'What happened before'**
  String get seriesEventsHeading;

  /// No description provided for @seriesEventField.
  ///
  /// In en, this message translates to:
  /// **'Something that happened'**
  String get seriesEventField;

  /// No description provided for @collectionsHint.
  ///
  /// In en, this message translates to:
  /// **'Enter up to {max} collection names, separated by commas or new lines.'**
  String collectionsHint(int max);

  /// No description provided for @collectionNames.
  ///
  /// In en, this message translates to:
  /// **'Collection names'**
  String get collectionNames;

  /// No description provided for @collectionNamesHint.
  ///
  /// In en, this message translates to:
  /// **'Bedtime, Space adventures'**
  String get collectionNamesHint;

  /// No description provided for @saveCollections.
  ///
  /// In en, this message translates to:
  /// **'Save collections'**
  String get saveCollections;

  /// No description provided for @tooManyCollections.
  ///
  /// In en, this message translates to:
  /// **'Use no more than {max} collections.'**
  String tooManyCollections(int max);

  /// No description provided for @collectionNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Each collection name must be {max} characters or fewer.'**
  String collectionNameTooLong(int max);

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @allStoriesCount.
  ///
  /// In en, this message translates to:
  /// **'All {count}'**
  String allStoriesCount(int count);

  /// No description provided for @favoriteStories.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoriteStories;

  /// No description provided for @notReadStories.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get notReadStories;

  /// No description provided for @finishedStories.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finishedStories;

  /// No description provided for @noStoriesInFilter.
  ///
  /// In en, this message translates to:
  /// **'No stories match this filter yet.'**
  String get noStoriesInFilter;

  /// No description provided for @noStoriesMatchSearch.
  ///
  /// In en, this message translates to:
  /// **'No title on this shelf matches that search.'**
  String get noStoriesMatchSearch;

  /// No description provided for @generationCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Local generation center'**
  String get generationCenterTitle;

  /// No description provided for @generationCenterBody.
  ///
  /// In en, this message translates to:
  /// **'See what works offline now and safely retry requests saved before generation.'**
  String get generationCenterBody;

  /// No description provided for @openGenerationCenter.
  ///
  /// In en, this message translates to:
  /// **'Open generation center'**
  String get openGenerationCenter;

  /// No description provided for @generationQueueTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved generation queue'**
  String get generationQueueTitle;

  /// No description provided for @generationQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'No story requests are waiting or failed.'**
  String get generationQueueEmpty;

  /// No description provided for @demoGeneratorStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline demo generator'**
  String get demoGeneratorStatus;

  /// No description provided for @readyOffline.
  ///
  /// In en, this message translates to:
  /// **'Ready offline'**
  String get readyOffline;

  /// No description provided for @ollamaStatus.
  ///
  /// In en, this message translates to:
  /// **'Ollama story model'**
  String get ollamaStatus;

  /// No description provided for @comfyUiStatus.
  ///
  /// In en, this message translates to:
  /// **'ComfyUI illustrations'**
  String get comfyUiStatus;

  /// No description provided for @notConnectedYet.
  ///
  /// In en, this message translates to:
  /// **'Not connected yet'**
  String get notConnectedYet;

  /// No description provided for @pcRequirementStatus.
  ///
  /// In en, this message translates to:
  /// **'The demo works with the PC switched off. Local AI stories need the PC, its bridge, and its model running; saved books always open offline.'**
  String get pcRequirementStatus;

  /// No description provided for @generationQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued and saved'**
  String get generationQueued;

  /// No description provided for @generationRunning.
  ///
  /// In en, this message translates to:
  /// **'Generating now'**
  String get generationRunning;

  /// No description provided for @generationFailed.
  ///
  /// In en, this message translates to:
  /// **'Attempt failed — safe to retry'**
  String get generationFailed;

  /// No description provided for @retryGeneration.
  ///
  /// In en, this message translates to:
  /// **'Retry generation'**
  String get retryGeneration;

  /// No description provided for @cancelGenerationTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this request?'**
  String get cancelGenerationTitle;

  /// No description provided for @cancelGenerationBody.
  ///
  /// In en, this message translates to:
  /// **'The pending request will be removed. Already saved stories are not affected.'**
  String get cancelGenerationBody;

  /// No description provided for @removeFromQueue.
  ///
  /// In en, this message translates to:
  /// **'Remove from queue'**
  String get removeFromQueue;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Save PDF'**
  String get exportPdf;

  /// No description provided for @exportPdfDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save story as PDF'**
  String get exportPdfDialogTitle;

  /// No description provided for @exportingPdf.
  ///
  /// In en, this message translates to:
  /// **'Creating PDF…'**
  String get exportingPdf;

  /// No description provided for @pdfSaved.
  ///
  /// In en, this message translates to:
  /// **'PDF saved'**
  String get pdfSaved;

  /// No description provided for @pdfSaveCancelled.
  ///
  /// In en, this message translates to:
  /// **'PDF save cancelled'**
  String get pdfSaveCancelled;

  /// No description provided for @pdfExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the PDF'**
  String get pdfExportFailed;

  /// No description provided for @exportPdfOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF options'**
  String get exportPdfOptionsTitle;

  /// No description provided for @includePhotoOnCover.
  ///
  /// In en, this message translates to:
  /// **'Include {name}\'s photo on the cover'**
  String includePhotoOnCover(String name);

  /// No description provided for @exportPdfPhotoNotice.
  ///
  /// In en, this message translates to:
  /// **'A saved PDF is not encrypted and leaves the app.'**
  String get exportPdfPhotoNotice;

  /// No description provided for @pdfPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the book'**
  String get pdfPreviewTitle;

  /// No description provided for @pdfPreviewMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page has no picture} other{{count} pages have no picture}}'**
  String pdfPreviewMissing(int count);

  /// No description provided for @pdfPreviewMissingPages.
  ///
  /// In en, this message translates to:
  /// **'Pages: {pages}'**
  String pdfPreviewMissingPages(String pages);

  /// No description provided for @pdfPreviewTextOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'You can save the book anyway; those pages will have no picture.'**
  String get pdfPreviewTextOnlyNote;

  /// No description provided for @pdfPreviewSaveTextOnly.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get pdfPreviewSaveTextOnly;

  /// No description provided for @pdfPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The preview could not be shown, but the PDF is ready to save.'**
  String get pdfPreviewUnavailable;

  /// No description provided for @pdfForHero.
  ///
  /// In en, this message translates to:
  /// **'for {name}'**
  String pdfForHero(String name);

  /// No description provided for @pdfBelongsTo.
  ///
  /// In en, this message translates to:
  /// **'This book belongs to {name}'**
  String pdfBelongsTo(String name);

  /// No description provided for @pdfMadeOn.
  ///
  /// In en, this message translates to:
  /// **'Made on {date}'**
  String pdfMadeOn(String date);

  /// No description provided for @pdfPageBadge.
  ///
  /// In en, this message translates to:
  /// **'Page {number} of {total}'**
  String pdfPageBadge(int number, int total);

  /// No description provided for @pdfMoralHeading.
  ///
  /// In en, this message translates to:
  /// **'The heart of this story'**
  String get pdfMoralHeading;

  /// No description provided for @pdfTheEnd.
  ///
  /// In en, this message translates to:
  /// **'The End'**
  String get pdfTheEnd;

  /// No description provided for @pdfColoringBook.
  ///
  /// In en, this message translates to:
  /// **'Coloring book'**
  String get pdfColoringBook;

  /// No description provided for @pdfColoringDrawHere.
  ///
  /// In en, this message translates to:
  /// **'Draw your own picture here!'**
  String get pdfColoringDrawHere;

  /// No description provided for @coloringBookTooltip.
  ///
  /// In en, this message translates to:
  /// **'Make a coloring book'**
  String get coloringBookTooltip;

  /// No description provided for @coloringBookDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Coloring book'**
  String get coloringBookDialogTitle;

  /// No description provided for @coloringBookExplain.
  ///
  /// In en, this message translates to:
  /// **'Every picture becomes black lines on white paper, ready for crayons.'**
  String get coloringBookExplain;

  /// No description provided for @coloringBookCaptions.
  ///
  /// In en, this message translates to:
  /// **'Print the story words under each picture'**
  String get coloringBookCaptions;

  /// No description provided for @coloringBookMake.
  ///
  /// In en, this message translates to:
  /// **'Make it'**
  String get coloringBookMake;

  /// No description provided for @coloringBookWorking.
  ///
  /// In en, this message translates to:
  /// **'Drawing page {done} of {total}…'**
  String coloringBookWorking(int done, int total);

  /// No description provided for @coloringBookFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not make the coloring book'**
  String get coloringBookFailed;

  /// No description provided for @pdfVolumeContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get pdfVolumeContents;

  /// No description provided for @pdfVolumeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 story} other{{count} stories}}'**
  String pdfVolumeCount(int count);

  /// No description provided for @pdfPreviewMissingInBook.
  ///
  /// In en, this message translates to:
  /// **'{title}: pages {pages}'**
  String pdfPreviewMissingInBook(String title, String pages);

  /// No description provided for @familyBookAction.
  ///
  /// In en, this message translates to:
  /// **'Make a family book'**
  String get familyBookAction;

  /// No description provided for @familyBookDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Family book'**
  String get familyBookDialogTitle;

  /// No description provided for @familyBookExplain.
  ///
  /// In en, this message translates to:
  /// **'Put approved books of any child into one PDF to print or keep.'**
  String get familyBookExplain;

  /// No description provided for @familyBookChosenHeading.
  ///
  /// In en, this message translates to:
  /// **'In the book, in order'**
  String get familyBookChosenHeading;

  /// No description provided for @familyBookAvailableHeading.
  ///
  /// In en, this message translates to:
  /// **'Approved books to add'**
  String get familyBookAvailableHeading;

  /// No description provided for @familyBookNoBooks.
  ///
  /// In en, this message translates to:
  /// **'There are no approved books yet. Drafts are never included.'**
  String get familyBookNoBooks;

  /// No description provided for @familyBookChosenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Choose at least one book} =1{1 book chosen} other{{count} books chosen}}'**
  String familyBookChosenCount(int count);

  /// No description provided for @familyBookTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title of the family book'**
  String get familyBookTitleLabel;

  /// No description provided for @familyBookDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Our family book'**
  String get familyBookDefaultTitle;

  /// No description provided for @familyBookDedicationLabel.
  ///
  /// In en, this message translates to:
  /// **'Dedication (optional)'**
  String get familyBookDedicationLabel;

  /// No description provided for @familyBookPhotos.
  ///
  /// In en, this message translates to:
  /// **'Print each child\'s photo on their story\'s first page'**
  String get familyBookPhotos;

  /// No description provided for @familyBookLimit.
  ///
  /// In en, this message translates to:
  /// **'A family book holds up to {max} books, so the file stays small enough for this device.'**
  String familyBookLimit(int max);

  /// No description provided for @familyBookTooLong.
  ///
  /// In en, this message translates to:
  /// **'Together these books are too long. A family book holds up to {max} story pages.'**
  String familyBookTooLong(int max);

  /// No description provided for @familyBookMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get familyBookMoveUp;

  /// No description provided for @familyBookMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get familyBookMoveDown;

  /// No description provided for @familyBookRemove.
  ///
  /// In en, this message translates to:
  /// **'Take out of the book'**
  String get familyBookRemove;

  /// No description provided for @familyBookAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to the book'**
  String get familyBookAdd;

  /// No description provided for @familyBookMake.
  ///
  /// In en, this message translates to:
  /// **'Make the book'**
  String get familyBookMake;

  /// No description provided for @familyBookWorking.
  ///
  /// In en, this message translates to:
  /// **'Adding book {current} of {total}…'**
  String familyBookWorking(int current, int total);

  /// No description provided for @familyBookFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not make the family book'**
  String get familyBookFailed;

  /// No description provided for @familyBookTooBig.
  ///
  /// In en, this message translates to:
  /// **'The finished book would be too long. Choose fewer books.'**
  String get familyBookTooBig;

  /// No description provided for @pdfQuestionsHeading.
  ///
  /// In en, this message translates to:
  /// **'Let\'s talk about the story'**
  String get pdfQuestionsHeading;

  /// No description provided for @pdfQuestionFavourite.
  ///
  /// In en, this message translates to:
  /// **'What was your favourite part of the story?'**
  String get pdfQuestionFavourite;

  /// No description provided for @pdfQuestionKind.
  ///
  /// In en, this message translates to:
  /// **'Who was kind or brave in this story, and what did they do?'**
  String get pdfQuestionKind;

  /// No description provided for @pdfQuestionFeeling.
  ///
  /// In en, this message translates to:
  /// **'How do you think {name} felt at the end?'**
  String pdfQuestionFeeling(String name);

  /// No description provided for @pdfQuestionYou.
  ///
  /// In en, this message translates to:
  /// **'What would you have done in the story?'**
  String get pdfQuestionYou;

  /// No description provided for @pdfActivityHeading.
  ///
  /// In en, this message translates to:
  /// **'My story page'**
  String get pdfActivityHeading;

  /// No description provided for @pdfActivityDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw your favourite part'**
  String get pdfActivityDraw;

  /// No description provided for @pdfActivityWord.
  ///
  /// In en, this message translates to:
  /// **'My favourite word from the story'**
  String get pdfActivityWord;

  /// No description provided for @pdfActivityRemember.
  ///
  /// In en, this message translates to:
  /// **'One thing I will remember'**
  String get pdfActivityRemember;

  /// No description provided for @pdfCertificateHeading.
  ///
  /// In en, this message translates to:
  /// **'Reading Certificate'**
  String get pdfCertificateHeading;

  /// No description provided for @pdfCertificateBody.
  ///
  /// In en, this message translates to:
  /// **'read \"{title}\" from the first page to the last. Well done!'**
  String pdfCertificateBody(String title);

  /// No description provided for @pdfCertificateDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pdfCertificateDate;

  /// No description provided for @pdfCertificateSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get pdfCertificateSigned;

  /// No description provided for @pdfOptionsCoverHeading.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get pdfOptionsCoverHeading;

  /// No description provided for @pdfOptionsShowHeroOnCover.
  ///
  /// In en, this message translates to:
  /// **'Show \"for {name}\" on the cover'**
  String pdfOptionsShowHeroOnCover(String name);

  /// No description provided for @pdfOptionsDedicationLabel.
  ///
  /// In en, this message translates to:
  /// **'A message for the dedication page'**
  String get pdfOptionsDedicationLabel;

  /// No description provided for @pdfOptionsDedicationHint.
  ///
  /// In en, this message translates to:
  /// **'For example: With love, Grandma'**
  String get pdfOptionsDedicationHint;

  /// No description provided for @pdfOptionsShowDate.
  ///
  /// In en, this message translates to:
  /// **'Show the date'**
  String get pdfOptionsShowDate;

  /// No description provided for @pdfOptionsPagesHeading.
  ///
  /// In en, this message translates to:
  /// **'Extra pages'**
  String get pdfOptionsPagesHeading;

  /// No description provided for @pdfOptionsQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions to talk about'**
  String get pdfOptionsQuestions;

  /// No description provided for @pdfOptionsActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity page'**
  String get pdfOptionsActivity;

  /// No description provided for @pdfOptionsCertificate.
  ///
  /// In en, this message translates to:
  /// **'Reading certificate'**
  String get pdfOptionsCertificate;

  /// No description provided for @pdfOptionsOnlyThisBook.
  ///
  /// In en, this message translates to:
  /// **'These choices are for this PDF only. The story does not change.'**
  String get pdfOptionsOnlyThisBook;

  /// No description provided for @pdfOptionsLayoutHeading.
  ///
  /// In en, this message translates to:
  /// **'Page layout'**
  String get pdfOptionsLayoutHeading;

  /// No description provided for @pdfLayoutClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get pdfLayoutClassic;

  /// No description provided for @pdfLayoutFullArt.
  ///
  /// In en, this message translates to:
  /// **'Full art'**
  String get pdfLayoutFullArt;

  /// No description provided for @pdfLayoutSpread.
  ///
  /// In en, this message translates to:
  /// **'Landscape spread'**
  String get pdfLayoutSpread;

  /// No description provided for @pdfLayoutBedtime.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get pdfLayoutBedtime;

  /// No description provided for @pdfLayoutLowInk.
  ///
  /// In en, this message translates to:
  /// **'Low ink'**
  String get pdfLayoutLowInk;

  /// No description provided for @pdfOptionsMoreHeading.
  ///
  /// In en, this message translates to:
  /// **'More print options'**
  String get pdfOptionsMoreHeading;

  /// No description provided for @pdfOptionsPaperHeading.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get pdfOptionsPaperHeading;

  /// No description provided for @pdfPaperA4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get pdfPaperA4;

  /// No description provided for @pdfPaperA5.
  ///
  /// In en, this message translates to:
  /// **'A5'**
  String get pdfPaperA5;

  /// No description provided for @pdfPaperSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get pdfPaperSquare;

  /// No description provided for @pdfOptionsTextSizeHeading.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get pdfOptionsTextSizeHeading;

  /// No description provided for @pdfTextSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get pdfTextSizeSmall;

  /// No description provided for @pdfTextSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get pdfTextSizeMedium;

  /// No description provided for @pdfTextSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get pdfTextSizeLarge;

  /// No description provided for @pdfOptionsBooklet.
  ///
  /// In en, this message translates to:
  /// **'Folded booklet'**
  String get pdfOptionsBooklet;

  /// No description provided for @pdfOptionsBookletHint.
  ///
  /// In en, this message translates to:
  /// **'To print a booklet: print on both sides, flip on the short edge, then fold in half. Two pages share a sheet, so A5 pages need A4 paper.'**
  String get pdfOptionsBookletHint;

  /// No description provided for @pdfOptionsBookletNotWithSpread.
  ///
  /// In en, this message translates to:
  /// **'Not available with the landscape spread layout.'**
  String get pdfOptionsBookletNotWithSpread;

  /// No description provided for @pdfOptionsFileHeading.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get pdfOptionsFileHeading;

  /// No description provided for @pdfFileBest.
  ///
  /// In en, this message translates to:
  /// **'Best for printing'**
  String get pdfFileBest;

  /// No description provided for @pdfFileSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller file'**
  String get pdfFileSmaller;

  /// No description provided for @narrationSettings.
  ///
  /// In en, this message translates to:
  /// **'Narration settings'**
  String get narrationSettings;

  /// No description provided for @narrationSpeed.
  ///
  /// In en, this message translates to:
  /// **'Reading speed'**
  String get narrationSpeed;

  /// No description provided for @slowSpeed.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get slowSpeed;

  /// No description provided for @normalSpeed.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get normalSpeed;

  /// No description provided for @fastSpeed.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get fastSpeed;

  /// No description provided for @narrationScope.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get narrationScope;

  /// No description provided for @currentPage.
  ///
  /// In en, this message translates to:
  /// **'Current page'**
  String get currentPage;

  /// No description provided for @remainingStory.
  ///
  /// In en, this message translates to:
  /// **'From this page to the end'**
  String get remainingStory;

  /// No description provided for @applyNarrationSettings.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyNarrationSettings;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTimer;

  /// No description provided for @sleepTimerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepTimerOff;

  /// No description provided for @sleepTimerMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String sleepTimerMinutes(int minutes);

  /// No description provided for @sleepTimerRemaining.
  ///
  /// In en, this message translates to:
  /// **'Narration stops in about {minutes} min.'**
  String sleepTimerRemaining(int minutes);

  /// No description provided for @readTogetherTitle.
  ///
  /// In en, this message translates to:
  /// **'Read together'**
  String get readTogetherTitle;

  /// No description provided for @takeTurnsLabel.
  ///
  /// In en, this message translates to:
  /// **'Take turns'**
  String get takeTurnsLabel;

  /// No description provided for @takeTurnsHint.
  ///
  /// In en, this message translates to:
  /// **'The voice reads one page, then you read the next.'**
  String get takeTurnsHint;

  /// No description provided for @autoTurnLabel.
  ///
  /// In en, this message translates to:
  /// **'Turn pages by itself'**
  String get autoTurnLabel;

  /// No description provided for @autoTurnHint.
  ///
  /// In en, this message translates to:
  /// **'After a page is read aloud, the book turns to the next page.'**
  String get autoTurnHint;

  /// No description provided for @ambienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiet background sound'**
  String get ambienceTitle;

  /// No description provided for @ambienceOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get ambienceOff;

  /// No description provided for @ambienceRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get ambienceRain;

  /// No description provided for @ambienceWaves.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get ambienceWaves;

  /// No description provided for @ambienceSoft.
  ///
  /// In en, this message translates to:
  /// **'Soft music'**
  String get ambienceSoft;

  /// No description provided for @yourTurnTitle.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurnTitle;

  /// No description provided for @yourTurnGoOn.
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get yourTurnGoOn;

  /// No description provided for @yourTurnAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Your turn to read this page. Press Go on when you are done.'**
  String get yourTurnAnnouncement;

  /// No description provided for @kingdomStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'My look'**
  String get kingdomStyleTitle;

  /// No description provided for @kingdomStyleBody.
  ///
  /// In en, this message translates to:
  /// **'Pick the theme and favourite symbol for {name}. The theme changes the whole app, and finishing stories wins new ones.'**
  String kingdomStyleBody(String name);

  /// No description provided for @kingdomStyleSaved.
  ///
  /// In en, this message translates to:
  /// **'Kingdom style saved for {name}'**
  String kingdomStyleSaved(String name);

  /// No description provided for @kingdomCastle.
  ///
  /// In en, this message translates to:
  /// **'Castle'**
  String get kingdomCastle;

  /// No description provided for @castleClassicTowers.
  ///
  /// In en, this message translates to:
  /// **'Classic towers'**
  String get castleClassicTowers;

  /// No description provided for @castleRoundDomes.
  ///
  /// In en, this message translates to:
  /// **'Round domes'**
  String get castleRoundDomes;

  /// No description provided for @castleCrystalSpires.
  ///
  /// In en, this message translates to:
  /// **'Crystal spires'**
  String get castleCrystalSpires;

  /// No description provided for @castleForestTreehouse.
  ///
  /// In en, this message translates to:
  /// **'Forest treehouse'**
  String get castleForestTreehouse;

  /// No description provided for @kingdomAvatarFrame.
  ///
  /// In en, this message translates to:
  /// **'Photo frame'**
  String get kingdomAvatarFrame;

  /// No description provided for @avatarFrameNone.
  ///
  /// In en, this message translates to:
  /// **'Simple circle'**
  String get avatarFrameNone;

  /// No description provided for @avatarFrameStars.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get avatarFrameStars;

  /// No description provided for @avatarFrameHearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get avatarFrameHearts;

  /// No description provided for @avatarFrameLaurel.
  ///
  /// In en, this message translates to:
  /// **'Laurel wreath'**
  String get avatarFrameLaurel;

  /// No description provided for @kingdomBackdrop.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get kingdomBackdrop;

  /// No description provided for @backdropNightSky.
  ///
  /// In en, this message translates to:
  /// **'Night sky'**
  String get backdropNightSky;

  /// No description provided for @backdropMeadow.
  ///
  /// In en, this message translates to:
  /// **'Meadow'**
  String get backdropMeadow;

  /// No description provided for @backdropOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get backdropOcean;

  /// No description provided for @backdropSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get backdropSunset;

  /// No description provided for @backdropCandy.
  ///
  /// In en, this message translates to:
  /// **'Candy'**
  String get backdropCandy;

  /// No description provided for @backdropDesert.
  ///
  /// In en, this message translates to:
  /// **'Desert'**
  String get backdropDesert;

  /// No description provided for @backdropSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get backdropSnow;

  /// No description provided for @backdropJungle.
  ///
  /// In en, this message translates to:
  /// **'Dino jungle'**
  String get backdropJungle;

  /// No description provided for @backdropVolcano.
  ///
  /// In en, this message translates to:
  /// **'Volcano'**
  String get backdropVolcano;

  /// No description provided for @backdropSpace.
  ///
  /// In en, this message translates to:
  /// **'Outer space'**
  String get backdropSpace;

  /// No description provided for @backdropCastle.
  ///
  /// In en, this message translates to:
  /// **'Royal castle'**
  String get backdropCastle;

  /// No description provided for @backdropRainbow.
  ///
  /// In en, this message translates to:
  /// **'Rainbow'**
  String get backdropRainbow;

  /// No description provided for @themeStoriesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more story} other{{count} more stories}}'**
  String themeStoriesLeft(int count);

  /// No description provided for @themeLocked.
  ///
  /// In en, this message translates to:
  /// **'Read {stories} to win {theme}'**
  String themeLocked(String stories, String theme);

  /// No description provided for @themeWon.
  ///
  /// In en, this message translates to:
  /// **'New theme won: {theme}'**
  String themeWon(String theme);

  /// No description provided for @kingdomSymbol.
  ///
  /// In en, this message translates to:
  /// **'Favourite symbol'**
  String get kingdomSymbol;

  /// No description provided for @symbolStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get symbolStar;

  /// No description provided for @symbolRocket.
  ///
  /// In en, this message translates to:
  /// **'Rocket'**
  String get symbolRocket;

  /// No description provided for @symbolCrown.
  ///
  /// In en, this message translates to:
  /// **'Crown'**
  String get symbolCrown;

  /// No description provided for @symbolButterfly.
  ///
  /// In en, this message translates to:
  /// **'Butterfly'**
  String get symbolButterfly;

  /// No description provided for @symbolDragon.
  ///
  /// In en, this message translates to:
  /// **'Dragon'**
  String get symbolDragon;

  /// No description provided for @symbolFlower.
  ///
  /// In en, this message translates to:
  /// **'Flower'**
  String get symbolFlower;

  /// No description provided for @symbolFootball.
  ///
  /// In en, this message translates to:
  /// **'Football'**
  String get symbolFootball;

  /// No description provided for @symbolMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get symbolMusic;

  /// No description provided for @symbolBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get symbolBook;

  /// No description provided for @symbolPaw.
  ///
  /// In en, this message translates to:
  /// **'Paw'**
  String get symbolPaw;

  /// No description provided for @symbolRainbow.
  ///
  /// In en, this message translates to:
  /// **'Rainbow'**
  String get symbolRainbow;

  /// No description provided for @symbolSparkles.
  ///
  /// In en, this message translates to:
  /// **'Sparkles'**
  String get symbolSparkles;

  /// No description provided for @readingComfortTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading comfort'**
  String get readingComfortTitle;

  /// No description provided for @readingComfortBody.
  ///
  /// In en, this message translates to:
  /// **'Choose how story pages look while {name} reads.'**
  String readingComfortBody(String name);

  /// No description provided for @readerTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readerTextSize;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get textSizeMedium;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeExtraLarge;

  /// No description provided for @easyReadingFont.
  ///
  /// In en, this message translates to:
  /// **'Easy-reading font'**
  String get easyReadingFont;

  /// No description provided for @easyReadingFontHint.
  ///
  /// In en, this message translates to:
  /// **'Uses letter shapes made for reading practice in English, Swedish, and Somali stories. Arabic stories keep their usual letters.'**
  String get easyReadingFontHint;

  /// No description provided for @readingComfortSaved.
  ///
  /// In en, this message translates to:
  /// **'Reading comfort saved for {name}'**
  String readingComfortSaved(String name);

  /// No description provided for @bedtimeMode.
  ///
  /// In en, this message translates to:
  /// **'Bedtime mode'**
  String get bedtimeMode;

  /// No description provided for @turnOffBedtimeMode.
  ///
  /// In en, this message translates to:
  /// **'Turn off bedtime mode'**
  String get turnOffBedtimeMode;

  /// No description provided for @hideReaderControls.
  ///
  /// In en, this message translates to:
  /// **'Hide the buttons'**
  String get hideReaderControls;

  /// No description provided for @showReaderControls.
  ///
  /// In en, this message translates to:
  /// **'Show the buttons'**
  String get showReaderControls;

  /// No description provided for @zoomPicture.
  ///
  /// In en, this message translates to:
  /// **'Enlarge the picture'**
  String get zoomPicture;

  /// No description provided for @choosePage.
  ///
  /// In en, this message translates to:
  /// **'Choose a page'**
  String get choosePage;

  /// No description provided for @bedtimeSleepTimerApplied.
  ///
  /// In en, this message translates to:
  /// **'Bedtime mode set a {minutes} min sleep timer.'**
  String bedtimeSleepTimerApplied(int minutes);

  /// No description provided for @readingBadgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading badges'**
  String get readingBadgesTitle;

  /// No description provided for @readingBadgesBody.
  ///
  /// In en, this message translates to:
  /// **'Badges {name} earns by finishing stories. No streaks and no daily goals.'**
  String readingBadgesBody(String name);

  /// No description provided for @storiesFinished.
  ///
  /// In en, this message translates to:
  /// **'Stories finished: {count}'**
  String storiesFinished(int count);

  /// No description provided for @badgeFirstStory.
  ///
  /// In en, this message translates to:
  /// **'First story'**
  String get badgeFirstStory;

  /// No description provided for @badgeFiveStories.
  ///
  /// In en, this message translates to:
  /// **'Five stories'**
  String get badgeFiveStories;

  /// No description provided for @badgeTenStories.
  ///
  /// In en, this message translates to:
  /// **'Ten stories'**
  String get badgeTenStories;

  /// No description provided for @badgeTwentyFiveStories.
  ///
  /// In en, this message translates to:
  /// **'Twenty-five stories'**
  String get badgeTwentyFiveStories;

  /// No description provided for @badgeEarned.
  ///
  /// In en, this message translates to:
  /// **'New badge earned: {badge}'**
  String badgeEarned(String badge);

  /// No description provided for @nextBadgeProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} more to go until {badge}.'**
  String nextBadgeProgress(int count, String badge);

  /// No description provided for @allBadgesEarned.
  ///
  /// In en, this message translates to:
  /// **'Every badge earned. Wonderful reading!'**
  String get allBadgesEarned;

  /// No description provided for @sceneryTitle.
  ///
  /// In en, this message translates to:
  /// **'Scenery'**
  String get sceneryTitle;

  /// No description provided for @sceneryNone.
  ///
  /// In en, this message translates to:
  /// **'No scenery'**
  String get sceneryNone;

  /// No description provided for @sceneryHills.
  ///
  /// In en, this message translates to:
  /// **'Dinosaur valley'**
  String get sceneryHills;

  /// No description provided for @sceneryClouds.
  ///
  /// In en, this message translates to:
  /// **'Cloud castle'**
  String get sceneryClouds;

  /// No description provided for @sceneryLanterns.
  ///
  /// In en, this message translates to:
  /// **'Lantern garden'**
  String get sceneryLanterns;

  /// No description provided for @sceneryAurora.
  ///
  /// In en, this message translates to:
  /// **'Rocket sky'**
  String get sceneryAurora;

  /// No description provided for @sceneryNext.
  ///
  /// In en, this message translates to:
  /// **'Next to win: {scenery}'**
  String sceneryNext(String scenery);

  /// No description provided for @sceneryLocked.
  ///
  /// In en, this message translates to:
  /// **'{scenery}, not won yet'**
  String sceneryLocked(String scenery);

  /// No description provided for @storyFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Story finished!'**
  String get storyFinishedTitle;

  /// No description provided for @sceneryWon.
  ///
  /// In en, this message translates to:
  /// **'New scenery won: {scenery}'**
  String sceneryWon(String scenery);

  /// No description provided for @storiesToNextTrophy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One more story to your next trophy!} other{{count} more stories to your next trophy!}}'**
  String storiesToNextTrophy(int count);

  /// No description provided for @shareStoryFile.
  ///
  /// In en, this message translates to:
  /// **'Save story file'**
  String get shareStoryFile;

  /// No description provided for @storyFileNotice.
  ///
  /// In en, this message translates to:
  /// **'The story file is encrypted with this password. The book\'s pictures are included; the child\'s photo and hero portrait never are.'**
  String get storyFileNotice;

  /// No description provided for @createStoryPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a story file password'**
  String get createStoryPasswordTitle;

  /// No description provided for @enterStoryPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the story file password'**
  String get enterStoryPasswordTitle;

  /// No description provided for @storyFilePassword.
  ///
  /// In en, this message translates to:
  /// **'Story file password'**
  String get storyFilePassword;

  /// No description provided for @confirmStoryFilePassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm story file password'**
  String get confirmStoryFilePassword;

  /// No description provided for @storyFilePasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The story file passwords do not match.'**
  String get storyFilePasswordMismatch;

  /// No description provided for @saveStoryFileDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save encrypted Iam - hero story'**
  String get saveStoryFileDialogTitle;

  /// No description provided for @storyFileSaved.
  ///
  /// In en, this message translates to:
  /// **'Encrypted story file saved'**
  String get storyFileSaved;

  /// No description provided for @storyFileSaveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Story file save cancelled'**
  String get storyFileSaveCancelled;

  /// No description provided for @importStoryFile.
  ///
  /// In en, this message translates to:
  /// **'Import story file'**
  String get importStoryFile;

  /// No description provided for @importStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Import this story?'**
  String get importStoryTitle;

  /// No description provided for @importStoryPages.
  ///
  /// In en, this message translates to:
  /// **'Pages: {count}'**
  String importStoryPages(int count);

  /// No description provided for @importStoryHero.
  ///
  /// In en, this message translates to:
  /// **'Hero in the file: {name}'**
  String importStoryHero(String name);

  /// No description provided for @importStoryChooseProfile.
  ///
  /// In en, this message translates to:
  /// **'Add the story to'**
  String get importStoryChooseProfile;

  /// No description provided for @importStoryAction.
  ///
  /// In en, this message translates to:
  /// **'Import story'**
  String get importStoryAction;

  /// No description provided for @storyImported.
  ///
  /// In en, this message translates to:
  /// **'Story imported: {title}'**
  String storyImported(String title);

  /// No description provided for @storyAlreadyOnDevice.
  ///
  /// In en, this message translates to:
  /// **'This story is already on this device.'**
  String get storyAlreadyOnDevice;

  /// No description provided for @importStoryNeedsProfile.
  ///
  /// In en, this message translates to:
  /// **'Add a hero profile before importing a story.'**
  String get importStoryNeedsProfile;

  /// No description provided for @storyFileWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The password is wrong or the story file was changed.'**
  String get storyFileWrongPassword;

  /// No description provided for @storyFileInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a supported Iam - hero story file.'**
  String get storyFileInvalid;

  /// No description provided for @storyFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This story file is too large to open safely.'**
  String get storyFileTooLarge;

  /// No description provided for @storyFileReadFailed.
  ///
  /// In en, this message translates to:
  /// **'The selected story file could not be read.'**
  String get storyFileReadFailed;

  /// No description provided for @storyFileFailed.
  ///
  /// In en, this message translates to:
  /// **'The story file action could not be completed.'**
  String get storyFileFailed;

  /// No description provided for @storyFileNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This story file was created by a newer version of the app.'**
  String get storyFileNewerVersion;

  /// No description provided for @aiConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'AI connection'**
  String get aiConnectionTitle;

  /// No description provided for @aiConnectionBody.
  ///
  /// In en, this message translates to:
  /// **'Choose whether new stories come from the offline sample or from the AI running on your own family PC.'**
  String get aiConnectionBody;

  /// No description provided for @aiConnectionParentNotice.
  ///
  /// In en, this message translates to:
  /// **'These controls are for parents only. Children never see the PC address or the pairing.'**
  String get aiConnectionParentNotice;

  /// No description provided for @storyGeneratorMode.
  ///
  /// In en, this message translates to:
  /// **'Story generator'**
  String get storyGeneratorMode;

  /// No description provided for @demoGeneratorMode.
  ///
  /// In en, this message translates to:
  /// **'Demo · offline sample'**
  String get demoGeneratorMode;

  /// No description provided for @localAiGeneratorMode.
  ///
  /// In en, this message translates to:
  /// **'Local AI on the PC'**
  String get localAiGeneratorMode;

  /// No description provided for @storyGeneratorModeSaved.
  ///
  /// In en, this message translates to:
  /// **'Story generator updated'**
  String get storyGeneratorModeSaved;

  /// No description provided for @bridgeAddress.
  ///
  /// In en, this message translates to:
  /// **'PC bridge address'**
  String get bridgeAddress;

  /// No description provided for @bridgeAddressHint.
  ///
  /// In en, this message translates to:
  /// **'http://127.0.0.1:8765'**
  String get bridgeAddressHint;

  /// No description provided for @bridgeAddressInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a full address, for example http://192.168.1.20:8765.'**
  String get bridgeAddressInvalid;

  /// No description provided for @saveBridgeAddress.
  ///
  /// In en, this message translates to:
  /// **'Save address'**
  String get saveBridgeAddress;

  /// No description provided for @bridgeAddressSaved.
  ///
  /// In en, this message translates to:
  /// **'PC bridge address saved'**
  String get bridgeAddressSaved;

  /// No description provided for @testBridgeConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get testBridgeConnection;

  /// No description provided for @bridgeReachable.
  ///
  /// In en, this message translates to:
  /// **'The PC bridge answered. Version {version}.'**
  String bridgeReachable(String version);

  /// No description provided for @bridgeStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get bridgeStatusReady;

  /// No description provided for @bridgeStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get bridgeStatusUnavailable;

  /// No description provided for @bridgeLibraryStatus.
  ///
  /// In en, this message translates to:
  /// **'PC story library'**
  String get bridgeLibraryStatus;

  /// No description provided for @pairWithPc.
  ///
  /// In en, this message translates to:
  /// **'Pair with PC'**
  String get pairWithPc;

  /// No description provided for @pairDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Pair this device'**
  String get pairDeviceTitle;

  /// No description provided for @pairDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Look at the PC screen: it shows a 6-digit code for two minutes. Type that code here together with a name for this device.'**
  String get pairDeviceBody;

  /// No description provided for @pairingCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code from the PC'**
  String get pairingCode;

  /// No description provided for @pairingCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits shown on the PC.'**
  String get pairingCodeInvalid;

  /// No description provided for @pairedDeviceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name for this device'**
  String get pairedDeviceNameLabel;

  /// No description provided for @pairedDeviceNameHint.
  ///
  /// In en, this message translates to:
  /// **'Family tablet'**
  String get pairedDeviceNameHint;

  /// No description provided for @pairedDeviceNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name of up to {max} characters.'**
  String pairedDeviceNameInvalid(int max);

  /// No description provided for @confirmPairing.
  ///
  /// In en, this message translates to:
  /// **'Pair device'**
  String get confirmPairing;

  /// No description provided for @devicePaired.
  ///
  /// In en, this message translates to:
  /// **'Device paired with the PC'**
  String get devicePaired;

  /// No description provided for @devicePairedAs.
  ///
  /// In en, this message translates to:
  /// **'Paired with the PC as {name}'**
  String devicePairedAs(String name);

  /// No description provided for @deviceNotPaired.
  ///
  /// In en, this message translates to:
  /// **'This device is not paired with the PC yet.'**
  String get deviceNotPaired;

  /// No description provided for @forgetPairedDevice.
  ///
  /// In en, this message translates to:
  /// **'Forget this device'**
  String get forgetPairedDevice;

  /// No description provided for @forgetPairedDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Forget this pairing?'**
  String get forgetPairedDeviceTitle;

  /// No description provided for @forgetPairedDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'This device stops using the PC until it is paired again. Remove it on the PC as well if it should not stay listed there.'**
  String get forgetPairedDeviceBody;

  /// No description provided for @pairedDeviceForgotten.
  ///
  /// In en, this message translates to:
  /// **'Pairing removed from this device'**
  String get pairedDeviceForgotten;

  /// No description provided for @pairedDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices paired with the PC'**
  String get pairedDevicesTitle;

  /// No description provided for @pairedDevicesBody.
  ///
  /// In en, this message translates to:
  /// **'Everything listed here can reach the PC. Remove one and it has to pair again.'**
  String get pairedDevicesBody;

  /// No description provided for @pairedDevicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'The PC lists no paired devices.'**
  String get pairedDevicesEmpty;

  /// No description provided for @pairedDeviceThisDevice.
  ///
  /// In en, this message translates to:
  /// **'{name} · this device'**
  String pairedDeviceThisDevice(String name);

  /// No description provided for @pairedDeviceSince.
  ///
  /// In en, this message translates to:
  /// **'Paired {date}'**
  String pairedDeviceSince(String date);

  /// No description provided for @pairedDeviceLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date}'**
  String pairedDeviceLastSeen(String date);

  /// No description provided for @pairedDeviceNeverSeen.
  ///
  /// In en, this message translates to:
  /// **'Not used since pairing'**
  String get pairedDeviceNeverSeen;

  /// No description provided for @removePairedDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removePairedDevice;

  /// No description provided for @removePairedDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removePairedDeviceTitle(String name);

  /// No description provided for @removePairedDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'That device loses access to the PC at once. It can pair again with a new code.'**
  String get removePairedDeviceBody;

  /// No description provided for @pairedDeviceRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer reach the PC'**
  String pairedDeviceRemoved(String name);

  /// No description provided for @openAiConnectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Open AI connection settings'**
  String get openAiConnectionSettings;

  /// No description provided for @localAiModeNotice.
  ///
  /// In en, this message translates to:
  /// **'Stories are written by the AI on your family PC. The PC, its bridge, and its model must be running.'**
  String get localAiModeNotice;

  /// No description provided for @localAiSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Sending the request to the PC…'**
  String get localAiSubmitting;

  /// No description provided for @localAiQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the PC to start.'**
  String get localAiQueued;

  /// No description provided for @localAiQueuedPosition.
  ///
  /// In en, this message translates to:
  /// **'Waiting on the PC · {position} in line.'**
  String localAiQueuedPosition(int position);

  /// No description provided for @localAiWriting.
  ///
  /// In en, this message translates to:
  /// **'The PC is writing the story…'**
  String get localAiWriting;

  /// No description provided for @localAiChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the finished pages…'**
  String get localAiChecking;

  /// No description provided for @bridgeUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The PC did not answer. Check that the bridge is running and that the address is correct.'**
  String get bridgeUnreachable;

  /// No description provided for @bridgeBlockedByBrowser.
  ///
  /// In en, this message translates to:
  /// **'The browser did not let this page contact the PC. On the PC itself, or on a device that runs Tailscale, open the browser\'s site settings for this page, set \"Local network access\" to Allow, and reload. If it still fails, check that the bridge is running and that the address is correct.'**
  String get bridgeBlockedByBrowser;

  /// No description provided for @bridgeTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The PC took too long to answer.'**
  String get bridgeTimedOut;

  /// No description provided for @bridgeNotPaired.
  ///
  /// In en, this message translates to:
  /// **'Pair this device with the PC before generating a story there.'**
  String get bridgeNotPaired;

  /// No description provided for @bridgeUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'The PC refused this device. Pair it again.'**
  String get bridgeUnauthorized;

  /// No description provided for @bridgeRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many pairing requests. Wait a minute and try again.'**
  String get bridgeRateLimited;

  /// No description provided for @bridgePairingNotFound.
  ///
  /// In en, this message translates to:
  /// **'That pairing is no longer waiting. Start a new one.'**
  String get bridgePairingNotFound;

  /// No description provided for @bridgePairingExpired.
  ///
  /// In en, this message translates to:
  /// **'The code expired. Ask the PC for a new one.'**
  String get bridgePairingExpired;

  /// No description provided for @bridgeInvalidPairingCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not correct. Five wrong codes cancel the pairing.'**
  String get bridgeInvalidPairingCode;

  /// No description provided for @bridgeInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'The PC refused this story request.'**
  String get bridgeInvalidRequest;

  /// No description provided for @bridgeDeviceNotFound.
  ///
  /// In en, this message translates to:
  /// **'The PC no longer lists that device.'**
  String get bridgeDeviceNotFound;

  /// No description provided for @bridgeCannotRemoveThisDevice.
  ///
  /// In en, this message translates to:
  /// **'Use “Forget this device” to unpair this device.'**
  String get bridgeCannotRemoveThisDevice;

  /// No description provided for @bridgeJobNotFound.
  ///
  /// In en, this message translates to:
  /// **'The PC no longer knows this story request.'**
  String get bridgeJobNotFound;

  /// No description provided for @bridgeGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'The PC could not finish the story. Nothing was saved.'**
  String get bridgeGenerationFailed;

  /// No description provided for @bridgeGenerationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Story generation was cancelled. Nothing was saved.'**
  String get bridgeGenerationCancelled;

  /// No description provided for @bridgeInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The PC answered with something this app cannot read.'**
  String get bridgeInvalidResponse;

  /// No description provided for @bridgeProblem.
  ///
  /// In en, this message translates to:
  /// **'The PC bridge reported a problem.'**
  String get bridgeProblem;

  /// No description provided for @bridgeStoryNotFound.
  ///
  /// In en, this message translates to:
  /// **'The PC no longer has this story.'**
  String get bridgeStoryNotFound;

  /// No description provided for @librarySyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline story library'**
  String get librarySyncTitle;

  /// No description provided for @librarySyncBody.
  ///
  /// In en, this message translates to:
  /// **'Bring the family\'s stories from the PC onto this device so they can be read when the PC is off.'**
  String get librarySyncBody;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @librarySyncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing with the PC…'**
  String get librarySyncRunning;

  /// No description provided for @librarySyncNever.
  ///
  /// In en, this message translates to:
  /// **'This device has not synced with the PC yet.'**
  String get librarySyncNever;

  /// No description provided for @librarySyncLastRun.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {moment}'**
  String librarySyncLastRun(String moment);

  /// No description provided for @librarySyncResult.
  ///
  /// In en, this message translates to:
  /// **'{added} new · {updated} updated · {removed} removed'**
  String librarySyncResult(int added, int updated, int removed);

  /// No description provided for @librarySyncUpToDate.
  ///
  /// In en, this message translates to:
  /// **'This device already matches the PC.'**
  String get librarySyncUpToDate;

  /// No description provided for @librarySyncPendingProfilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a hero profile'**
  String get librarySyncPendingProfilesTitle;

  /// No description provided for @librarySyncPendingProfile.
  ///
  /// In en, this message translates to:
  /// **'{count} stories for {name} stay on the PC: this device has no profile for that child.'**
  String librarySyncPendingProfile(int count, String name);

  /// No description provided for @librarySyncPendingProfilesBody.
  ///
  /// In en, this message translates to:
  /// **'A child\'s profile belongs to the device it was created on. Restore that device\'s backup here, or create stories for this child from this device, and their stories will sync too.'**
  String get librarySyncPendingProfilesBody;

  /// No description provided for @removedStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories removed from this device'**
  String get removedStoriesTitle;

  /// No description provided for @removedStoriesBody.
  ///
  /// In en, this message translates to:
  /// **'{count} stories were removed from this device only. They are still on the PC, and sync leaves them alone until you ask for them.'**
  String removedStoriesBody(int count);

  /// No description provided for @redownloadRemovedStories.
  ///
  /// In en, this message translates to:
  /// **'Download them again'**
  String get redownloadRemovedStories;

  /// No description provided for @redownloadRemovedStoriesDone.
  ///
  /// In en, this message translates to:
  /// **'The next sync will bring those stories back'**
  String get redownloadRemovedStoriesDone;

  /// No description provided for @deleteBridgeStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should this story be deleted?'**
  String get deleteBridgeStoryTitle;

  /// No description provided for @deleteBridgeStoryBody.
  ///
  /// In en, this message translates to:
  /// **'This story is also in the library on the family PC, so there are two different things you can do.'**
  String get deleteBridgeStoryBody;

  /// No description provided for @removeStoryFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove from this device'**
  String get removeStoryFromDevice;

  /// No description provided for @removeStoryFromDeviceDetail.
  ///
  /// In en, this message translates to:
  /// **'Deletes the copy here. The story stays on the PC, and this device will not download it again until you ask for it.'**
  String get removeStoryFromDeviceDetail;

  /// No description provided for @deleteStoryEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Delete everywhere'**
  String get deleteStoryEverywhere;

  /// No description provided for @deleteStoryEverywhereDetail.
  ///
  /// In en, this message translates to:
  /// **'Deletes the story on the PC and on every device in the family. This cannot be undone, and the PC has to be reachable.'**
  String get deleteStoryEverywhereDetail;

  /// No description provided for @storyRemovedFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Story removed from this device'**
  String get storyRemovedFromDevice;

  /// No description provided for @storyDeletedEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Story deleted on the PC and on every device'**
  String get storyDeletedEverywhere;

  /// No description provided for @storyAlreadyDeletedEverywhere.
  ///
  /// In en, this message translates to:
  /// **'That story had already been deleted for the whole family'**
  String get storyAlreadyDeletedEverywhere;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @illustrateStory.
  ///
  /// In en, this message translates to:
  /// **'Illustrate this story'**
  String get illustrateStory;

  /// No description provided for @illustrateStoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Make pictures for this story?'**
  String get illustrateStoryTitle;

  /// No description provided for @illustrateStoryBody.
  ///
  /// In en, this message translates to:
  /// **'The family PC draws one picture for every page. That takes a few minutes per page, so leave the PC on until it is finished. You can stop at any time and the pictures that are already done are kept.'**
  String get illustrateStoryBody;

  /// No description provided for @startIllustrating.
  ///
  /// In en, this message translates to:
  /// **'Make the pictures'**
  String get startIllustrating;

  /// No description provided for @stopIllustrating.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopIllustrating;

  /// No description provided for @illustrationsSendingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Sending the hero photo to the PC…'**
  String get illustrationsSendingPhoto;

  /// No description provided for @illustrationsSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Asking the PC to start drawing…'**
  String get illustrationsSubmitting;

  /// No description provided for @illustrationsDrawingAny.
  ///
  /// In en, this message translates to:
  /// **'The PC is drawing the pictures…'**
  String get illustrationsDrawingAny;

  /// No description provided for @illustrationsDrawing.
  ///
  /// In en, this message translates to:
  /// **'Drawing picture {done} of {total}…'**
  String illustrationsDrawing(int done, int total);

  /// No description provided for @illustrationsDownloading.
  ///
  /// In en, this message translates to:
  /// **'Bringing the finished pictures to this device…'**
  String get illustrationsDownloading;

  /// No description provided for @illustrationsReady.
  ///
  /// In en, this message translates to:
  /// **'{count} pictures are ready.'**
  String illustrationsReady(int count);

  /// No description provided for @illustrationsPartlyReady.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pictures are ready. The PC could not draw the rest.'**
  String illustrationsPartlyReady(int done, int total);

  /// No description provided for @illustrationsNoneDrawn.
  ///
  /// In en, this message translates to:
  /// **'The PC could not draw any pictures.'**
  String get illustrationsNoneDrawn;

  /// No description provided for @illustrationsAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'Every page already has its picture.'**
  String get illustrationsAlreadyDone;

  /// No description provided for @illustrationsStopped.
  ///
  /// In en, this message translates to:
  /// **'Drawing stopped. The pictures that were finished are kept.'**
  String get illustrationsStopped;

  /// No description provided for @illustrationsNotFetched.
  ///
  /// In en, this message translates to:
  /// **'{count} pictures could not be brought to this device.'**
  String illustrationsNotFetched(int count);

  /// No description provided for @referencePhotoSkipped.
  ///
  /// In en, this message translates to:
  /// **'The hero photo could not be used, so the faces in the pictures are not their own.'**
  String get referencePhotoSkipped;

  /// No description provided for @librarySyncPictures.
  ///
  /// In en, this message translates to:
  /// **'{count} new pictures'**
  String librarySyncPictures(int count);

  /// No description provided for @bridgeProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'The PC does not know this child yet.'**
  String get bridgeProfileNotFound;

  /// No description provided for @bridgePhotoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That photo is too large for the PC.'**
  String get bridgePhotoTooLarge;

  /// No description provided for @bridgeUnsupportedImage.
  ///
  /// In en, this message translates to:
  /// **'The PC can only use a JPEG or a PNG photo.'**
  String get bridgeUnsupportedImage;

  /// No description provided for @bridgeIllustrationNotFound.
  ///
  /// In en, this message translates to:
  /// **'The PC no longer has that picture.'**
  String get bridgeIllustrationNotFound;

  /// No description provided for @bridgeIllustrationNotReady.
  ///
  /// In en, this message translates to:
  /// **'That picture has not been made yet.'**
  String get bridgeIllustrationNotReady;

  /// No description provided for @heroSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'How the hero is drawn'**
  String get heroSheetTitle;

  /// No description provided for @heroSheetIntro.
  ///
  /// In en, this message translates to:
  /// **'The PC reads this child\'s photo once and draws the same hero in every story. You decide what that hero always wears and carries.'**
  String get heroSheetIntro;

  /// No description provided for @heroSheetReadFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'Read from the photo'**
  String get heroSheetReadFromPhoto;

  /// No description provided for @heroSheetHair.
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get heroSheetHair;

  /// No description provided for @heroSheetSkinTone.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get heroSheetSkinTone;

  /// No description provided for @heroSheetEyeColor.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get heroSheetEyeColor;

  /// No description provided for @heroSheetNotReadYet.
  ///
  /// In en, this message translates to:
  /// **'The PC has not read this photo yet.'**
  String get heroSheetNotReadYet;

  /// No description provided for @heroSheetOutfit.
  ///
  /// In en, this message translates to:
  /// **'Always wears'**
  String get heroSheetOutfit;

  /// No description provided for @heroSheetProp.
  ///
  /// In en, this message translates to:
  /// **'Always carries'**
  String get heroSheetProp;

  /// No description provided for @heroSheetWardrobeHelper.
  ///
  /// In en, this message translates to:
  /// **'A short phrase in English, because the drawing model reads English.'**
  String get heroSheetWardrobeHelper;

  /// No description provided for @heroSheetReadAgain.
  ///
  /// In en, this message translates to:
  /// **'Read again from the photo'**
  String get heroSheetReadAgain;

  /// No description provided for @heroSheetRereadDone.
  ///
  /// In en, this message translates to:
  /// **'The PC read the photo again.'**
  String get heroSheetRereadDone;

  /// No description provided for @heroSheetRereadPending.
  ///
  /// In en, this message translates to:
  /// **'The PC is busy. It will read the photo again shortly.'**
  String get heroSheetRereadPending;

  /// No description provided for @heroSheetRereadFailed.
  ///
  /// In en, this message translates to:
  /// **'The PC could not read the photo again.'**
  String get heroSheetRereadFailed;

  /// No description provided for @heroSheetSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'What the hero wears could not be saved on the PC.'**
  String get heroSheetSaveFailed;

  /// No description provided for @heroSheetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The PC did not answer, so the hero\'s look is not shown.'**
  String get heroSheetUnavailable;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything a parent decides for this device.'**
  String get settingsSubtitle;

  /// No description provided for @settingsFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get settingsFamilyTitle;

  /// No description provided for @settingsFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'The heroes on this device, and the language the app speaks.'**
  String get settingsFamilyBody;

  /// No description provided for @familyPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People in stories'**
  String get familyPeopleTitle;

  /// No description provided for @familyPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody saved yet} one{1 person} other{{count} people}}'**
  String familyPeopleCount(int count);

  /// No description provided for @familyPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Mum, Dad, sisters, brothers, grandparents and friends who can join a story. Photos stay on this device.'**
  String get familyPeopleBody;

  /// No description provided for @familyPeopleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody saved yet'**
  String get familyPeopleEmptyTitle;

  /// No description provided for @familyPeopleEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the people a story can include.'**
  String get familyPeopleEmptyBody;

  /// No description provided for @addFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get addFamilyMember;

  /// No description provided for @editFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Edit person'**
  String get editFamilyMember;

  /// No description provided for @familyMemberName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get familyMemberName;

  /// No description provided for @familyMemberNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get familyMemberNameRequired;

  /// No description provided for @familyMemberRole.
  ///
  /// In en, this message translates to:
  /// **'Who is this?'**
  String get familyMemberRole;

  /// No description provided for @familyRoleMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get familyRoleMother;

  /// No description provided for @familyRoleFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get familyRoleFather;

  /// No description provided for @familyRoleSister.
  ///
  /// In en, this message translates to:
  /// **'Sister'**
  String get familyRoleSister;

  /// No description provided for @familyRoleBrother.
  ///
  /// In en, this message translates to:
  /// **'Brother'**
  String get familyRoleBrother;

  /// No description provided for @familyRoleGrandmother.
  ///
  /// In en, this message translates to:
  /// **'Grandmother'**
  String get familyRoleGrandmother;

  /// No description provided for @familyRoleGrandfather.
  ///
  /// In en, this message translates to:
  /// **'Grandfather'**
  String get familyRoleGrandfather;

  /// No description provided for @familyRoleFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get familyRoleFriend;

  /// No description provided for @familyRoleOther.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get familyRoleOther;

  /// No description provided for @familyMemberLooks.
  ///
  /// In en, this message translates to:
  /// **'What they look like (optional)'**
  String get familyMemberLooks;

  /// No description provided for @familyMemberLooksHint.
  ///
  /// In en, this message translates to:
  /// **'Hair, glasses, a scarf'**
  String get familyMemberLooksHint;

  /// No description provided for @familyMemberPhotoNote.
  ///
  /// In en, this message translates to:
  /// **'The photo stays on this device. It is sent to draw a story only after you agree each time.'**
  String get familyMemberPhotoNote;

  /// No description provided for @familyMemberSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get familyMemberSave;

  /// No description provided for @familyMemberDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String familyMemberDeleteTitle(String name);

  /// No description provided for @familyMemberDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Their photo is removed from this device.'**
  String get familyMemberDeleteBody;

  /// No description provided for @familyMemberLimit.
  ///
  /// In en, this message translates to:
  /// **'You can save up to {count} people.'**
  String familyMemberLimit(int count);

  /// No description provided for @familyMemberSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get familyMemberSaveFailed;

  /// No description provided for @settingsReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get settingsReadingTitle;

  /// No description provided for @settingsReadingBody.
  ///
  /// In en, this message translates to:
  /// **'How story pages look, and how they are read aloud.'**
  String get settingsReadingBody;

  /// No description provided for @settingsPcTitle.
  ///
  /// In en, this message translates to:
  /// **'The PC'**
  String get settingsPcTitle;

  /// No description provided for @settingsPcBody.
  ///
  /// In en, this message translates to:
  /// **'Where stories are written, which devices the PC trusts, and the offline library.'**
  String get settingsPcBody;

  /// No description provided for @settingsSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get settingsSafetyTitle;

  /// No description provided for @settingsSafetyBody.
  ///
  /// In en, this message translates to:
  /// **'The parent PIN, and each child\'s story language, ideas and topics to avoid.'**
  String get settingsSafetyBody;

  /// No description provided for @settingsDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsDataTitle;

  /// No description provided for @settingsDataBody.
  ///
  /// In en, this message translates to:
  /// **'Backups, what stays on this device, and deleting all of it.'**
  String get settingsDataBody;

  /// No description provided for @settingsAboutSummary.
  ///
  /// In en, this message translates to:
  /// **'What this app is and what writes its stories'**
  String get settingsAboutSummary;

  /// No description provided for @appsTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get appsTitle;

  /// No description provided for @appsSummary.
  ///
  /// In en, this message translates to:
  /// **'Iam - hero for Android and iPhone'**
  String get appsSummary;

  /// No description provided for @appsBody.
  ///
  /// In en, this message translates to:
  /// **'Put Iam - hero on a phone or tablet.'**
  String get appsBody;

  /// No description provided for @appsAndroidTitle.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get appsAndroidTitle;

  /// No description provided for @appsAndroidDownload.
  ///
  /// In en, this message translates to:
  /// **'Download for Android (APK)'**
  String get appsAndroidDownload;

  /// No description provided for @appsAndroidOpen.
  ///
  /// In en, this message translates to:
  /// **'Press the button on your phone, then open the downloaded file.'**
  String get appsAndroidOpen;

  /// No description provided for @appsAndroidAllow.
  ///
  /// In en, this message translates to:
  /// **'If Android asks, allow your browser to install apps, then press Install.'**
  String get appsAndroidAllow;

  /// No description provided for @appsAndroidUpdate.
  ///
  /// In en, this message translates to:
  /// **'To update, download again and install the new version over the old one. Your books stay.'**
  String get appsAndroidUpdate;

  /// No description provided for @appsIphoneTitle.
  ///
  /// In en, this message translates to:
  /// **'iPhone and iPad'**
  String get appsIphoneTitle;

  /// No description provided for @appsIphoneHome.
  ///
  /// In en, this message translates to:
  /// **'The easy way: open the website in Safari, press Share, then Add to Home Screen. No file is needed.'**
  String get appsIphoneHome;

  /// No description provided for @appsIphoneDownload.
  ///
  /// In en, this message translates to:
  /// **'Download for iPhone (IPA)'**
  String get appsIphoneDownload;

  /// No description provided for @appsIphoneSideload.
  ///
  /// In en, this message translates to:
  /// **'To use the app file instead, download it on a computer and install it with Sideloadly (sideloadly.io) and your family’s own Apple ID. The file is unsigned, so it cannot be opened directly on the iPhone.'**
  String get appsIphoneSideload;

  /// No description provided for @appsIphoneRenew.
  ///
  /// In en, this message translates to:
  /// **'With a free Apple ID, the app must be renewed from the computer every 7 days.'**
  String get appsIphoneRenew;

  /// No description provided for @appsThisDevice.
  ///
  /// In en, this message translates to:
  /// **'For this device'**
  String get appsThisDevice;

  /// No description provided for @appsGoodToKnow.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get appsGoodToKnow;

  /// No description provided for @appsBooksStay.
  ///
  /// In en, this message translates to:
  /// **'Books stay where they were made. An app and a browser each have their own shelf, even on the same phone. To move books, save a backup file in Settings > {page} and restore it in the other place.'**
  String appsBooksStay(String page);

  /// No description provided for @appsPasswordOnce.
  ///
  /// In en, this message translates to:
  /// **'In the app, a parent enters the family password once.'**
  String get appsPasswordOnce;

  /// No description provided for @appsUpdateHere.
  ///
  /// In en, this message translates to:
  /// **'To check for an update, open this page on the website and compare the version numbers.'**
  String get appsUpdateHere;

  /// No description provided for @appsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appsVersion(String version);

  /// No description provided for @appsVersionNone.
  ///
  /// In en, this message translates to:
  /// **'This version was built by hand and has no number.'**
  String get appsVersionNone;

  /// No description provided for @appsLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link: {link}'**
  String appsLinkFailed(String link);

  /// No description provided for @cloudPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Family password'**
  String get cloudPasswordTitle;

  /// No description provided for @cloudPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the password you use on the website. It is kept only in this device’s protected storage, sent only to your family’s own site, and is never part of a backup.'**
  String get cloudPasswordBody;

  /// No description provided for @cloudPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get cloudPasswordShow;

  /// No description provided for @cloudPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the password'**
  String get cloudPasswordHide;

  /// No description provided for @cloudPasswordCheck.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get cloudPasswordCheck;

  /// No description provided for @cloudPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'The password is right. You can make stories now.'**
  String get cloudPasswordSaved;

  /// No description provided for @cloudPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'That password was not accepted. Check for capital letters and try again.'**
  String get cloudPasswordWrong;

  /// No description provided for @cloudPasswordUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The website did not answer. Check the internet connection, then try again.'**
  String get cloudPasswordUnreachable;

  /// No description provided for @cloudPasswordNotKept.
  ///
  /// In en, this message translates to:
  /// **'This device could not keep the password. Try again.'**
  String get cloudPasswordNotKept;

  /// No description provided for @cloudPasswordForget.
  ///
  /// In en, this message translates to:
  /// **'Remove the password from this device'**
  String get cloudPasswordForget;

  /// No description provided for @cloudPasswordEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter the family password'**
  String get cloudPasswordEnter;

  /// No description provided for @cloudPasswordNeeded.
  ///
  /// In en, this message translates to:
  /// **'Before this device can make stories, a parent enters the family password once.'**
  String get cloudPasswordNeeded;

  /// No description provided for @cloudPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'The family password was changed. Enter the new one to go on.'**
  String get cloudPasswordChanged;

  /// No description provided for @cloudPasswordWebsite.
  ///
  /// In en, this message translates to:
  /// **'Only the Android and iPhone apps need this. On the website, your browser asks for the password.'**
  String get cloudPasswordWebsite;

  /// No description provided for @cloudAccessReady.
  ///
  /// In en, this message translates to:
  /// **'Entered on this device'**
  String get cloudAccessReady;

  /// No description provided for @cloudAccessMissing.
  ///
  /// In en, this message translates to:
  /// **'Not entered yet'**
  String get cloudAccessMissing;

  /// No description provided for @cloudAccessRefused.
  ///
  /// In en, this message translates to:
  /// **'No longer accepted'**
  String get cloudAccessRefused;

  /// No description provided for @cloudNoAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'This app cannot make stories'**
  String get cloudNoAddressTitle;

  /// No description provided for @cloudNoAddressBody.
  ///
  /// In en, this message translates to:
  /// **'This copy of the app was built without the address of your family’s website, so it cannot make new stories. Everything else works.'**
  String get cloudNoAddressBody;

  /// No description provided for @cloudSignedOut.
  ///
  /// In en, this message translates to:
  /// **'The family password is missing or was changed. Enter it, then continue. Finished pages are kept.'**
  String get cloudSignedOut;

  /// No description provided for @settingsNoHeroes.
  ///
  /// In en, this message translates to:
  /// **'No hero profiles on this device yet'**
  String get settingsNoHeroes;

  /// No description provided for @settingsReadingTextSizeValue.
  ///
  /// In en, this message translates to:
  /// **'Text size: {size}'**
  String settingsReadingTextSizeValue(String size);

  /// No description provided for @settingsReadingMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get settingsReadingMixed;

  /// No description provided for @settingsReadingEasyOn.
  ///
  /// In en, this message translates to:
  /// **'easy-reading font on'**
  String get settingsReadingEasyOn;

  /// No description provided for @settingsReadingEasyOff.
  ///
  /// In en, this message translates to:
  /// **'easy-reading font off'**
  String get settingsReadingEasyOff;

  /// No description provided for @settingsReadingEasySome.
  ///
  /// In en, this message translates to:
  /// **'easy-reading font for some heroes'**
  String get settingsReadingEasySome;

  /// No description provided for @settingsPcDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo stories'**
  String get settingsPcDemo;

  /// No description provided for @settingsPcNotPaired.
  ///
  /// In en, this message translates to:
  /// **'The PC · not paired yet'**
  String get settingsPcNotPaired;

  /// No description provided for @settingsPcPaired.
  ///
  /// In en, this message translates to:
  /// **'Paired with the PC'**
  String get settingsPcPaired;

  /// No description provided for @settingsPcNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'not synced yet'**
  String get settingsPcNeverSynced;

  /// No description provided for @settingsPcSyncedAt.
  ///
  /// In en, this message translates to:
  /// **'synced {moment}'**
  String settingsPcSyncedAt(String moment);

  /// No description provided for @settingsSafetyPinOn.
  ///
  /// In en, this message translates to:
  /// **'Parent PIN on'**
  String get settingsSafetyPinOn;

  /// No description provided for @settingsSafetyPinOff.
  ///
  /// In en, this message translates to:
  /// **'No parent PIN'**
  String get settingsSafetyPinOff;

  /// No description provided for @settingsDataSummary.
  ///
  /// In en, this message translates to:
  /// **'Stories on this device: {count}'**
  String settingsDataSummary(int count);

  /// No description provided for @settingsNarrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading aloud'**
  String get settingsNarrationTitle;

  /// No description provided for @settingsNarrationBody.
  ///
  /// In en, this message translates to:
  /// **'Reading speed, how much is read, and the sleep timer are chosen in the reader each time a story is read aloud. None of it is stored on this device.'**
  String get settingsNarrationBody;

  /// No description provided for @settingsDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Cannot be undone'**
  String get settingsDangerZone;

  /// No description provided for @nameSpellingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Name in each language'**
  String get nameSpellingsTitle;

  /// No description provided for @nameSpellingsBody.
  ///
  /// In en, this message translates to:
  /// **'How {name}\'s name is written in each story language. Leave one empty to use the name exactly as you typed it.'**
  String nameSpellingsBody(String name);

  /// No description provided for @nameSpellingsHint.
  ///
  /// In en, this message translates to:
  /// **'Same name, that language\'s letters'**
  String get nameSpellingsHint;

  /// No description provided for @suggestNameSpellings.
  ///
  /// In en, this message translates to:
  /// **'Ask the PC'**
  String get suggestNameSpellings;

  /// No description provided for @nameSpellingsSuggesting.
  ///
  /// In en, this message translates to:
  /// **'Asking the PC how to write the name…'**
  String get nameSpellingsSuggesting;

  /// No description provided for @nameSpellingsSuggested.
  ///
  /// In en, this message translates to:
  /// **'The PC filled these in. Check them before you save.'**
  String get nameSpellingsSuggested;

  /// No description provided for @nameSpellingsSuggestFailed.
  ///
  /// In en, this message translates to:
  /// **'The PC could not suggest spellings. You can type them yourself.'**
  String get nameSpellingsSuggestFailed;

  /// No description provided for @nameSpellingsNeedName.
  ///
  /// In en, this message translates to:
  /// **'Type the name first.'**
  String get nameSpellingsNeedName;

  /// No description provided for @nameSpellingsNeedPc.
  ///
  /// In en, this message translates to:
  /// **'Connect the family PC to have these filled in for you.'**
  String get nameSpellingsNeedPc;

  /// No description provided for @nameSpellingTooLong.
  ///
  /// In en, this message translates to:
  /// **'That is too long for a name.'**
  String get nameSpellingTooLong;

  /// No description provided for @cloudConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Use the photo of {name}?'**
  String cloudConsentTitle(String name);

  /// No description provided for @cloudNotice.
  ///
  /// In en, this message translates to:
  /// **'Cloudflare AI receives a resized photo, a close-up of the face, a short description of how the hero looks, age, gender, story ideas, preferences and exclusions. The hero’s name stays on this device; the names and descriptions of family members you choose for a story are sent. Keep private details out of prompts. Books stay on this device.'**
  String get cloudNotice;

  /// No description provided for @cloudWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Send the words of this story?'**
  String get cloudWordsTitle;

  /// No description provided for @cloudWordsNotice.
  ///
  /// In en, this message translates to:
  /// **'Only the story’s words, the reading age and your content rules go to Cloudflare AI. No photo or picture is sent, and the hero’s name is replaced first.'**
  String get cloudWordsNotice;

  /// No description provided for @cloudAccept.
  ///
  /// In en, this message translates to:
  /// **'Allow for this book'**
  String get cloudAccept;

  /// No description provided for @cloudConsentPeople.
  ///
  /// In en, this message translates to:
  /// **'Photos of these people are also sent, so they look like themselves in the pictures. Untick a person to draw them from words only.'**
  String get cloudConsentPeople;

  /// No description provided for @cloudQuota.
  ///
  /// In en, this message translates to:
  /// **'The AI limit was reached. Retry the saved request later.'**
  String get cloudQuota;

  /// No description provided for @cloudFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not finish this book. Check your connection and retry the saved request.'**
  String get cloudFailed;

  /// No description provided for @cloudStorageFull.
  ///
  /// In en, this message translates to:
  /// **'This device has no room left for the pictures. Finished pages are kept. Free some space, then continue.'**
  String get cloudStorageFull;

  /// No description provided for @generationPicturesDrawn.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total, plural, =1{1 picture} other{{total} pictures}} drawn'**
  String generationPicturesDrawn(int done, int total);

  /// No description provided for @keepWithoutPictures.
  ///
  /// In en, this message translates to:
  /// **'Keep without the missing pictures'**
  String get keepWithoutPictures;

  /// No description provided for @liveStageWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing the story'**
  String get liveStageWriting;

  /// No description provided for @liveStageHero.
  ///
  /// In en, this message translates to:
  /// **'Getting the hero ready'**
  String get liveStageHero;

  /// No description provided for @liveStageFinishing.
  ///
  /// In en, this message translates to:
  /// **'Putting the book together'**
  String get liveStageFinishing;

  /// No description provided for @liveKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep this app open while the book is made. Closing it stops the work. Open the app again and tap the arrow on this book to pick up where it stopped.'**
  String get liveKeepOpen;

  /// No description provided for @liveDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'Draft pictures, not approved yet. Only a parent can see them here.'**
  String get liveDraftNotice;

  /// No description provided for @liveEstimate.
  ///
  /// In en, this message translates to:
  /// **'About {minutes, plural, =1{1 minute} other{{minutes} minutes}} left'**
  String liveEstimate(int minutes);

  /// No description provided for @liveBookInProgress.
  ///
  /// In en, this message translates to:
  /// **'A book is being made'**
  String get liveBookInProgress;

  /// No description provided for @liveSeeProgress.
  ///
  /// In en, this message translates to:
  /// **'See how far it is'**
  String get liveSeeProgress;

  /// No description provided for @cloudQuotaDaily.
  ///
  /// In en, this message translates to:
  /// **'Today\'s free AI allowance is used up. It starts again at {time}. Finished pages are kept.'**
  String cloudQuotaDaily(String time);

  /// No description provided for @cloudQuotaShort.
  ///
  /// In en, this message translates to:
  /// **'The AI is busy for a moment. Wait a few minutes, then continue.'**
  String get cloudQuotaShort;

  /// No description provided for @storyFlavors.
  ///
  /// In en, this message translates to:
  /// **'Story flavors'**
  String get storyFlavors;

  /// No description provided for @islamicFlavor.
  ///
  /// In en, this message translates to:
  /// **'Islamic'**
  String get islamicFlavor;

  /// No description provided for @funnyFlavor.
  ///
  /// In en, this message translates to:
  /// **'Funny'**
  String get funnyFlavor;

  /// No description provided for @learningFlavor.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get learningFlavor;

  /// No description provided for @bedtimeFlavor.
  ///
  /// In en, this message translates to:
  /// **'Bedtime'**
  String get bedtimeFlavor;

  /// No description provided for @surpriseBook.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get surpriseBook;

  /// No description provided for @ramadanWorld.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadanWorld;

  /// No description provided for @spaceWorld.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get spaceWorld;

  /// No description provided for @oceanWorld.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get oceanWorld;

  /// No description provided for @dinoWorld.
  ///
  /// In en, this message translates to:
  /// **'Dinosaurs'**
  String get dinoWorld;

  /// No description provided for @castleWorld.
  ///
  /// In en, this message translates to:
  /// **'Castle'**
  String get castleWorld;

  /// No description provided for @dreamWorld.
  ///
  /// In en, this message translates to:
  /// **'Dreams'**
  String get dreamWorld;

  /// No description provided for @ramadanIdea.
  ///
  /// In en, this message translates to:
  /// **'Ramadan nights in Egypt'**
  String get ramadanIdea;

  /// No description provided for @spaceIdea.
  ///
  /// In en, this message translates to:
  /// **'A rocket trip to Saturn'**
  String get spaceIdea;

  /// No description provided for @oceanIdea.
  ///
  /// In en, this message translates to:
  /// **'A hidden city under the sea'**
  String get oceanIdea;

  /// No description provided for @dinoIdea.
  ///
  /// In en, this message translates to:
  /// **'An adventure with a baby dinosaur'**
  String get dinoIdea;

  /// No description provided for @castleIdea.
  ///
  /// In en, this message translates to:
  /// **'A castle above the clouds'**
  String get castleIdea;

  /// No description provided for @dreamIdea.
  ///
  /// In en, this message translates to:
  /// **'A sleepy fox on the moon'**
  String get dreamIdea;

  /// No description provided for @surpriseIdea01.
  ///
  /// In en, this message translates to:
  /// **'A tiny star that lost its twinkle'**
  String get surpriseIdea01;

  /// No description provided for @surpriseIdea02.
  ///
  /// In en, this message translates to:
  /// **'A picnic on a friendly comet'**
  String get surpriseIdea02;

  /// No description provided for @surpriseIdea03.
  ///
  /// In en, this message translates to:
  /// **'A robot who wants to learn to dance'**
  String get surpriseIdea03;

  /// No description provided for @surpriseIdea04.
  ///
  /// In en, this message translates to:
  /// **'A turtle who carries a lighthouse'**
  String get surpriseIdea04;

  /// No description provided for @surpriseIdea05.
  ///
  /// In en, this message translates to:
  /// **'A seahorse race through the coral'**
  String get surpriseIdea05;

  /// No description provided for @surpriseIdea06.
  ///
  /// In en, this message translates to:
  /// **'A message in a bottle from a faraway friend'**
  String get surpriseIdea06;

  /// No description provided for @surpriseIdea07.
  ///
  /// In en, this message translates to:
  /// **'A baby dragon who is afraid of fire'**
  String get surpriseIdea07;

  /// No description provided for @surpriseIdea08.
  ///
  /// In en, this message translates to:
  /// **'A little dinosaur who finds a giant egg'**
  String get surpriseIdea08;

  /// No description provided for @surpriseIdea09.
  ///
  /// In en, this message translates to:
  /// **'A dinosaur who loves to paint'**
  String get surpriseIdea09;

  /// No description provided for @surpriseIdea10.
  ///
  /// In en, this message translates to:
  /// **'A knight who is scared of the dark'**
  String get surpriseIdea10;

  /// No description provided for @surpriseIdea11.
  ///
  /// In en, this message translates to:
  /// **'A castle where every room has a different season'**
  String get surpriseIdea11;

  /// No description provided for @surpriseIdea12.
  ///
  /// In en, this message translates to:
  /// **'A cloud that wants to touch the mountains'**
  String get surpriseIdea12;

  /// No description provided for @surpriseIdea13.
  ///
  /// In en, this message translates to:
  /// **'A bedtime lantern that visits sleepy animals'**
  String get surpriseIdea13;

  /// No description provided for @surpriseIdea14.
  ///
  /// In en, this message translates to:
  /// **'A cat who sails on a pillow boat'**
  String get surpriseIdea14;

  /// No description provided for @surpriseIdea15.
  ///
  /// In en, this message translates to:
  /// **'A rainbow slide into the dream forest'**
  String get surpriseIdea15;

  /// No description provided for @surpriseIdea16.
  ///
  /// In en, this message translates to:
  /// **'A lantern parade through the old town'**
  String get surpriseIdea16;

  /// No description provided for @surpriseIdea17.
  ///
  /// In en, this message translates to:
  /// **'A tiny garden that grew overnight'**
  String get surpriseIdea17;

  /// No description provided for @surpriseIdea18.
  ///
  /// In en, this message translates to:
  /// **'A brave little snail on a big journey'**
  String get surpriseIdea18;

  /// No description provided for @surpriseIdea19.
  ///
  /// In en, this message translates to:
  /// **'A treasure map drawn by a friendly bear'**
  String get surpriseIdea19;

  /// No description provided for @surpriseIdea20.
  ///
  /// In en, this message translates to:
  /// **'A rainy day that turns into a parade'**
  String get surpriseIdea20;

  /// No description provided for @surpriseIdea21.
  ///
  /// In en, this message translates to:
  /// **'A bakery where the bread tells jokes'**
  String get surpriseIdea21;

  /// No description provided for @surpriseIdea22.
  ///
  /// In en, this message translates to:
  /// **'A train that rides through all four seasons'**
  String get surpriseIdea22;

  /// No description provided for @surpriseIdea23.
  ///
  /// In en, this message translates to:
  /// **'Two friends who build a boat from boxes'**
  String get surpriseIdea23;

  /// No description provided for @surpriseIdea24.
  ///
  /// In en, this message translates to:
  /// **'A lost kite that finds its way home'**
  String get surpriseIdea24;

  /// No description provided for @kindLesson.
  ///
  /// In en, this message translates to:
  /// **'Kindness'**
  String get kindLesson;

  /// No description provided for @shareLesson.
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get shareLesson;

  /// No description provided for @braveLesson.
  ///
  /// In en, this message translates to:
  /// **'Courage'**
  String get braveLesson;

  /// No description provided for @patientLesson.
  ///
  /// In en, this message translates to:
  /// **'Patience'**
  String get patientLesson;

  /// No description provided for @gratefulLesson.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get gratefulLesson;

  /// No description provided for @yourBook.
  ///
  /// In en, this message translates to:
  /// **'Your book'**
  String get yourBook;

  /// No description provided for @heroReuse.
  ///
  /// In en, this message translates to:
  /// **'Your hero’s photo is used to write the story and create a reusable illustrated hero. The drawing stays on this device and guides every picture. A close-up of the face and a short description of how the hero looks go with every picture. A new photo creates a new hero on the next story.'**
  String get heroReuse;

  /// No description provided for @nameSpellingsBodyUnnamed.
  ///
  /// In en, this message translates to:
  /// **'How this child\'s name is written in each story language. Leave one empty to use the name exactly as you typed it.'**
  String get nameSpellingsBodyUnnamed;

  /// No description provided for @storyStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}'**
  String storyStep(int step, int count);

  /// No description provided for @celebrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Hooray!'**
  String get celebrationTitle;

  /// No description provided for @importStoryFileBody.
  ///
  /// In en, this message translates to:
  /// **'Add a story another family shared with you.'**
  String get importStoryFileBody;

  /// No description provided for @iconCredits.
  ///
  /// In en, this message translates to:
  /// **'Navigation icons: Solar by 480 Design, CC BY 4.0. 3D pictures: Fluent Emoji by Microsoft, MIT.'**
  String get iconCredits;

  /// No description provided for @picturesTitle.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get picturesTitle;

  /// No description provided for @picturesDrawMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Draw the missing picture} other{Draw the {count} missing pictures}}'**
  String picturesDrawMissing(int count);

  /// No description provided for @picturesDrawn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No pictures were drawn.} =1{One picture drawn.} other{{count} pictures drawn.}}'**
  String picturesDrawn(int count);

  /// No description provided for @picturesAnother.
  ///
  /// In en, this message translates to:
  /// **'Draw another version'**
  String get picturesAnother;

  /// No description provided for @picturesDrawing.
  ///
  /// In en, this message translates to:
  /// **'Drawing the picture. This can take a minute.'**
  String get picturesDrawing;

  /// No description provided for @picturesAbsent.
  ///
  /// In en, this message translates to:
  /// **'No picture yet'**
  String get picturesAbsent;

  /// No description provided for @picturesCoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get picturesCoverTitle;

  /// No description provided for @picturesCoverDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a cover'**
  String get picturesCoverDraw;

  /// No description provided for @picturesCoverAnother.
  ///
  /// In en, this message translates to:
  /// **'Draw another cover'**
  String get picturesCoverAnother;

  /// No description provided for @picturesCoverAbsent.
  ///
  /// In en, this message translates to:
  /// **'No cover yet. The shelf shows the first picture.'**
  String get picturesCoverAbsent;

  /// No description provided for @picturesCurrent.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get picturesCurrent;

  /// No description provided for @picturesNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get picturesNew;

  /// No description provided for @picturesKeepNew.
  ///
  /// In en, this message translates to:
  /// **'Keep the new one'**
  String get picturesKeepNew;

  /// No description provided for @picturesKeepCurrent.
  ///
  /// In en, this message translates to:
  /// **'Keep the one I have'**
  String get picturesKeepCurrent;

  /// No description provided for @picturesSaved.
  ///
  /// In en, this message translates to:
  /// **'The picture was saved.'**
  String get picturesSaved;

  /// No description provided for @picturesQuota.
  ///
  /// In en, this message translates to:
  /// **'The free drawing limit is used up for now. Nothing was changed. Try again later.'**
  String get picturesQuota;

  /// No description provided for @picturesNoRoom.
  ///
  /// In en, this message translates to:
  /// **'This device has no room for the picture. The current picture was kept.'**
  String get picturesNoRoom;

  /// No description provided for @picturesFailed.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be drawn. The current picture was kept.'**
  String get picturesFailed;

  /// No description provided for @faceFramerTitle.
  ///
  /// In en, this message translates to:
  /// **'Frame the face'**
  String get faceFramerTitle;

  /// No description provided for @faceFramerHint.
  ///
  /// In en, this message translates to:
  /// **'Drag and pinch until the face fills the square.'**
  String get faceFramerHint;

  /// No description provided for @faceTipOnePerson.
  ///
  /// In en, this message translates to:
  /// **'Only one person in the photo.'**
  String get faceTipOnePerson;

  /// No description provided for @faceTipFacing.
  ///
  /// In en, this message translates to:
  /// **'Facing the camera, in good light.'**
  String get faceTipFacing;

  /// No description provided for @faceTipNoCovering.
  ///
  /// In en, this message translates to:
  /// **'No hat or sunglasses.'**
  String get faceTipNoCovering;

  /// No description provided for @faceFramerUse.
  ///
  /// In en, this message translates to:
  /// **'Use this frame'**
  String get faceFramerUse;

  /// No description provided for @frameFaceButton.
  ///
  /// In en, this message translates to:
  /// **'Frame the face'**
  String get frameFaceButton;

  /// No description provided for @heroLookTitle.
  ///
  /// In en, this message translates to:
  /// **'How the hero looks'**
  String get heroLookTitle;

  /// No description provided for @heroLookOpen.
  ///
  /// In en, this message translates to:
  /// **'Check the hero'**
  String get heroLookOpen;

  /// No description provided for @heroLookSaveFirst.
  ///
  /// In en, this message translates to:
  /// **'Save the profile first, then check the hero.'**
  String get heroLookSaveFirst;

  /// No description provided for @heroLookPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get heroLookPhoto;

  /// No description provided for @heroLookHero.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get heroLookHero;

  /// No description provided for @heroLookNoHero.
  ///
  /// In en, this message translates to:
  /// **'No hero drawn yet. The first book draws one, or draw it now.'**
  String get heroLookNoHero;

  /// No description provided for @heroLookWordsLabel.
  ///
  /// In en, this message translates to:
  /// **'What can be seen: hair, eyes, skin, glasses'**
  String get heroLookWordsLabel;

  /// No description provided for @heroLookReadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Read from the photo'**
  String get heroLookReadPhoto;

  /// No description provided for @heroLookSaveWords.
  ///
  /// In en, this message translates to:
  /// **'Save the words'**
  String get heroLookSaveWords;

  /// No description provided for @heroLookWordsSaved.
  ///
  /// In en, this message translates to:
  /// **'Words saved. The next hero uses them.'**
  String get heroLookWordsSaved;

  /// No description provided for @heroLookDescribed.
  ///
  /// In en, this message translates to:
  /// **'Check the words and correct them if needed, then save.'**
  String get heroLookDescribed;

  /// No description provided for @heroLookDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw the hero'**
  String get heroLookDraw;

  /// No description provided for @heroLookAnother.
  ///
  /// In en, this message translates to:
  /// **'Another version'**
  String get heroLookAnother;

  /// No description provided for @heroLookDrawing.
  ///
  /// In en, this message translates to:
  /// **'Drawing the hero. This can take a minute.'**
  String get heroLookDrawing;

  /// No description provided for @heroLookKept.
  ///
  /// In en, this message translates to:
  /// **'Kept. Every book uses this hero until the photo or words change.'**
  String get heroLookKept;

  /// No description provided for @picturesStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. Nothing was changed.'**
  String get picturesStopped;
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
      <String>['ar', 'en', 'so', 'sv'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'so':
      return AppLocalizationsSo();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
