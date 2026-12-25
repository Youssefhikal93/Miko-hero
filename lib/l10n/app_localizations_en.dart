// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Iam - hero';

  @override
  String get home => 'Home';

  @override
  String get create => 'Create';

  @override
  String get library => 'Library';

  @override
  String get settings => 'Settings';

  @override
  String get createFirstStory => 'Create a first story';

  @override
  String get profileIncompleteTitle => 'This castle needs a hero!';

  @override
  String get profileIncompleteBody =>
      'Add a child, and every story here will be about them.';

  @override
  String get setUpProfile => 'Add a profile';

  @override
  String get readingAs => 'Reading as';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String get greetingDraftsWaiting =>
      'New stories are waiting for a parent to read them.';

  @override
  String get greetingCreateStory =>
      'Tonight\'s story has not been written yet.';

  @override
  String get keepReading => 'Keep reading';

  @override
  String get newStory => 'New story';

  @override
  String readingBadgesEarned(int earned, int total) {
    return '$earned of $total';
  }

  @override
  String draftsWaitingForReview(int count) {
    return 'Drafts waiting for review: $count';
  }

  @override
  String get draftsWaitingHint => 'Parent only · hidden from the shelf';

  @override
  String get onTheShelf => 'On the shelf';

  @override
  String get seeAll => 'See all';

  @override
  String get editProfile => 'Edit hero profile';

  @override
  String get profileTitle => 'Hero profile';

  @override
  String get profilesTitle => 'Hero profiles';

  @override
  String get profilesSubtitle =>
      'Add one private profile for each child who can star in a story.';

  @override
  String get addProfile => 'Add profile';

  @override
  String get manageProfiles => 'Manage hero profiles';

  @override
  String profileCount(int count) {
    return 'Profiles: $count';
  }

  @override
  String get noProfilesTitle => 'No hero profiles yet';

  @override
  String get noProfilesBody =>
      'Add the first child profile to start creating personalized stories.';

  @override
  String get profileIntro =>
      'This child\'s information stays on this device and is never committed to the app\'s source code.';

  @override
  String get childName => 'Child\'s name';

  @override
  String get age => 'Age';

  @override
  String get genderTitle => 'Is this hero a girl or a boy?';

  @override
  String get girl => 'Girl';

  @override
  String get boy => 'Boy';

  @override
  String get genderRequired => 'Choose Girl or Boy.';

  @override
  String get genderNotSet => 'Girl/Boy not selected';

  @override
  String get referencePhoto => 'Reference photo';

  @override
  String get choosePhoto => 'Choose photo';

  @override
  String get replacePhoto => 'Replace photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get saveProfile => 'Save profile';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get nameRequired => 'Enter the child\'s name.';

  @override
  String get ageInvalid => 'Enter an age from 1 to 17.';

  @override
  String get birthDate => 'Birth date';

  @override
  String get chooseBirthDate => 'Choose birth date';

  @override
  String get changeBirthDate => 'Change date';

  @override
  String get birthDateHelper =>
      'The age used in stories updates itself every birthday.';

  @override
  String birthDateLegacyAge(int age) {
    return 'Saved age: $age. Choose a birth date so it stays correct.';
  }

  @override
  String get birthDateRequired => 'Choose the child\'s birth date.';

  @override
  String get photoTooLarge => 'Choose a photo smaller than 2 MB.';

  @override
  String get photoReadFailed => 'The selected photo could not be read.';

  @override
  String get photoRequired => 'Choose a reference photo.';

  @override
  String get createStoryTitle => 'New story';

  @override
  String get whoIsTheHero => 'Who is the hero';

  @override
  String get add => 'Add';

  @override
  String heroAgeGender(int age, String gender) {
    return '$age · $gender';
  }

  @override
  String get whatHappens => 'What happens';

  @override
  String get lessonHint => 'And the lesson it teaches';

  @override
  String get howLong => 'How long';

  @override
  String get pages => 'pages';

  @override
  String get textPerPage => 'Words on each page';

  @override
  String get textLittle => 'A little';

  @override
  String get textSome => 'Some';

  @override
  String get textLots => 'A lot';

  @override
  String sentencesPerPage(int min, int max) {
    return '$min–$max sentences';
  }

  @override
  String get storyMood => 'How it feels';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodCheerful => 'Cheerful';

  @override
  String get moodAdventurous => 'Adventurous';

  @override
  String readingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count minutes to read',
      one: 'About one minute to read',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryTitle => 'A real moment (optional)';

  @override
  String get storyMemoryIntro =>
      'These words are sent with the story. If you choose saved people, you are asked first whether their photos may be sent too.';

  @override
  String get storyMemoryEvent => 'A real event';

  @override
  String get storyMemoryEventHint => 'The first day of school';

  @override
  String get storyMemoryObject => 'A favourite thing';

  @override
  String get storyMemoryObjectHint => 'A red backpack';

  @override
  String get personRoleMother => 'Mother';

  @override
  String get personRoleFather => 'Father';

  @override
  String get personRoleSister => 'Sister';

  @override
  String get personRoleBrother => 'Brother';

  @override
  String get personRoleGrandmother => 'Grandmother';

  @override
  String get personRoleGrandfather => 'Grandfather';

  @override
  String get storyMemoryPeople => 'Who comes along?';

  @override
  String get storyMemoryName => 'Name (optional)';

  @override
  String get storyMemoryOthers => 'Somebody else';

  @override
  String get storyMemoryAddPerson => 'Add a person';

  @override
  String storyMemoryRemovePerson(String role) {
    return 'Remove $role';
  }

  @override
  String get storyPersonAddPhoto => 'Add photo';

  @override
  String storyPersonAddPhotoOf(String name) {
    return 'Add photo of $name';
  }

  @override
  String storyPersonEdit(String name) {
    return 'Change $name';
  }

  @override
  String storyPeopleFull(int count, String name) {
    return '$count people can come along. $name is saved for another story.';
  }

  @override
  String get personRoleFriend => 'Friend';

  @override
  String storyMemoryPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryPreviewTitle => 'Details sent with the story';

  @override
  String storyMemoryPreviewEvent(String event) {
    return 'Event: $event';
  }

  @override
  String storyMemoryPreviewObject(String object) {
    return 'Favourite thing: $object';
  }

  @override
  String storyMemoryPreviewPerson(String name, String role) {
    return '$name, $role';
  }

  @override
  String get birthdayBookTitle => 'Birthday book';

  @override
  String get birthdayBookIntro =>
      'A story that celebrates a birthday. Only the age and the highlights are sent. The dedication stays on this device.';

  @override
  String get birthdayAgeLabel => 'Age being celebrated';

  @override
  String birthdayAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get birthdayYounger => 'One year younger';

  @override
  String get birthdayOlder => 'One year older';

  @override
  String get birthdayHighlightsTitle => 'Highlights of the year (up to 5)';

  @override
  String get birthdayHighlightLabel => 'Highlight';

  @override
  String get birthdayHighlightHint => 'Learned to ride a bike';

  @override
  String get birthdayHighlightRemove => 'Remove this highlight';

  @override
  String get birthdayHighlightAdd => 'Add a highlight';

  @override
  String get birthdayFromBooks => 'From earlier books';

  @override
  String get birthdayDedicationLabel => 'Dedication (optional)';

  @override
  String get birthdayDedicationHint => 'Happy birthday from all of us';

  @override
  String get birthdayPreviewTitle => 'Birthday details sent with the story';

  @override
  String birthdayPreviewAge(int age) {
    return 'Celebrating age $age';
  }

  @override
  String birthdayPreviewHighlight(String text) {
    return 'Highlight: $text';
  }

  @override
  String birthdayPreviewDedication(String text) {
    return 'Dedication, kept on this device: $text';
  }

  @override
  String get lookAndLanguage => 'Look and language';

  @override
  String get storyLanguageEnglish => 'English';

  @override
  String get storyLanguageArabic => 'العربية';

  @override
  String get storyLanguageSwedish => 'Svenska';

  @override
  String get storyLanguageSomali => 'Soomaali';

  @override
  String get writeTheStory => 'Write the story';

  @override
  String get demoGeneratorLabel => 'Demo';

  @override
  String get localAiGeneratorLabel => 'Local AI';

  @override
  String get profileSelectionRequired => 'Choose which child will be the hero.';

  @override
  String get theme => 'Adventure theme';

  @override
  String get themeHint => 'For example: a moon garden';

  @override
  String get moral => 'Lesson or value';

  @override
  String get pictureBookStyle => 'Picture book';

  @override
  String get watercolorStyle => 'Watercolor';

  @override
  String get threeDStyle => 'Colorful 3D';

  @override
  String get classicWatercolorStyle => 'Classic watercolor';

  @override
  String get paperCutoutStyle => 'Paper cutout';

  @override
  String get coloredPencilStyle => 'Colored pencil';

  @override
  String get cozy3dStyle => 'Cozy 3D';

  @override
  String get scandinavianStyle => 'Scandinavian';

  @override
  String get arabicStorybookStyle => 'Arabic storybook';

  @override
  String get demoModeNotice =>
      'Demo mode creates a clearly marked sample story with no PC and no AI. Switch the story generator to Local AI in settings to write on your family PC.';

  @override
  String get themeRequired => 'Describe the adventure theme.';

  @override
  String get moralRequired => 'Add a lesson or value.';

  @override
  String get generatingTitle => 'Building the adventure';

  @override
  String get generatingBody =>
      'Writing pages and preparing the private local book…';

  @override
  String get storyCreated => 'The story is ready';

  @override
  String get libraryTitle => 'The shelf';

  @override
  String get librarySubtitle => 'Stored only on this device';

  @override
  String get libraryStoredWithPc => 'Synced with the family PC';

  @override
  String get searchStoryTitles => 'Search titles';

  @override
  String get clearStorySearch => 'Clear search';

  @override
  String get emptyLibraryTitle => 'The bookshelf is waiting';

  @override
  String get emptyLibraryBody =>
      'Create a first adventure and it will appear here.';

  @override
  String get openStory => 'Open story';

  @override
  String get delete => 'Delete';

  @override
  String get deleteStoryTitle => 'Delete this story?';

  @override
  String get deleteStoryBody =>
      'The story will be permanently removed from this device.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmDelete => 'Delete permanently';

  @override
  String get readStory => 'Read story';

  @override
  String get previousPage => 'Previous';

  @override
  String get nextPage => 'Next';

  @override
  String pageProgress(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get readToMe => 'Read to me';

  @override
  String get playNarration => 'Play narration';

  @override
  String get pauseNarration => 'Pause narration';

  @override
  String get resumeNarration => 'Continue narration';

  @override
  String get stopNarration => 'Stop narration';

  @override
  String get narrationUnavailable =>
      'No compatible voice is installed for this language.';

  @override
  String get narrationRecordTitle => 'Record your voice';

  @override
  String get narrationRecordIntro =>
      'Read each page aloud. Recordings stay on this device. They are never uploaded, printed in the PDF or saved in a story file.';

  @override
  String narrationRecordedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages recorded',
      one: '1 page recorded',
      zero: 'No pages recorded yet',
    );
    return '$_temp0';
  }

  @override
  String narrationRecordingNow(int seconds) {
    return 'Recording... $seconds s';
  }

  @override
  String get narrationRecordReview => 'Listen, then keep it or try again.';

  @override
  String get narrationRecordOutdated =>
      'The page words changed. Record it again.';

  @override
  String get narrationRecordSaved => 'Recorded. Your voice reads this page.';

  @override
  String get narrationRecordNone =>
      'No recording. The device voice reads this page.';

  @override
  String get narrationRecordStart => 'Record';

  @override
  String get narrationRecordReplace => 'Record again';

  @override
  String get narrationRecordStop => 'Stop';

  @override
  String get narrationRecordKeep => 'Keep';

  @override
  String get narrationRecordListen => 'Listen';

  @override
  String get narrationRecordRetry => 'Try again';

  @override
  String get narrationRecordDelete => 'Delete recording';

  @override
  String get narrationRecordDenied =>
      'The microphone is blocked. Allow it in the browser settings, then try again.';

  @override
  String get narrationRecordNoMic => 'No microphone was found on this device.';

  @override
  String get narrationRecordUnsupported =>
      'This browser cannot record here. Open the app in Safari, Chrome or Firefox over a secure link.';

  @override
  String get narrationRecordFailed =>
      'The recording did not work. Please try again.';

  @override
  String get narrationRecordInterrupted =>
      'The recording stopped because the app was no longer on screen. Please record this page again.';

  @override
  String get narrationRecordSaveFailed =>
      'The recording could not be saved on this device.';

  @override
  String get narrationRecordEntry => 'Record your voice';

  @override
  String get settingsTitle => 'Settings and privacy';

  @override
  String get appLanguage => 'App language';

  @override
  String get privacyTitle => 'Local and private';

  @override
  String get privacyBody =>
      'Profile details, photos, and stories stay in local device storage unless you manually export an encrypted backup. No analytics or paid cloud service is used.';

  @override
  String get deleteAllData => 'Delete all local data';

  @override
  String get deleteAllTitle => 'Delete everything?';

  @override
  String get deleteAllBody =>
      'All profiles, family members, photos, and stories will be permanently deleted from this device.';

  @override
  String get allDataDeleted => 'All local data was deleted';

  @override
  String get aboutTitle => 'About Iam - hero';

  @override
  String get aboutBody =>
      'A private family storybook. Stories are written by a local Ollama model and pictures are drawn by ComfyUI, both on your own PC.';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get swedish => 'Swedish';

  @override
  String get somali => 'Somali';

  @override
  String get somethingWentWrong => 'Something went wrong.';

  @override
  String get retry => 'Retry';

  @override
  String get demoBadge => 'DEMO';

  @override
  String yearsOld(int age) {
    return '$age years old';
  }

  @override
  String storyByHero(String name) {
    return 'An adventure starring $name';
  }

  @override
  String get myKingdom => 'My Kingdom';

  @override
  String get kingdomTitle => 'My Kingdom';

  @override
  String get kingdomSubtitle => 'Pick your look and see your badges.';

  @override
  String get activeHero => 'Active hero';

  @override
  String get chooseHero => 'Choose a child';

  @override
  String get editHeroProfile => 'Edit name and profile';

  @override
  String get addAnotherHero => 'Add another hero';

  @override
  String get parentSecurityTitle => 'Parent protection';

  @override
  String get parentSecurityBody =>
      'An optional local PIN protects profiles, My Kingdom, settings, and deletion. It is not a replacement for device security.';

  @override
  String get parentPin => 'Parent PIN';

  @override
  String get parentPinConfigured => 'A parent PIN is enabled on this device.';

  @override
  String get parentPinNotConfigured =>
      'No parent PIN is set. Parent controls are currently open.';

  @override
  String get setParentPin => 'Set parent PIN';

  @override
  String get newStoryReadFirst => 'Read a book first';

  @override
  String get newStoryReadFirstTitle => 'Time to read a book!';

  @override
  String get newStoryReadFirstBody =>
      'Some books are waiting for you. Read one, then make a new story.';

  @override
  String get newStoryGrownUp => 'A grown-up has a story to check';

  @override
  String get newStoryGrownUpBody =>
      'A new story is waiting for a grown-up to look at. Ask them, then come back.';

  @override
  String get unreadLimitTitle => 'Books to read before a new story';

  @override
  String get unreadLimitBody =>
      'A child with this many unread books reads one before making a new story.';

  @override
  String unreadLimitValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread books',
      one: '1 unread book',
      zero: 'Off',
    );
    return '$_temp0';
  }

  @override
  String get unreadLimitChooseTitle => 'Unread books before a pause';

  @override
  String get unreadLimitNoPinTitle => 'Set a parent PIN first';

  @override
  String get unreadLimitNoPinBody =>
      'Only a parent should change this. Create a parent PIN on this page, then come back.';

  @override
  String get changeParentPin => 'Change PIN';

  @override
  String get removeParentPin => 'Remove PIN';

  @override
  String get lockParentArea => 'Lock now';

  @override
  String get parentAreaLocked => 'Parent area locked';

  @override
  String get enterParentPin => 'Enter the local parent PIN to continue.';

  @override
  String get incorrectParentPin => 'That PIN is incorrect.';

  @override
  String get unlock => 'Unlock';

  @override
  String get newParentPin => 'New PIN';

  @override
  String get confirmParentPin => 'Confirm PIN';

  @override
  String get parentPinRequirements => 'Use 4 to 8 digits.';

  @override
  String get parentPinMismatch => 'The PINs do not match.';

  @override
  String get saveParentPin => 'Save PIN';

  @override
  String get parentPinSaved => 'Parent PIN saved';

  @override
  String get parentPinRemoved => 'Parent PIN removed';

  @override
  String get removeParentPinTitle => 'Remove parent PIN?';

  @override
  String get removeParentPinBody =>
      'Parent controls will remain open on this device until a new PIN is set.';

  @override
  String parentPinLockedSeconds(int seconds) {
    return 'Too many attempts. Try again in $seconds s.';
  }

  @override
  String parentPinLockedMinutes(int minutes) {
    return 'Too many attempts. Try again in $minutes min.';
  }

  @override
  String get changeParentPinTitle => 'Change parent PIN';

  @override
  String get currentParentPin => 'Current PIN';

  @override
  String get parentPinChanged => 'Parent PIN changed';

  @override
  String get forgotParentPinBody =>
      'There is no PIN recovery. If the PIN is forgotten, the only option is deleting all app data; an encrypted backup then restores the family content, because a backup never contains the PIN.';

  @override
  String get encryptedBackupTitle => 'Encrypted backup';

  @override
  String get encryptedBackupBody =>
      'Save a password-protected file and restore it on another device. The backup password is never stored, so keep it safe.';

  @override
  String get exportEncryptedBackup => 'Export backup';

  @override
  String get restoreEncryptedBackup => 'Restore backup';

  @override
  String get createBackupPasswordTitle => 'Create a backup password';

  @override
  String get enterBackupPasswordTitle => 'Enter the backup password';

  @override
  String get backupPassword => 'Backup password';

  @override
  String get confirmBackupPassword => 'Confirm backup password';

  @override
  String get backupPasswordRequirements =>
      'Use at least 8 characters. This password cannot be recovered.';

  @override
  String get backupPasswordMismatch => 'The backup passwords do not match.';

  @override
  String get continueAction => 'Continue';

  @override
  String get backupReadyTitle => 'Encrypted backup ready';

  @override
  String get backupReadyBody =>
      'Choose Download backup to save the encrypted file.';

  @override
  String get downloadBackup => 'Download backup';

  @override
  String get saveBackupDialogTitle => 'Save encrypted Iam - hero backup';

  @override
  String get backupSaved => 'Encrypted backup saved';

  @override
  String restoreFileName(String name) {
    return 'Selected file: $name';
  }

  @override
  String get confirmRestoreTitle => 'Replace local family data?';

  @override
  String confirmRestoreBody(int profiles, int stories) {
    return 'This backup contains $profiles profiles and $stories stories. Restoring replaces the profiles, stories, active hero, and app language currently on this device.';
  }

  @override
  String get restoreNow => 'Restore now';

  @override
  String get backupRestored => 'Encrypted backup restored';

  @override
  String get backupWrongPassword =>
      'The password is wrong or the backup was changed.';

  @override
  String get backupInvalid => 'This is not a supported Iam - hero backup.';

  @override
  String get backupTooLarge => 'This backup is too large to open safely.';

  @override
  String get backupFileReadFailed => 'The selected backup could not be read.';

  @override
  String get backupFailed => 'The backup action could not be completed.';

  @override
  String get backupNewerVersion =>
      'This backup was created by a newer version of the app.';

  @override
  String get backupChoiceTitle => 'What should the backup hold?';

  @override
  String backupWithPicturesOption(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures',
      one: '1 picture',
    );
    return 'With pictures ($_temp0): about $size';
  }

  @override
  String backupWithoutPicturesOption(String size) {
    return 'Without pictures: about $size';
  }

  @override
  String backupPicturesTooBig(String size) {
    return 'With pictures it would be about $size, which is too big for one file. Save it without pictures, or share your books one at a time.';
  }

  @override
  String get backupWithPicturesButton => 'With pictures';

  @override
  String get backupWithoutPicturesButton => 'Without pictures';

  @override
  String confirmRestorePictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The backup also holds $count pictures.',
      one: 'The backup also holds 1 picture.',
    );
    return '$_temp0';
  }

  @override
  String get fileStorageFull =>
      'This device has no room for the pictures. Nothing was changed.';

  @override
  String get storyPreferencesTitle => 'Story preferences and safety';

  @override
  String storyPreferencesBody(String name) {
    return 'Choose what inspires $name\'s stories and what AI must avoid.';
  }

  @override
  String get editStoryPreferences => 'Edit story preferences';

  @override
  String get defaultStoryLanguage => 'Default story language';

  @override
  String defaultStoryLanguageValue(String language) {
    return 'Default language: $language';
  }

  @override
  String get favoriteThings => 'Favorite things';

  @override
  String get favoriteThingsHint => 'For example: trains, cats, stars';

  @override
  String favoriteThingsValue(String value) {
    return 'Favorite things: $value';
  }

  @override
  String get recurringWorld => 'Recurring world';

  @override
  String get recurringWorldHint => 'For example: The Golden Cloud Kingdom';

  @override
  String recurringWorldValue(String value) {
    return 'Recurring world: $value';
  }

  @override
  String get safetyControls => 'Topics to avoid';

  @override
  String get safetyControlsHint =>
      'These exclusions will be passed to future story requests.';

  @override
  String safetyRulesValue(int count) {
    return 'Safety exclusions: $count';
  }

  @override
  String get avoidFrighteningContent => 'Frightening content';

  @override
  String get avoidViolence => 'Violence or injury';

  @override
  String get avoidBullying => 'Bullying or exclusion';

  @override
  String get avoidGriefAndLoss => 'Grief or loss';

  @override
  String get savePreferences => 'Save preferences';

  @override
  String storyPreferencesSaved(String name) {
    return 'Story preferences saved for $name';
  }

  @override
  String savedPreferencesInUse(String name, int count) {
    return 'Using $name\'s saved preferences and $count safety exclusions.';
  }

  @override
  String get reviewStoriesTitle => 'Parent story review';

  @override
  String get reviewStoriesBody =>
      'Generated drafts stay out of the child library until you read and approve them.';

  @override
  String get reviewStoryTitle => 'Review this story';

  @override
  String get reviewStoryBody =>
      'Check the request and every page before making the story visible in the library.';

  @override
  String reviewDraftCount(int count) {
    return 'Review drafts ($count)';
  }

  @override
  String get approveStory => 'Approve story';

  @override
  String get storyApproved => 'Story approved and added to the library';

  @override
  String get deleteDraft => 'Delete draft';

  @override
  String get deleteDraftTitle => 'Delete this draft?';

  @override
  String get deleteDraftBody =>
      'This generated draft will be permanently removed from this device.';

  @override
  String reviewHero(String value) {
    return 'Hero: $value';
  }

  @override
  String reviewTheme(String value) {
    return 'Theme: $value';
  }

  @override
  String reviewMoral(String value) {
    return 'Moral: $value';
  }

  @override
  String reviewPageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get reviewEdit => 'Edit words';

  @override
  String get reviewTitleLabel => 'Title';

  @override
  String get reviewLessonLabel => 'Lesson for the child';

  @override
  String get reviewLessonHelper =>
      'Shown to the child after the last page. Leave it empty to show nothing.';

  @override
  String get reviewQuestionLabel => 'Question to talk about';

  @override
  String get readerLessonTitle => 'What we learned';

  @override
  String get readerLessonQuestion => 'Let\'s talk';

  @override
  String get reviewSaveChanges => 'Save changes';

  @override
  String get reviewDiscardChanges => 'Discard changes';

  @override
  String get reviewFieldRequired => 'This cannot be empty.';

  @override
  String get reviewChangesSaved => 'Changes saved';

  @override
  String get reviewPreview => 'Preview';

  @override
  String get reviewPreviewBanner =>
      'Preview only. This is not saved as reading.';

  @override
  String get reviewVersions => 'Earlier versions';

  @override
  String get reviewNoVersions => 'No earlier versions yet.';

  @override
  String get reviewRestore => 'Restore';

  @override
  String get reviewVersionRestored => 'Earlier version restored';

  @override
  String get reviewPictureMayNotFit => 'The picture may not match these words.';

  @override
  String reviewPicturesMayNotFit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages may need new pictures.',
      one: 'One page may need a new picture.',
    );
    return '$_temp0';
  }

  @override
  String get rewriteButton => 'Rewrite a page';

  @override
  String get rewriteTitle => 'Rewrite a page';

  @override
  String get rewriteChoosePage => 'Which page should be written again?';

  @override
  String rewriteEndingPage(int number) {
    return 'Page $number, the ending';
  }

  @override
  String get rewriteShorter => 'Shorter';

  @override
  String get rewriteSimpler => 'Simpler';

  @override
  String get rewriteFunnier => 'Funnier';

  @override
  String get rewriteOwn => 'My own words';

  @override
  String get rewriteOwnLabel => 'What should change?';

  @override
  String get rewriteGo => 'Rewrite this page';

  @override
  String get rewriteOtherPage => 'Choose another page';

  @override
  String get rewriteWorking => 'Writing the page. This can take a minute.';

  @override
  String get rewriteCurrent => 'Now';

  @override
  String get rewriteNew => 'New';

  @override
  String get rewriteKeepNew => 'Keep the new words';

  @override
  String get rewriteKeepCurrent => 'Keep the words I have';

  @override
  String get rewriteSaved =>
      'The page was changed. The earlier version is under Earlier versions.';

  @override
  String get rewriteQuota =>
      'The free writing limit is used up for now. Nothing was changed. Try again later.';

  @override
  String get rewriteFailed =>
      'The page could not be rewritten. Nothing was changed.';

  @override
  String get rewriteStopped => 'Stopped. Nothing was changed.';

  @override
  String get translateStoryAction => 'Two languages';

  @override
  String get translateIntro =>
      'Add the story in a second language and print both on the same page. You read every page before it can be printed.';

  @override
  String get translateLanguageLabel => 'Second language';

  @override
  String translateTitleLabel(String language) {
    return 'Title in $language';
  }

  @override
  String translatePageLabel(int number, String language) {
    return 'Page $number in $language';
  }

  @override
  String translateOriginal(String language) {
    return 'Original, $language';
  }

  @override
  String get translateAsk => 'Translate it for me';

  @override
  String get translateReplaceQuestion =>
      'Replace the words in the boxes with a new translation?';

  @override
  String get translateReplace => 'Replace';

  @override
  String get translateWorking =>
      'Translating the book. This can take a minute.';

  @override
  String get translateDraftNote =>
      'This is a draft. Read every page and fix any word before you mark it as reviewed.';

  @override
  String translateMissingPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages are empty. Fill them in before printing.',
      one: '1 page is empty. Fill it in before printing.',
    );
    return '$_temp0';
  }

  @override
  String get translateTitleMissing =>
      'The title is empty. Fill it in before printing.';

  @override
  String get translateSave => 'Save the words';

  @override
  String get translateSaved =>
      'Saved. It must still be reviewed before it can be printed.';

  @override
  String get translateUnsaved =>
      'There are changes that are not saved. Save the words first.';

  @override
  String get translateReview => 'I have read every page. Mark as reviewed.';

  @override
  String get translateReviewedSaved =>
      'Marked as reviewed. It can now be printed.';

  @override
  String get translateReviewedState => 'Reviewed. It can be printed.';

  @override
  String get translateNeedsReview => 'Not reviewed. It cannot be printed yet.';

  @override
  String get translateOriginalChanged =>
      'The story changed after the review. Read it again and review it again.';

  @override
  String get translateRemove => 'Remove this translation';

  @override
  String get translateRemoveQuestion =>
      'Remove this translation? Its words are deleted.';

  @override
  String get translateQuota =>
      'The free writing limit is used up for now. Nothing was changed. Try again later.';

  @override
  String get translateFailed =>
      'The book could not be translated. Nothing was changed.';

  @override
  String get translateStopped => 'Stopped. Nothing was changed.';

  @override
  String get pdfOptionsTwoLanguagesHeading => 'Two languages';

  @override
  String get pdfOptionsTwoLanguagesNote =>
      'A two-language book prints on A4, with both texts under the picture.';

  @override
  String pdfOptionsOneLanguage(String language) {
    return '$language only';
  }

  @override
  String pdfOptionsTwoLanguages(String first, String second) {
    return '$first and $second';
  }

  @override
  String reviewVersionSaved(String when) {
    return 'Saved $when';
  }

  @override
  String get noDrafts => 'No stories are waiting for review.';

  @override
  String get moreStoryActions => 'More story actions';

  @override
  String storyPageCount(int count) {
    return '$count pages';
  }

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get manageCollections => 'Manage collections';

  @override
  String seriesBookLabel(int number) {
    return 'Book $number';
  }

  @override
  String get continueStory => 'Continue this story';

  @override
  String get moreOfThisStory => 'More of this story';

  @override
  String moreOfThisStoryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books in this story',
      one: '1 book in this story',
    );
    return '$_temp0';
  }

  @override
  String seriesContinuityTitle(int number, String title) {
    return 'Book $number after “$title”';
  }

  @override
  String get seriesContinuityIntro =>
      'These parts of the earlier book are told to the writer. Switch off or change anything you do not want.';

  @override
  String get seriesPeopleHeading => 'Who comes back';

  @override
  String get seriesPlacesHeading => 'Where it happens';

  @override
  String get seriesEventsHeading => 'What happened before';

  @override
  String get seriesEventField => 'Something that happened';

  @override
  String collectionsHint(int max) {
    return 'Enter up to $max collection names, separated by commas or new lines.';
  }

  @override
  String get collectionNames => 'Collection names';

  @override
  String get collectionNamesHint => 'Bedtime, Space adventures';

  @override
  String get saveCollections => 'Save collections';

  @override
  String tooManyCollections(int max) {
    return 'Use no more than $max collections.';
  }

  @override
  String collectionNameTooLong(int max) {
    return 'Each collection name must be $max characters or fewer.';
  }

  @override
  String get showLess => 'Show less';

  @override
  String allStoriesCount(int count) {
    return 'All $count';
  }

  @override
  String get favoriteStories => 'Favorites';

  @override
  String get notReadStories => 'Not read yet';

  @override
  String get finishedStories => 'Finished';

  @override
  String get noStoriesInFilter => 'No stories match this filter yet.';

  @override
  String get noStoriesMatchSearch =>
      'No title on this shelf matches that search.';

  @override
  String get generationCenterTitle => 'Local generation center';

  @override
  String get generationCenterBody =>
      'See what works offline now and safely retry requests saved before generation.';

  @override
  String get openGenerationCenter => 'Open generation center';

  @override
  String get generationQueueTitle => 'Saved generation queue';

  @override
  String get generationQueueEmpty => 'No story requests are waiting or failed.';

  @override
  String get demoGeneratorStatus => 'Offline demo generator';

  @override
  String get readyOffline => 'Ready offline';

  @override
  String get ollamaStatus => 'Ollama story model';

  @override
  String get comfyUiStatus => 'ComfyUI illustrations';

  @override
  String get notConnectedYet => 'Not connected yet';

  @override
  String get pcRequirementStatus =>
      'The demo works with the PC switched off. Local AI stories need the PC, its bridge, and its model running; saved books always open offline.';

  @override
  String get generationQueued => 'Queued and saved';

  @override
  String get generationRunning => 'Generating now';

  @override
  String get generationFailed => 'Attempt failed — safe to retry';

  @override
  String get retryGeneration => 'Retry generation';

  @override
  String get cancelGenerationTitle => 'Remove this request?';

  @override
  String get cancelGenerationBody =>
      'The pending request will be removed. Already saved stories are not affected.';

  @override
  String get removeFromQueue => 'Remove from queue';

  @override
  String get exportPdf => 'Save PDF';

  @override
  String get exportPdfDialogTitle => 'Save story as PDF';

  @override
  String get exportingPdf => 'Creating PDF…';

  @override
  String get pdfSaved => 'PDF saved';

  @override
  String get pdfSaveCancelled => 'PDF save cancelled';

  @override
  String get pdfExportFailed => 'Could not save the PDF';

  @override
  String get exportPdfOptionsTitle => 'PDF options';

  @override
  String includePhotoOnCover(String name) {
    return 'Include $name\'s photo on the cover';
  }

  @override
  String get exportPdfPhotoNotice =>
      'A saved PDF is not encrypted and leaves the app.';

  @override
  String get pdfPreviewTitle => 'Check the book';

  @override
  String pdfPreviewMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages have no picture',
      one: '1 page has no picture',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingPages(String pages) {
    return 'Pages: $pages';
  }

  @override
  String get pdfPreviewTextOnlyNote =>
      'You can save the book anyway; those pages will have no picture.';

  @override
  String get pdfPreviewSaveTextOnly => 'Save anyway';

  @override
  String get pdfPreviewUnavailable =>
      'The preview could not be shown, but the PDF is ready to save.';

  @override
  String pdfForHero(String name) {
    return 'for $name';
  }

  @override
  String pdfBelongsTo(String name) {
    return 'This book belongs to $name';
  }

  @override
  String pdfMadeOn(String date) {
    return 'Made on $date';
  }

  @override
  String pdfPageBadge(int number, int total) {
    return 'Page $number of $total';
  }

  @override
  String get pdfMoralHeading => 'The heart of this story';

  @override
  String get pdfTheEnd => 'The End';

  @override
  String get pdfColoringBook => 'Coloring book';

  @override
  String get pdfColoringDrawHere => 'Draw your own picture here!';

  @override
  String get coloringBookTooltip => 'Make a coloring book';

  @override
  String get coloringBookDialogTitle => 'Coloring book';

  @override
  String get coloringBookExplain =>
      'Every picture becomes black lines on white paper, ready for crayons.';

  @override
  String get coloringBookCaptions => 'Print the story words under each picture';

  @override
  String get coloringBookMake => 'Make it';

  @override
  String coloringBookWorking(int done, int total) {
    return 'Drawing page $done of $total…';
  }

  @override
  String get coloringBookFailed => 'Could not make the coloring book';

  @override
  String get pdfVolumeContents => 'Contents';

  @override
  String pdfVolumeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingInBook(String title, String pages) {
    return '$title: pages $pages';
  }

  @override
  String get familyBookAction => 'Make a family book';

  @override
  String get familyBookDialogTitle => 'Family book';

  @override
  String get familyBookExplain =>
      'Put approved books of any child into one PDF to print or keep.';

  @override
  String get familyBookChosenHeading => 'In the book, in order';

  @override
  String get familyBookAvailableHeading => 'Approved books to add';

  @override
  String get familyBookNoBooks =>
      'There are no approved books yet. Drafts are never included.';

  @override
  String familyBookChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books chosen',
      one: '1 book chosen',
      zero: 'Choose at least one book',
    );
    return '$_temp0';
  }

  @override
  String get familyBookTitleLabel => 'Title of the family book';

  @override
  String get familyBookDefaultTitle => 'Our family book';

  @override
  String get familyBookDedicationLabel => 'Dedication (optional)';

  @override
  String get familyBookPhotos =>
      'Print each child\'s photo on their story\'s first page';

  @override
  String familyBookLimit(int max) {
    return 'A family book holds up to $max books, so the file stays small enough for this device.';
  }

  @override
  String familyBookTooLong(int max) {
    return 'Together these books are too long. A family book holds up to $max story pages.';
  }

  @override
  String get familyBookMoveUp => 'Move up';

  @override
  String get familyBookMoveDown => 'Move down';

  @override
  String get familyBookRemove => 'Take out of the book';

  @override
  String get familyBookAdd => 'Add to the book';

  @override
  String get familyBookMake => 'Make the book';

  @override
  String familyBookWorking(int current, int total) {
    return 'Adding book $current of $total…';
  }

  @override
  String get familyBookFailed => 'Could not make the family book';

  @override
  String get familyBookTooBig =>
      'The finished book would be too long. Choose fewer books.';

  @override
  String get pdfQuestionsHeading => 'Let\'s talk about the story';

  @override
  String get pdfQuestionFavourite =>
      'What was your favourite part of the story?';

  @override
  String get pdfQuestionKind =>
      'Who was kind or brave in this story, and what did they do?';

  @override
  String pdfQuestionFeeling(String name) {
    return 'How do you think $name felt at the end?';
  }

  @override
  String get pdfQuestionYou => 'What would you have done in the story?';

  @override
  String get pdfActivityHeading => 'My story page';

  @override
  String get pdfActivityDraw => 'Draw your favourite part';

  @override
  String get pdfActivityWord => 'My favourite word from the story';

  @override
  String get pdfActivityRemember => 'One thing I will remember';

  @override
  String get pdfCertificateHeading => 'Reading Certificate';

  @override
  String pdfCertificateBody(String title) {
    return 'read \"$title\" from the first page to the last. Well done!';
  }

  @override
  String get pdfCertificateDate => 'Date';

  @override
  String get pdfCertificateSigned => 'Signed';

  @override
  String get pdfOptionsCoverHeading => 'Cover';

  @override
  String pdfOptionsShowHeroOnCover(String name) {
    return 'Show \"for $name\" on the cover';
  }

  @override
  String get pdfOptionsDedicationLabel => 'A message for the dedication page';

  @override
  String get pdfOptionsDedicationHint => 'For example: With love, Grandma';

  @override
  String get pdfOptionsShowDate => 'Show the date';

  @override
  String get pdfOptionsPagesHeading => 'Extra pages';

  @override
  String get pdfOptionsQuestions => 'Questions to talk about';

  @override
  String get pdfOptionsActivity => 'Activity page';

  @override
  String get pdfOptionsCertificate => 'Reading certificate';

  @override
  String get pdfOptionsOnlyThisBook =>
      'These choices are for this PDF only. The story does not change.';

  @override
  String get pdfOptionsLayoutHeading => 'Page layout';

  @override
  String get pdfLayoutClassic => 'Classic';

  @override
  String get pdfLayoutFullArt => 'Full art';

  @override
  String get pdfLayoutSpread => 'Landscape spread';

  @override
  String get pdfLayoutBedtime => 'Bedtime';

  @override
  String get pdfLayoutLowInk => 'Low ink';

  @override
  String get pdfOptionsMoreHeading => 'More print options';

  @override
  String get pdfOptionsPaperHeading => 'Paper';

  @override
  String get pdfPaperA4 => 'A4';

  @override
  String get pdfPaperA5 => 'A5';

  @override
  String get pdfPaperSquare => 'Square';

  @override
  String get pdfOptionsTextSizeHeading => 'Text size';

  @override
  String get pdfTextSizeSmall => 'Small';

  @override
  String get pdfTextSizeMedium => 'Medium';

  @override
  String get pdfTextSizeLarge => 'Large';

  @override
  String get pdfOptionsBooklet => 'Folded booklet';

  @override
  String get pdfOptionsBookletHint =>
      'To print a booklet: print on both sides, flip on the short edge, then fold in half. Two pages share a sheet, so A5 pages need A4 paper.';

  @override
  String get pdfOptionsBookletNotWithSpread =>
      'Not available with the landscape spread layout.';

  @override
  String get pdfOptionsFileHeading => 'File';

  @override
  String get pdfFileBest => 'Best for printing';

  @override
  String get pdfFileSmaller => 'Smaller file';

  @override
  String get narrationSettings => 'Narration settings';

  @override
  String get narrationSpeed => 'Reading speed';

  @override
  String get slowSpeed => 'Slow';

  @override
  String get normalSpeed => 'Normal';

  @override
  String get fastSpeed => 'Fast';

  @override
  String get narrationScope => 'Read aloud';

  @override
  String get currentPage => 'Current page';

  @override
  String get remainingStory => 'From this page to the end';

  @override
  String get applyNarrationSettings => 'Apply';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepTimerOff => 'Off';

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String sleepTimerRemaining(int minutes) {
    return 'Narration stops in about $minutes min.';
  }

  @override
  String get readTogetherTitle => 'Read together';

  @override
  String get takeTurnsLabel => 'Take turns';

  @override
  String get takeTurnsHint =>
      'The voice reads one page, then you read the next.';

  @override
  String get autoTurnLabel => 'Turn pages by itself';

  @override
  String get autoTurnHint =>
      'After a page is read aloud, the book turns to the next page.';

  @override
  String get ambienceTitle => 'Quiet background sound';

  @override
  String get ambienceOff => 'Off';

  @override
  String get ambienceRain => 'Rain';

  @override
  String get ambienceWaves => 'Waves';

  @override
  String get ambienceSoft => 'Soft music';

  @override
  String get yourTurnTitle => 'Your turn';

  @override
  String get yourTurnGoOn => 'Go on';

  @override
  String get yourTurnAnnouncement =>
      'Your turn to read this page. Press Go on when you are done.';

  @override
  String get kingdomStyleTitle => 'My look';

  @override
  String kingdomStyleBody(String name) {
    return 'Pick the theme and favourite symbol for $name. The theme changes the whole app, and finishing stories wins new ones.';
  }

  @override
  String kingdomStyleSaved(String name) {
    return 'Kingdom style saved for $name';
  }

  @override
  String get kingdomCastle => 'Castle';

  @override
  String get castleClassicTowers => 'Classic towers';

  @override
  String get castleRoundDomes => 'Round domes';

  @override
  String get castleCrystalSpires => 'Crystal spires';

  @override
  String get castleForestTreehouse => 'Forest treehouse';

  @override
  String get kingdomAvatarFrame => 'Photo frame';

  @override
  String get avatarFrameNone => 'Simple circle';

  @override
  String get avatarFrameStars => 'Stars';

  @override
  String get avatarFrameHearts => 'Hearts';

  @override
  String get avatarFrameLaurel => 'Laurel wreath';

  @override
  String get kingdomBackdrop => 'Theme';

  @override
  String get backdropNightSky => 'Night sky';

  @override
  String get backdropMeadow => 'Meadow';

  @override
  String get backdropOcean => 'Ocean';

  @override
  String get backdropSunset => 'Sunset';

  @override
  String get backdropCandy => 'Candy';

  @override
  String get backdropDesert => 'Desert';

  @override
  String get backdropSnow => 'Snow';

  @override
  String get backdropJungle => 'Dino jungle';

  @override
  String get backdropVolcano => 'Volcano';

  @override
  String get backdropSpace => 'Outer space';

  @override
  String get backdropCastle => 'Royal castle';

  @override
  String get backdropRainbow => 'Rainbow';

  @override
  String themeStoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more stories',
      one: '1 more story',
    );
    return '$_temp0';
  }

  @override
  String themeLocked(String stories, String theme) {
    return 'Read $stories to win $theme';
  }

  @override
  String themeWon(String theme) {
    return 'New theme won: $theme';
  }

  @override
  String get kingdomSymbol => 'Favourite symbol';

  @override
  String get symbolStar => 'Star';

  @override
  String get symbolRocket => 'Rocket';

  @override
  String get symbolCrown => 'Crown';

  @override
  String get symbolButterfly => 'Butterfly';

  @override
  String get symbolDragon => 'Dragon';

  @override
  String get symbolFlower => 'Flower';

  @override
  String get symbolFootball => 'Football';

  @override
  String get symbolMusic => 'Music';

  @override
  String get symbolBook => 'Book';

  @override
  String get symbolPaw => 'Paw';

  @override
  String get symbolRainbow => 'Rainbow';

  @override
  String get symbolSparkles => 'Sparkles';

  @override
  String get readingComfortTitle => 'Reading comfort';

  @override
  String readingComfortBody(String name) {
    return 'Choose how story pages look while $name reads.';
  }

  @override
  String get readerTextSize => 'Text size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeMedium => 'Medium';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get easyReadingFont => 'Easy-reading font';

  @override
  String get easyReadingFontHint =>
      'Uses letter shapes made for reading practice in English, Swedish, and Somali stories. Arabic stories keep their usual letters.';

  @override
  String readingComfortSaved(String name) {
    return 'Reading comfort saved for $name';
  }

  @override
  String get bedtimeMode => 'Bedtime mode';

  @override
  String get turnOffBedtimeMode => 'Turn off bedtime mode';

  @override
  String get hideReaderControls => 'Hide the buttons';

  @override
  String get showReaderControls => 'Show the buttons';

  @override
  String get zoomPicture => 'Enlarge the picture';

  @override
  String get choosePage => 'Choose a page';

  @override
  String bedtimeSleepTimerApplied(int minutes) {
    return 'Bedtime mode set a $minutes min sleep timer.';
  }

  @override
  String get readingBadgesTitle => 'Reading badges';

  @override
  String readingBadgesBody(String name) {
    return 'Badges $name earns by finishing stories. No streaks and no daily goals.';
  }

  @override
  String storiesFinished(int count) {
    return 'Stories finished: $count';
  }

  @override
  String get badgeFirstStory => 'First story';

  @override
  String get badgeFiveStories => 'Five stories';

  @override
  String get badgeTenStories => 'Ten stories';

  @override
  String get badgeTwentyFiveStories => 'Twenty-five stories';

  @override
  String badgeEarned(String badge) {
    return 'New badge earned: $badge';
  }

  @override
  String nextBadgeProgress(int count, String badge) {
    return '$count more to go until $badge.';
  }

  @override
  String get allBadgesEarned => 'Every badge earned. Wonderful reading!';

  @override
  String get sceneryTitle => 'Scenery';

  @override
  String get sceneryNone => 'No scenery';

  @override
  String get sceneryHills => 'Dinosaur valley';

  @override
  String get sceneryClouds => 'Cloud castle';

  @override
  String get sceneryLanterns => 'Lantern garden';

  @override
  String get sceneryAurora => 'Rocket sky';

  @override
  String sceneryNext(String scenery) {
    return 'Next to win: $scenery';
  }

  @override
  String sceneryLocked(String scenery) {
    return '$scenery, not won yet';
  }

  @override
  String get storyFinishedTitle => 'Story finished!';

  @override
  String sceneryWon(String scenery) {
    return 'New scenery won: $scenery';
  }

  @override
  String storiesToNextTrophy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more stories to your next trophy!',
      one: 'One more story to your next trophy!',
    );
    return '$_temp0';
  }

  @override
  String get shareStoryFile => 'Save story file';

  @override
  String get storyFileNotice =>
      'The story file is encrypted with this password. The book\'s pictures are included; the child\'s photo and hero portrait never are.';

  @override
  String get createStoryPasswordTitle => 'Create a story file password';

  @override
  String get enterStoryPasswordTitle => 'Enter the story file password';

  @override
  String get storyFilePassword => 'Story file password';

  @override
  String get confirmStoryFilePassword => 'Confirm story file password';

  @override
  String get storyFilePasswordMismatch =>
      'The story file passwords do not match.';

  @override
  String get saveStoryFileDialogTitle => 'Save encrypted Iam - hero story';

  @override
  String get storyFileSaved => 'Encrypted story file saved';

  @override
  String get storyFileSaveCancelled => 'Story file save cancelled';

  @override
  String get importStoryFile => 'Import story file';

  @override
  String get importStoryTitle => 'Import this story?';

  @override
  String importStoryPages(int count) {
    return 'Pages: $count';
  }

  @override
  String importStoryHero(String name) {
    return 'Hero in the file: $name';
  }

  @override
  String get importStoryChooseProfile => 'Add the story to';

  @override
  String get importStoryAction => 'Import story';

  @override
  String storyImported(String title) {
    return 'Story imported: $title';
  }

  @override
  String get storyAlreadyOnDevice => 'This story is already on this device.';

  @override
  String get importStoryNeedsProfile =>
      'Add a hero profile before importing a story.';

  @override
  String get storyFileWrongPassword =>
      'The password is wrong or the story file was changed.';

  @override
  String get storyFileInvalid =>
      'This is not a supported Iam - hero story file.';

  @override
  String get storyFileTooLarge =>
      'This story file is too large to open safely.';

  @override
  String get storyFileReadFailed =>
      'The selected story file could not be read.';

  @override
  String get storyFileFailed => 'The story file action could not be completed.';

  @override
  String get storyFileNewerVersion =>
      'This story file was created by a newer version of the app.';

  @override
  String get aiConnectionTitle => 'AI connection';

  @override
  String get aiConnectionBody =>
      'Choose whether new stories come from the offline sample or from the AI running on your own family PC.';

  @override
  String get aiConnectionParentNotice =>
      'These controls are for parents only. Children never see the PC address or the pairing.';

  @override
  String get storyGeneratorMode => 'Story generator';

  @override
  String get demoGeneratorMode => 'Demo · offline sample';

  @override
  String get localAiGeneratorMode => 'Local AI on the PC';

  @override
  String get storyGeneratorModeSaved => 'Story generator updated';

  @override
  String get bridgeAddress => 'PC bridge address';

  @override
  String get bridgeAddressHint => 'http://127.0.0.1:8765';

  @override
  String get bridgeAddressInvalid =>
      'Enter a full address, for example http://192.168.1.20:8765.';

  @override
  String get saveBridgeAddress => 'Save address';

  @override
  String get bridgeAddressSaved => 'PC bridge address saved';

  @override
  String get testBridgeConnection => 'Test connection';

  @override
  String bridgeReachable(String version) {
    return 'The PC bridge answered. Version $version.';
  }

  @override
  String get bridgeStatusReady => 'Ready';

  @override
  String get bridgeStatusUnavailable => 'Not available';

  @override
  String get bridgeLibraryStatus => 'PC story library';

  @override
  String get pairWithPc => 'Pair with PC';

  @override
  String get pairDeviceTitle => 'Pair this device';

  @override
  String get pairDeviceBody =>
      'Look at the PC screen: it shows a 6-digit code for two minutes. Type that code here together with a name for this device.';

  @override
  String get pairingCode => '6-digit code from the PC';

  @override
  String get pairingCodeInvalid => 'Enter the 6 digits shown on the PC.';

  @override
  String get pairedDeviceNameLabel => 'Name for this device';

  @override
  String get pairedDeviceNameHint => 'Family tablet';

  @override
  String pairedDeviceNameInvalid(int max) {
    return 'Enter a name of up to $max characters.';
  }

  @override
  String get confirmPairing => 'Pair device';

  @override
  String get devicePaired => 'Device paired with the PC';

  @override
  String devicePairedAs(String name) {
    return 'Paired with the PC as $name';
  }

  @override
  String get deviceNotPaired => 'This device is not paired with the PC yet.';

  @override
  String get forgetPairedDevice => 'Forget this device';

  @override
  String get forgetPairedDeviceTitle => 'Forget this pairing?';

  @override
  String get forgetPairedDeviceBody =>
      'This device stops using the PC until it is paired again. Remove it on the PC as well if it should not stay listed there.';

  @override
  String get pairedDeviceForgotten => 'Pairing removed from this device';

  @override
  String get pairedDevicesTitle => 'Devices paired with the PC';

  @override
  String get pairedDevicesBody =>
      'Everything listed here can reach the PC. Remove one and it has to pair again.';

  @override
  String get pairedDevicesEmpty => 'The PC lists no paired devices.';

  @override
  String pairedDeviceThisDevice(String name) {
    return '$name · this device';
  }

  @override
  String pairedDeviceSince(String date) {
    return 'Paired $date';
  }

  @override
  String pairedDeviceLastSeen(String date) {
    return 'Last seen $date';
  }

  @override
  String get pairedDeviceNeverSeen => 'Not used since pairing';

  @override
  String get removePairedDevice => 'Remove';

  @override
  String removePairedDeviceTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removePairedDeviceBody =>
      'That device loses access to the PC at once. It can pair again with a new code.';

  @override
  String pairedDeviceRemoved(String name) {
    return '$name can no longer reach the PC';
  }

  @override
  String get openAiConnectionSettings => 'Open AI connection settings';

  @override
  String get localAiModeNotice =>
      'Stories are written by the AI on your family PC. The PC, its bridge, and its model must be running.';

  @override
  String get localAiSubmitting => 'Sending the request to the PC…';

  @override
  String get localAiQueued => 'Waiting for the PC to start.';

  @override
  String localAiQueuedPosition(int position) {
    return 'Waiting on the PC · $position in line.';
  }

  @override
  String get localAiWriting => 'The PC is writing the story…';

  @override
  String get localAiChecking => 'Checking the finished pages…';

  @override
  String get bridgeUnreachable =>
      'The PC did not answer. Check that the bridge is running and that the address is correct.';

  @override
  String get bridgeBlockedByBrowser =>
      'The browser did not let this page contact the PC. On the PC itself, or on a device that runs Tailscale, open the browser\'s site settings for this page, set \"Local network access\" to Allow, and reload. If it still fails, check that the bridge is running and that the address is correct.';

  @override
  String get bridgeTimedOut => 'The PC took too long to answer.';

  @override
  String get bridgeNotPaired =>
      'Pair this device with the PC before generating a story there.';

  @override
  String get bridgeUnauthorized => 'The PC refused this device. Pair it again.';

  @override
  String get bridgeRateLimited =>
      'Too many pairing requests. Wait a minute and try again.';

  @override
  String get bridgePairingNotFound =>
      'That pairing is no longer waiting. Start a new one.';

  @override
  String get bridgePairingExpired =>
      'The code expired. Ask the PC for a new one.';

  @override
  String get bridgeInvalidPairingCode =>
      'That code is not correct. Five wrong codes cancel the pairing.';

  @override
  String get bridgeInvalidRequest => 'The PC refused this story request.';

  @override
  String get bridgeDeviceNotFound => 'The PC no longer lists that device.';

  @override
  String get bridgeCannotRemoveThisDevice =>
      'Use “Forget this device” to unpair this device.';

  @override
  String get bridgeJobNotFound => 'The PC no longer knows this story request.';

  @override
  String get bridgeGenerationFailed =>
      'The PC could not finish the story. Nothing was saved.';

  @override
  String get bridgeGenerationCancelled =>
      'Story generation was cancelled. Nothing was saved.';

  @override
  String get bridgeInvalidResponse =>
      'The PC answered with something this app cannot read.';

  @override
  String get bridgeProblem => 'The PC bridge reported a problem.';

  @override
  String get bridgeStoryNotFound => 'The PC no longer has this story.';

  @override
  String get librarySyncTitle => 'Offline story library';

  @override
  String get librarySyncBody =>
      'Bring the family\'s stories from the PC onto this device so they can be read when the PC is off.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get librarySyncRunning => 'Syncing with the PC…';

  @override
  String get librarySyncNever => 'This device has not synced with the PC yet.';

  @override
  String librarySyncLastRun(String moment) {
    return 'Last sync: $moment';
  }

  @override
  String librarySyncResult(int added, int updated, int removed) {
    return '$added new · $updated updated · $removed removed';
  }

  @override
  String get librarySyncUpToDate => 'This device already matches the PC.';

  @override
  String get librarySyncPendingProfilesTitle => 'Waiting for a hero profile';

  @override
  String librarySyncPendingProfile(int count, String name) {
    return '$count stories for $name stay on the PC: this device has no profile for that child.';
  }

  @override
  String get librarySyncPendingProfilesBody =>
      'A child\'s profile belongs to the device it was created on. Restore that device\'s backup here, or create stories for this child from this device, and their stories will sync too.';

  @override
  String get removedStoriesTitle => 'Stories removed from this device';

  @override
  String removedStoriesBody(int count) {
    return '$count stories were removed from this device only. They are still on the PC, and sync leaves them alone until you ask for them.';
  }

  @override
  String get redownloadRemovedStories => 'Download them again';

  @override
  String get redownloadRemovedStoriesDone =>
      'The next sync will bring those stories back';

  @override
  String get deleteBridgeStoryTitle => 'Where should this story be deleted?';

  @override
  String get deleteBridgeStoryBody =>
      'This story is also in the library on the family PC, so there are two different things you can do.';

  @override
  String get removeStoryFromDevice => 'Remove from this device';

  @override
  String get removeStoryFromDeviceDetail =>
      'Deletes the copy here. The story stays on the PC, and this device will not download it again until you ask for it.';

  @override
  String get deleteStoryEverywhere => 'Delete everywhere';

  @override
  String get deleteStoryEverywhereDetail =>
      'Deletes the story on the PC and on every device in the family. This cannot be undone, and the PC has to be reachable.';

  @override
  String get storyRemovedFromDevice => 'Story removed from this device';

  @override
  String get storyDeletedEverywhere =>
      'Story deleted on the PC and on every device';

  @override
  String get storyAlreadyDeletedEverywhere =>
      'That story had already been deleted for the whole family';

  @override
  String get close => 'Close';

  @override
  String get illustrateStory => 'Illustrate this story';

  @override
  String get illustrateStoryTitle => 'Make pictures for this story?';

  @override
  String get illustrateStoryBody =>
      'The family PC draws one picture for every page. That takes a few minutes per page, so leave the PC on until it is finished. You can stop at any time and the pictures that are already done are kept.';

  @override
  String get startIllustrating => 'Make the pictures';

  @override
  String get stopIllustrating => 'Stop';

  @override
  String get illustrationsSendingPhoto => 'Sending the hero photo to the PC…';

  @override
  String get illustrationsSubmitting => 'Asking the PC to start drawing…';

  @override
  String get illustrationsDrawingAny => 'The PC is drawing the pictures…';

  @override
  String illustrationsDrawing(int done, int total) {
    return 'Drawing picture $done of $total…';
  }

  @override
  String get illustrationsDownloading =>
      'Bringing the finished pictures to this device…';

  @override
  String illustrationsReady(int count) {
    return '$count pictures are ready.';
  }

  @override
  String illustrationsPartlyReady(int done, int total) {
    return '$done of $total pictures are ready. The PC could not draw the rest.';
  }

  @override
  String get illustrationsNoneDrawn => 'The PC could not draw any pictures.';

  @override
  String get illustrationsAlreadyDone => 'Every page already has its picture.';

  @override
  String get illustrationsStopped =>
      'Drawing stopped. The pictures that were finished are kept.';

  @override
  String illustrationsNotFetched(int count) {
    return '$count pictures could not be brought to this device.';
  }

  @override
  String get referencePhotoSkipped =>
      'The hero photo could not be used, so the faces in the pictures are not their own.';

  @override
  String librarySyncPictures(int count) {
    return '$count new pictures';
  }

  @override
  String get bridgeProfileNotFound => 'The PC does not know this child yet.';

  @override
  String get bridgePhotoTooLarge => 'That photo is too large for the PC.';

  @override
  String get bridgeUnsupportedImage =>
      'The PC can only use a JPEG or a PNG photo.';

  @override
  String get bridgeIllustrationNotFound => 'The PC no longer has that picture.';

  @override
  String get bridgeIllustrationNotReady =>
      'That picture has not been made yet.';

  @override
  String get heroSheetTitle => 'How the hero is drawn';

  @override
  String get heroSheetIntro =>
      'The PC reads this child\'s photo once and draws the same hero in every story. You decide what that hero always wears and carries.';

  @override
  String get heroSheetReadFromPhoto => 'Read from the photo';

  @override
  String get heroSheetHair => 'Hair';

  @override
  String get heroSheetSkinTone => 'Skin';

  @override
  String get heroSheetEyeColor => 'Eyes';

  @override
  String get heroSheetNotReadYet => 'The PC has not read this photo yet.';

  @override
  String get heroSheetOutfit => 'Always wears';

  @override
  String get heroSheetProp => 'Always carries';

  @override
  String get heroSheetWardrobeHelper =>
      'A short phrase in English, because the drawing model reads English.';

  @override
  String get heroSheetReadAgain => 'Read again from the photo';

  @override
  String get heroSheetRereadDone => 'The PC read the photo again.';

  @override
  String get heroSheetRereadPending =>
      'The PC is busy. It will read the photo again shortly.';

  @override
  String get heroSheetRereadFailed => 'The PC could not read the photo again.';

  @override
  String get heroSheetSaveFailed =>
      'What the hero wears could not be saved on the PC.';

  @override
  String get heroSheetUnavailable =>
      'The PC did not answer, so the hero\'s look is not shown.';

  @override
  String get settingsSubtitle => 'Everything a parent decides for this device.';

  @override
  String get settingsFamilyTitle => 'Family';

  @override
  String get settingsFamilyBody =>
      'The heroes on this device, and the language the app speaks.';

  @override
  String get familyPeopleTitle => 'People in stories';

  @override
  String familyPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'Nobody saved yet',
    );
    return '$_temp0';
  }

  @override
  String get familyPeopleBody =>
      'Mum, Dad, sisters, brothers, grandparents and friends who can join a story. Photos stay on this device.';

  @override
  String get familyPeopleEmptyTitle => 'Nobody saved yet';

  @override
  String get familyPeopleEmptyBody => 'Add the people a story can include.';

  @override
  String get addFamilyMember => 'Add a person';

  @override
  String get editFamilyMember => 'Edit person';

  @override
  String get familyMemberName => 'Name';

  @override
  String get familyMemberNameRequired => 'Enter a name.';

  @override
  String get familyMemberRole => 'Who is this?';

  @override
  String get familyRoleMother => 'Mother';

  @override
  String get familyRoleFather => 'Father';

  @override
  String get familyRoleSister => 'Sister';

  @override
  String get familyRoleBrother => 'Brother';

  @override
  String get familyRoleGrandmother => 'Grandmother';

  @override
  String get familyRoleGrandfather => 'Grandfather';

  @override
  String get familyRoleFriend => 'Friend';

  @override
  String get familyRoleOther => 'Someone else';

  @override
  String get familyMemberLooks => 'What they look like (optional)';

  @override
  String get familyMemberLooksHint => 'Hair, glasses, a scarf';

  @override
  String get familyMemberPhotoNote =>
      'The photo stays on this device. It is sent to draw a story only after you agree each time.';

  @override
  String get familyMemberSave => 'Save';

  @override
  String familyMemberDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get familyMemberDeleteBody =>
      'Their photo is removed from this device.';

  @override
  String familyMemberLimit(int count) {
    return 'You can save up to $count people.';
  }

  @override
  String get familyMemberSaveFailed => 'Could not save. Please try again.';

  @override
  String get settingsReadingTitle => 'Reading';

  @override
  String get settingsReadingBody =>
      'How story pages look, and how they are read aloud.';

  @override
  String get settingsPcTitle => 'The PC';

  @override
  String get settingsPcBody =>
      'Where stories are written, which devices the PC trusts, and the offline library.';

  @override
  String get settingsSafetyTitle => 'Safety';

  @override
  String get settingsSafetyBody =>
      'The parent PIN, and each child\'s story language, ideas and topics to avoid.';

  @override
  String get settingsDataTitle => 'Your data';

  @override
  String get settingsDataBody =>
      'Backups, what stays on this device, and deleting all of it.';

  @override
  String get settingsAboutSummary =>
      'What this app is and what writes its stories';

  @override
  String get appsTitle => 'Apps';

  @override
  String get appsSummary => 'Iam - hero for Android and iPhone';

  @override
  String get appsBody => 'Put Iam - hero on a phone or tablet.';

  @override
  String get appsAndroidTitle => 'Android';

  @override
  String get appsAndroidDownload => 'Download for Android (APK)';

  @override
  String get appsAndroidOpen =>
      'Press the button on your phone, then open the downloaded file.';

  @override
  String get appsAndroidAllow =>
      'If Android asks, allow your browser to install apps, then press Install.';

  @override
  String get appsAndroidUpdate =>
      'To update, download again and install the new version over the old one. Your books stay.';

  @override
  String get appsIphoneTitle => 'iPhone and iPad';

  @override
  String get appsIphoneHome =>
      'The easy way: open the website in Safari, press Share, then Add to Home Screen. No file is needed.';

  @override
  String get appsIphoneDownload => 'Download for iPhone (IPA)';

  @override
  String get appsIphoneSideload =>
      'To use the app file instead, download it on a computer and install it with Sideloadly (sideloadly.io) and your family’s own Apple ID. The file is unsigned, so it cannot be opened directly on the iPhone.';

  @override
  String get appsIphoneRenew =>
      'With a free Apple ID, the app must be renewed from the computer every 7 days.';

  @override
  String get appsThisDevice => 'For this device';

  @override
  String get appsGoodToKnow => 'Good to know';

  @override
  String appsBooksStay(String page) {
    return 'Books stay where they were made. An app and a browser each have their own shelf, even on the same phone. To move books, save a backup file in Settings > $page and restore it in the other place.';
  }

  @override
  String get appsPasswordOnce =>
      'In the app, a parent enters the family password once.';

  @override
  String get appsUpdateHere =>
      'To check for an update, open this page on the website and compare the version numbers.';

  @override
  String appsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get appsVersionNone =>
      'This version was built by hand and has no number.';

  @override
  String appsLinkFailed(String link) {
    return 'Could not open the link: $link';
  }

  @override
  String get cloudPasswordTitle => 'Family password';

  @override
  String get cloudPasswordBody =>
      'Enter the password you use on the website. It is kept only in this device’s protected storage, sent only to your family’s own site, and is never part of a backup.';

  @override
  String get cloudPasswordShow => 'Show the password';

  @override
  String get cloudPasswordHide => 'Hide the password';

  @override
  String get cloudPasswordCheck => 'Check and save';

  @override
  String get cloudPasswordSaved =>
      'The password is right. You can make stories now.';

  @override
  String get cloudPasswordWrong =>
      'That password was not accepted. Check for capital letters and try again.';

  @override
  String get cloudPasswordUnreachable =>
      'The website did not answer. Check the internet connection, then try again.';

  @override
  String get cloudPasswordNotKept =>
      'This device could not keep the password. Try again.';

  @override
  String get cloudPasswordForget => 'Remove the password from this device';

  @override
  String get cloudPasswordEnter => 'Enter the family password';

  @override
  String get cloudPasswordNeeded =>
      'Before this device can make stories, a parent enters the family password once.';

  @override
  String get cloudPasswordChanged =>
      'The family password was changed. Enter the new one to go on.';

  @override
  String get cloudPasswordWebsite =>
      'Only the Android and iPhone apps need this. On the website, your browser asks for the password.';

  @override
  String get cloudAccessReady => 'Entered on this device';

  @override
  String get cloudAccessMissing => 'Not entered yet';

  @override
  String get cloudAccessRefused => 'No longer accepted';

  @override
  String get cloudNoAddressTitle => 'This app cannot make stories';

  @override
  String get cloudNoAddressBody =>
      'This copy of the app was built without the address of your family’s website, so it cannot make new stories. Everything else works.';

  @override
  String get cloudSignedOut =>
      'The family password is missing or was changed. Enter it, then continue. Finished pages are kept.';

  @override
  String get settingsNoHeroes => 'No hero profiles on this device yet';

  @override
  String settingsReadingTextSizeValue(String size) {
    return 'Text size: $size';
  }

  @override
  String get settingsReadingMixed => 'Mixed';

  @override
  String get settingsReadingEasyOn => 'easy-reading font on';

  @override
  String get settingsReadingEasyOff => 'easy-reading font off';

  @override
  String get settingsReadingEasySome => 'easy-reading font for some heroes';

  @override
  String get settingsPcDemo => 'Demo stories';

  @override
  String get settingsPcNotPaired => 'The PC · not paired yet';

  @override
  String get settingsPcPaired => 'Paired with the PC';

  @override
  String get settingsPcNeverSynced => 'not synced yet';

  @override
  String settingsPcSyncedAt(String moment) {
    return 'synced $moment';
  }

  @override
  String get settingsSafetyPinOn => 'Parent PIN on';

  @override
  String get settingsSafetyPinOff => 'No parent PIN';

  @override
  String settingsDataSummary(int count) {
    return 'Stories on this device: $count';
  }

  @override
  String get settingsNarrationTitle => 'Reading aloud';

  @override
  String get settingsNarrationBody =>
      'Reading speed, how much is read, and the sleep timer are chosen in the reader each time a story is read aloud. None of it is stored on this device.';

  @override
  String get settingsDangerZone => 'Cannot be undone';

  @override
  String get nameSpellingsTitle => 'Name in each language';

  @override
  String nameSpellingsBody(String name) {
    return 'How $name\'s name is written in each story language. Leave one empty to use the name exactly as you typed it.';
  }

  @override
  String get nameSpellingsHint => 'Same name, that language\'s letters';

  @override
  String get suggestNameSpellings => 'Ask the PC';

  @override
  String get nameSpellingsSuggesting => 'Asking the PC how to write the name…';

  @override
  String get nameSpellingsSuggested =>
      'The PC filled these in. Check them before you save.';

  @override
  String get nameSpellingsSuggestFailed =>
      'The PC could not suggest spellings. You can type them yourself.';

  @override
  String get nameSpellingsNeedName => 'Type the name first.';

  @override
  String get nameSpellingsNeedPc =>
      'Connect the family PC to have these filled in for you.';

  @override
  String get nameSpellingTooLong => 'That is too long for a name.';

  @override
  String cloudConsentTitle(String name) {
    return 'Use the photo of $name?';
  }

  @override
  String get cloudNotice =>
      'Cloudflare AI receives a resized photo, a close-up of the face, a short description of how the hero looks, age, gender, story ideas, preferences and exclusions. The hero’s name stays on this device; the names and descriptions of family members you choose for a story are sent. Keep private details out of prompts. Books stay on this device.';

  @override
  String get cloudWordsTitle => 'Send the words of this story?';

  @override
  String get cloudWordsNotice =>
      'Only the story’s words, the reading age and your content rules go to Cloudflare AI. No photo or picture is sent, and the hero’s name is replaced first.';

  @override
  String get cloudAccept => 'Allow for this book';

  @override
  String get cloudConsentPeople =>
      'Photos of these people are also sent, so they look like themselves in the pictures. Untick a person to draw them from words only.';

  @override
  String get cloudQuota =>
      'The AI limit was reached. Retry the saved request later.';

  @override
  String get cloudFailed =>
      'Could not finish this book. Check your connection and retry the saved request.';

  @override
  String get cloudStorageFull =>
      'This device has no room left for the pictures. Finished pages are kept. Free some space, then continue.';

  @override
  String generationPicturesDrawn(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total pictures',
      one: '1 picture',
    );
    return '$done of $_temp0 drawn';
  }

  @override
  String get keepWithoutPictures => 'Keep without the missing pictures';

  @override
  String get liveStageWriting => 'Writing the story';

  @override
  String get liveStageHero => 'Getting the hero ready';

  @override
  String get liveStageFinishing => 'Putting the book together';

  @override
  String get liveKeepOpen =>
      'Keep this app open while the book is made. Closing it stops the work. Open the app again and tap the arrow on this book to pick up where it stopped.';

  @override
  String get liveDraftNotice =>
      'Draft pictures, not approved yet. Only a parent can see them here.';

  @override
  String liveEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'About $_temp0 left';
  }

  @override
  String get liveBookInProgress => 'A book is being made';

  @override
  String get liveSeeProgress => 'See how far it is';

  @override
  String cloudQuotaDaily(String time) {
    return 'Today\'s free AI allowance is used up. It starts again at $time. Finished pages are kept.';
  }

  @override
  String get cloudQuotaShort =>
      'The AI is busy for a moment. Wait a few minutes, then continue.';

  @override
  String get storyFlavors => 'Story flavors';

  @override
  String get islamicFlavor => 'Islamic';

  @override
  String get funnyFlavor => 'Funny';

  @override
  String get learningFlavor => 'Learn';

  @override
  String get bedtimeFlavor => 'Bedtime';

  @override
  String get surpriseBook => 'Surprise me';

  @override
  String get ramadanWorld => 'Ramadan';

  @override
  String get spaceWorld => 'Space';

  @override
  String get oceanWorld => 'Ocean';

  @override
  String get dinoWorld => 'Dinosaurs';

  @override
  String get castleWorld => 'Castle';

  @override
  String get dreamWorld => 'Dreams';

  @override
  String get ramadanIdea => 'Ramadan nights in Egypt';

  @override
  String get spaceIdea => 'A rocket trip to Saturn';

  @override
  String get oceanIdea => 'A hidden city under the sea';

  @override
  String get dinoIdea => 'An adventure with a baby dinosaur';

  @override
  String get castleIdea => 'A castle above the clouds';

  @override
  String get dreamIdea => 'A sleepy fox on the moon';

  @override
  String get surpriseIdea01 => 'A tiny star that lost its twinkle';

  @override
  String get surpriseIdea02 => 'A picnic on a friendly comet';

  @override
  String get surpriseIdea03 => 'A robot who wants to learn to dance';

  @override
  String get surpriseIdea04 => 'A turtle who carries a lighthouse';

  @override
  String get surpriseIdea05 => 'A seahorse race through the coral';

  @override
  String get surpriseIdea06 => 'A message in a bottle from a faraway friend';

  @override
  String get surpriseIdea07 => 'A baby dragon who is afraid of fire';

  @override
  String get surpriseIdea08 => 'A little dinosaur who finds a giant egg';

  @override
  String get surpriseIdea09 => 'A dinosaur who loves to paint';

  @override
  String get surpriseIdea10 => 'A knight who is scared of the dark';

  @override
  String get surpriseIdea11 =>
      'A castle where every room has a different season';

  @override
  String get surpriseIdea12 => 'A cloud that wants to touch the mountains';

  @override
  String get surpriseIdea13 => 'A bedtime lantern that visits sleepy animals';

  @override
  String get surpriseIdea14 => 'A cat who sails on a pillow boat';

  @override
  String get surpriseIdea15 => 'A rainbow slide into the dream forest';

  @override
  String get surpriseIdea16 => 'A lantern parade through the old town';

  @override
  String get surpriseIdea17 => 'A tiny garden that grew overnight';

  @override
  String get surpriseIdea18 => 'A brave little snail on a big journey';

  @override
  String get surpriseIdea19 => 'A treasure map drawn by a friendly bear';

  @override
  String get surpriseIdea20 => 'A rainy day that turns into a parade';

  @override
  String get surpriseIdea21 => 'A bakery where the bread tells jokes';

  @override
  String get surpriseIdea22 => 'A train that rides through all four seasons';

  @override
  String get surpriseIdea23 => 'Two friends who build a boat from boxes';

  @override
  String get surpriseIdea24 => 'A lost kite that finds its way home';

  @override
  String get kindLesson => 'Kindness';

  @override
  String get shareLesson => 'Sharing';

  @override
  String get braveLesson => 'Courage';

  @override
  String get patientLesson => 'Patience';

  @override
  String get gratefulLesson => 'Gratitude';

  @override
  String get yourBook => 'Your book';

  @override
  String get heroReuse =>
      'Your hero’s photo is used to write the story and create a reusable illustrated hero. The drawing stays on this device and guides every picture. A close-up of the face and a short description of how the hero looks go with every picture. A new photo creates a new hero on the next story.';

  @override
  String get nameSpellingsBodyUnnamed =>
      'How this child\'s name is written in each story language. Leave one empty to use the name exactly as you typed it.';

  @override
  String storyStep(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get celebrationTitle => 'Hooray!';

  @override
  String get importStoryFileBody =>
      'Add a story another family shared with you.';

  @override
  String get iconCredits =>
      'Navigation icons: Solar by 480 Design, CC BY 4.0. 3D pictures: Fluent Emoji by Microsoft, MIT.';

  @override
  String get picturesTitle => 'Pictures';

  @override
  String picturesDrawMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Draw the $count missing pictures',
      one: 'Draw the missing picture',
    );
    return '$_temp0';
  }

  @override
  String picturesDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pictures drawn.',
      one: 'One picture drawn.',
      zero: 'No pictures were drawn.',
    );
    return '$_temp0';
  }

  @override
  String get picturesAnother => 'Draw another version';

  @override
  String get picturesDrawing => 'Drawing the picture. This can take a minute.';

  @override
  String get picturesAbsent => 'No picture yet';

  @override
  String get picturesCoverTitle => 'Cover';

  @override
  String get picturesCoverDraw => 'Draw a cover';

  @override
  String get picturesCoverAnother => 'Draw another cover';

  @override
  String get picturesCoverAbsent =>
      'No cover yet. The shelf shows the first picture.';

  @override
  String get picturesCurrent => 'Now';

  @override
  String get picturesNew => 'New';

  @override
  String get picturesKeepNew => 'Keep the new one';

  @override
  String get picturesKeepCurrent => 'Keep the one I have';

  @override
  String get picturesSaved => 'The picture was saved.';

  @override
  String get picturesQuota =>
      'The free drawing limit is used up for now. Nothing was changed. Try again later.';

  @override
  String get picturesNoRoom =>
      'This device has no room for the picture. The current picture was kept.';

  @override
  String get picturesFailed =>
      'The picture could not be drawn. The current picture was kept.';

  @override
  String get faceFramerTitle => 'Frame the face';

  @override
  String get faceFramerHint =>
      'Drag and pinch until the face fills the square.';

  @override
  String get faceTipOnePerson => 'Only one person in the photo.';

  @override
  String get faceTipFacing => 'Facing the camera, in good light.';

  @override
  String get faceTipNoCovering => 'No hat or sunglasses.';

  @override
  String get faceFramerUse => 'Use this frame';

  @override
  String get frameFaceButton => 'Frame the face';

  @override
  String get heroLookTitle => 'How the hero looks';

  @override
  String get heroLookOpen => 'Check the hero';

  @override
  String get heroLookSaveFirst =>
      'Save the profile first, then check the hero.';

  @override
  String get heroLookPhoto => 'Photo';

  @override
  String get heroLookHero => 'Hero';

  @override
  String get heroLookNoHero =>
      'No hero drawn yet. The first book draws one, or draw it now.';

  @override
  String get heroLookWordsLabel =>
      'What can be seen: hair, eyes, skin, glasses';

  @override
  String get heroLookReadPhoto => 'Read from the photo';

  @override
  String get heroLookSaveWords => 'Save the words';

  @override
  String get heroLookWordsSaved => 'Words saved. The next hero uses them.';

  @override
  String get heroLookDescribed =>
      'Check the words and correct them if needed, then save.';

  @override
  String get heroLookDraw => 'Draw the hero';

  @override
  String get heroLookAnother => 'Another version';

  @override
  String get heroLookDrawing => 'Drawing the hero. This can take a minute.';

  @override
  String get heroLookKept =>
      'Kept. Every book uses this hero until the photo or words change.';

  @override
  String get picturesStopped => 'Stopped. Nothing was changed.';
}
