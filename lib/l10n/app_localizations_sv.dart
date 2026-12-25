// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appName => 'Iam - hero';

  @override
  String get home => 'Hem';

  @override
  String get create => 'Skapa';

  @override
  String get library => 'Bibliotek';

  @override
  String get settings => 'Inställningar';

  @override
  String get createFirstStory => 'Skapa en första berättelse';

  @override
  String get profileIncompleteTitle => 'Det här slottet behöver en hjälte!';

  @override
  String get profileIncompleteBody =>
      'Lägg till ett barn, så handlar alla berättelser här om barnet.';

  @override
  String get setUpProfile => 'Lägg till profil';

  @override
  String get readingAs => 'Läser som';

  @override
  String get greetingMorning => 'God morgon';

  @override
  String get greetingAfternoon => 'God eftermiddag';

  @override
  String get greetingEvening => 'God kväll';

  @override
  String get greetingNight => 'God natt';

  @override
  String get greetingDraftsWaiting =>
      'Nya berättelser väntar på att en förälder läser dem.';

  @override
  String get greetingCreateStory => 'Kvällens berättelse är inte skriven än.';

  @override
  String get keepReading => 'Fortsätt läsa';

  @override
  String get newStory => 'Ny berättelse';

  @override
  String readingBadgesEarned(int earned, int total) {
    return '$earned av $total';
  }

  @override
  String draftsWaitingForReview(int count) {
    return 'Utkast som väntar på granskning: $count';
  }

  @override
  String get draftsWaitingHint => 'Endast för föräldrar · syns inte på hyllan';

  @override
  String get onTheShelf => 'På hyllan';

  @override
  String get seeAll => 'Visa alla';

  @override
  String get editProfile => 'Redigera hjälteprofil';

  @override
  String get profileTitle => 'Hjälteprofil';

  @override
  String get profilesTitle => 'Hjälteprofiler';

  @override
  String get profilesSubtitle =>
      'Lägg till en privat profil för varje barn som kan vara hjälte i en berättelse.';

  @override
  String get addProfile => 'Lägg till profil';

  @override
  String get manageProfiles => 'Hantera hjälteprofiler';

  @override
  String profileCount(int count) {
    return 'Profiler: $count';
  }

  @override
  String get noProfilesTitle => 'Inga hjälteprofiler ännu';

  @override
  String get noProfilesBody =>
      'Lägg till den första barnprofilen för att skapa personliga berättelser.';

  @override
  String get profileIntro =>
      'Barnets information stannar på enheten och sparas aldrig i appens källkod.';

  @override
  String get childName => 'Barnets namn';

  @override
  String get age => 'Ålder';

  @override
  String get genderTitle => 'Är hjälten en flicka eller pojke?';

  @override
  String get girl => 'Flicka';

  @override
  String get boy => 'Pojke';

  @override
  String get genderRequired => 'Välj flicka eller pojke.';

  @override
  String get genderNotSet => 'Flicka/pojke har inte valts';

  @override
  String get referencePhoto => 'Referensfoto';

  @override
  String get choosePhoto => 'Välj foto';

  @override
  String get replacePhoto => 'Byt foto';

  @override
  String get removePhoto => 'Ta bort foto';

  @override
  String get saveProfile => 'Spara profil';

  @override
  String get profileSaved => 'Profilen sparades';

  @override
  String get nameRequired => 'Ange barnets namn.';

  @override
  String get ageInvalid => 'Ange en ålder mellan 1 och 17.';

  @override
  String get birthDate => 'Födelsedatum';

  @override
  String get chooseBirthDate => 'Välj födelsedatum';

  @override
  String get changeBirthDate => 'Ändra datum';

  @override
  String get birthDateHelper =>
      'Åldern som används i berättelserna uppdateras vid varje födelsedag.';

  @override
  String birthDateLegacyAge(int age) {
    return 'Sparad ålder: $age. Välj ett födelsedatum så att den håller sig rätt.';
  }

  @override
  String get birthDateRequired => 'Välj barnets födelsedatum.';

  @override
  String get photoTooLarge => 'Välj ett foto som är mindre än 2 MB.';

  @override
  String get photoReadFailed => 'Det valda fotot kunde inte läsas.';

  @override
  String get photoRequired => 'Välj ett referensfoto.';

  @override
  String get createStoryTitle => 'Ny berättelse';

  @override
  String get whoIsTheHero => 'Vem är hjälten?';

  @override
  String get add => 'Lägg till';

  @override
  String heroAgeGender(int age, String gender) {
    return '$age · $gender';
  }

  @override
  String get whatHappens => 'Vad händer?';

  @override
  String get lessonHint => 'Och lärdomen den förmedlar';

  @override
  String get howLong => 'Hur lång?';

  @override
  String get pages => 'sidor';

  @override
  String get textPerPage => 'Text på varje sida';

  @override
  String get textLittle => 'Lite';

  @override
  String get textSome => 'Lagom';

  @override
  String get textLots => 'Mycket';

  @override
  String sentencesPerPage(int min, int max) {
    return '$min–$max meningar';
  }

  @override
  String get storyMood => 'Känslan';

  @override
  String get moodCalm => 'Lugn';

  @override
  String get moodCheerful => 'Glad';

  @override
  String get moodAdventurous => 'Äventyrlig';

  @override
  String readingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cirka $count minuter att läsa',
      one: 'Cirka en minut att läsa',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryTitle => 'Ett verkligt ögonblick (valfritt)';

  @override
  String get storyMemoryIntro =>
      'De här orden skickas med sagan. Om du väljer sparade personer får du först frågan om deras foton också får skickas.';

  @override
  String get storyMemoryEvent => 'En verklig händelse';

  @override
  String get storyMemoryEventHint => 'Första skoldagen';

  @override
  String get storyMemoryObject => 'En favoritsak';

  @override
  String get storyMemoryObjectHint => 'En röd ryggsäck';

  @override
  String get personRoleMother => 'Mamma';

  @override
  String get personRoleFather => 'Pappa';

  @override
  String get personRoleSister => 'Syster';

  @override
  String get personRoleBrother => 'Bror';

  @override
  String get personRoleGrandmother => 'Mormor eller farmor';

  @override
  String get personRoleGrandfather => 'Morfar eller farfar';

  @override
  String get storyMemoryPeople => 'Vem följer med?';

  @override
  String get storyMemoryName => 'Namn (valfritt)';

  @override
  String get storyMemoryOthers => 'Någon annan';

  @override
  String get storyMemoryAddPerson => 'Lägg till en person';

  @override
  String storyMemoryRemovePerson(String role) {
    return 'Ta bort $role';
  }

  @override
  String get storyPersonAddPhoto => 'Lägg till foto';

  @override
  String storyPersonAddPhotoOf(String name) {
    return 'Lägg till foto på $name';
  }

  @override
  String storyPersonEdit(String name) {
    return 'Ändra $name';
  }

  @override
  String storyPeopleFull(int count, String name) {
    return '$count personer kan följa med. $name är sparad till en annan saga.';
  }

  @override
  String get personRoleFriend => 'Vän';

  @override
  String storyMemoryPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryPreviewTitle => 'Uppgifter som skickas med sagan';

  @override
  String storyMemoryPreviewEvent(String event) {
    return 'Händelse: $event';
  }

  @override
  String storyMemoryPreviewObject(String object) {
    return 'Favoritsak: $object';
  }

  @override
  String storyMemoryPreviewPerson(String name, String role) {
    return '$name, $role';
  }

  @override
  String get birthdayBookTitle => 'Födelsedagsbok';

  @override
  String get birthdayBookIntro =>
      'En berättelse som firar en födelsedag. Bara åldern och höjdpunkterna skickas. Dedikationen stannar på den här enheten.';

  @override
  String get birthdayAgeLabel => 'Åldern som firas';

  @override
  String birthdayAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age år',
      one: '1 år',
    );
    return '$_temp0';
  }

  @override
  String get birthdayYounger => 'Ett år yngre';

  @override
  String get birthdayOlder => 'Ett år äldre';

  @override
  String get birthdayHighlightsTitle => 'Årets höjdpunkter (högst 5)';

  @override
  String get birthdayHighlightLabel => 'Höjdpunkt';

  @override
  String get birthdayHighlightHint => 'Lärde sig cykla';

  @override
  String get birthdayHighlightRemove => 'Ta bort den här höjdpunkten';

  @override
  String get birthdayHighlightAdd => 'Lägg till en höjdpunkt';

  @override
  String get birthdayFromBooks => 'Från tidigare böcker';

  @override
  String get birthdayDedicationLabel => 'Dedikation (valfritt)';

  @override
  String get birthdayDedicationHint => 'Grattis på födelsedagen från oss alla';

  @override
  String get birthdayPreviewTitle =>
      'Födelsedagsuppgifter som skickas med berättelsen';

  @override
  String birthdayPreviewAge(int age) {
    return 'Firar $age år';
  }

  @override
  String birthdayPreviewHighlight(String text) {
    return 'Höjdpunkt: $text';
  }

  @override
  String birthdayPreviewDedication(String text) {
    return 'Dedikation, stannar på den här enheten: $text';
  }

  @override
  String get lookAndLanguage => 'Utseende och språk';

  @override
  String get storyLanguageEnglish => 'English';

  @override
  String get storyLanguageArabic => 'العربية';

  @override
  String get storyLanguageSwedish => 'Svenska';

  @override
  String get storyLanguageSomali => 'Soomaali';

  @override
  String get writeTheStory => 'Skriv berättelsen';

  @override
  String get demoGeneratorLabel => 'Demo';

  @override
  String get localAiGeneratorLabel => 'Lokal AI';

  @override
  String get profileSelectionRequired =>
      'Välj vilket barn som ska vara hjälten.';

  @override
  String get theme => 'Äventyrets tema';

  @override
  String get themeHint => 'Till exempel: en månträdgård';

  @override
  String get moral => 'Lärdom eller värde';

  @override
  String get pictureBookStyle => 'Bilderbok';

  @override
  String get watercolorStyle => 'Akvarell';

  @override
  String get threeDStyle => 'Färgstark 3D';

  @override
  String get classicWatercolorStyle => 'Klassisk akvarell';

  @override
  String get paperCutoutStyle => 'Pappersklipp';

  @override
  String get coloredPencilStyle => 'Färgpenna';

  @override
  String get cozy3dStyle => 'Mysig 3D';

  @override
  String get scandinavianStyle => 'Skandinavisk';

  @override
  String get arabicStorybookStyle => 'Arabisk sagobok';

  @override
  String get demoModeNotice =>
      'Demoläget skapar en tydligt markerad exempelberättelse helt utan dator och utan AI. Byt berättelsegenerator till Lokal AI i inställningarna för att skriva på familjens dator.';

  @override
  String get themeRequired => 'Beskriv äventyrets tema.';

  @override
  String get moralRequired => 'Lägg till en lärdom eller ett värde.';

  @override
  String get generatingTitle => 'Bygger äventyret';

  @override
  String get generatingBody =>
      'Skriver sidor och förbereder den privata lokala boken…';

  @override
  String get storyCreated => 'Berättelsen är klar';

  @override
  String get libraryTitle => 'Bokhyllan';

  @override
  String get librarySubtitle => 'Lagras endast på den här enheten';

  @override
  String get libraryStoredWithPc => 'Synkad med familjens dator';

  @override
  String get searchStoryTitles => 'Sök titlar';

  @override
  String get clearStorySearch => 'Rensa sökningen';

  @override
  String get emptyLibraryTitle => 'Bokhyllan väntar';

  @override
  String get emptyLibraryBody => 'Skapa ett första äventyr så visas det här.';

  @override
  String get openStory => 'Öppna berättelse';

  @override
  String get delete => 'Ta bort';

  @override
  String get deleteStoryTitle => 'Ta bort berättelsen?';

  @override
  String get deleteStoryBody => 'Berättelsen tas bort permanent från enheten.';

  @override
  String get cancel => 'Avbryt';

  @override
  String get confirmDelete => 'Ta bort permanent';

  @override
  String get readStory => 'Läs berättelsen';

  @override
  String get previousPage => 'Föregående';

  @override
  String get nextPage => 'Nästa';

  @override
  String pageProgress(int current, int total) {
    return 'Sida $current av $total';
  }

  @override
  String get readToMe => 'Läs för mig';

  @override
  String get playNarration => 'Spela berättarröst';

  @override
  String get pauseNarration => 'Pausa berättarröst';

  @override
  String get resumeNarration => 'Fortsätt berättarröst';

  @override
  String get stopNarration => 'Stoppa berättarröst';

  @override
  String get narrationUnavailable =>
      'Ingen kompatibel röst är installerad för språket.';

  @override
  String get narrationRecordTitle => 'Spela in din röst';

  @override
  String get narrationRecordIntro =>
      'Läs varje sida högt. Inspelningarna stannar på den här enheten. De laddas aldrig upp, skrivs inte ut i PDF:en och sparas inte i någon sagofil.';

  @override
  String narrationRecordedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sidor inspelade',
      one: '1 sida inspelad',
      zero: 'Ingen sida inspelad än',
    );
    return '$_temp0';
  }

  @override
  String narrationRecordingNow(int seconds) {
    return 'Spelar in... $seconds s';
  }

  @override
  String get narrationRecordReview =>
      'Lyssna och behåll den eller försök igen.';

  @override
  String get narrationRecordOutdated =>
      'Sidans ord har ändrats. Spela in den igen.';

  @override
  String get narrationRecordSaved => 'Inspelad. Din röst läser den här sidan.';

  @override
  String get narrationRecordNone =>
      'Ingen inspelning. Enhetens röst läser den här sidan.';

  @override
  String get narrationRecordStart => 'Spela in';

  @override
  String get narrationRecordReplace => 'Spela in igen';

  @override
  String get narrationRecordStop => 'Stopp';

  @override
  String get narrationRecordKeep => 'Behåll';

  @override
  String get narrationRecordListen => 'Lyssna';

  @override
  String get narrationRecordRetry => 'Försök igen';

  @override
  String get narrationRecordDelete => 'Ta bort inspelning';

  @override
  String get narrationRecordDenied =>
      'Mikrofonen är blockerad. Tillåt den i webbläsarens inställningar och försök igen.';

  @override
  String get narrationRecordNoMic =>
      'Ingen mikrofon hittades på den här enheten.';

  @override
  String get narrationRecordUnsupported =>
      'Den här webbläsaren kan inte spela in här. Öppna appen i Safari, Chrome eller Firefox via en säker länk.';

  @override
  String get narrationRecordFailed =>
      'Inspelningen fungerade inte. Försök igen.';

  @override
  String get narrationRecordInterrupted =>
      'Inspelningen avbröts eftersom appen inte längre visades på skärmen. Spela in sidan igen.';

  @override
  String get narrationRecordSaveFailed =>
      'Inspelningen kunde inte sparas på den här enheten.';

  @override
  String get narrationRecordEntry => 'Spela in din röst';

  @override
  String get settingsTitle => 'Inställningar och integritet';

  @override
  String get appLanguage => 'Appspråk';

  @override
  String get privacyTitle => 'Lokalt och privat';

  @override
  String get privacyBody =>
      'Profiluppgifter, foton och berättelser stannar i enhetens lokala lagring om du inte exporterar en krypterad säkerhetskopia manuellt. Ingen analys eller betald molntjänst används.';

  @override
  String get deleteAllData => 'Ta bort all lokal data';

  @override
  String get deleteAllTitle => 'Ta bort allt?';

  @override
  String get deleteAllBody =>
      'Alla profiler, familjemedlemmar, foton och berättelser tas bort permanent från enheten.';

  @override
  String get allDataDeleted => 'All lokal data togs bort';

  @override
  String get aboutTitle => 'Om Iam - hero';

  @override
  String get aboutBody =>
      'En privat familjebilderbok. Berättelserna skrivs av en lokal Ollama-modell och bilderna ritas av ComfyUI, båda på din egen dator.';

  @override
  String get english => 'Engelska';

  @override
  String get arabic => 'Arabiska';

  @override
  String get swedish => 'Svenska';

  @override
  String get somali => 'Somaliska';

  @override
  String get somethingWentWrong => 'Något gick fel.';

  @override
  String get retry => 'Försök igen';

  @override
  String get demoBadge => 'DEMO';

  @override
  String yearsOld(int age) {
    return '$age år';
  }

  @override
  String storyByHero(String name) {
    return 'Ett äventyr med $name i huvudrollen';
  }

  @override
  String get myKingdom => 'Mitt kungarike';

  @override
  String get kingdomTitle => 'Mitt kungarike';

  @override
  String get kingdomSubtitle => 'Välj din stil och se dina märken.';

  @override
  String get activeHero => 'Aktiv hjälte';

  @override
  String get chooseHero => 'Välj ett barn';

  @override
  String get editHeroProfile => 'Redigera namn och profil';

  @override
  String get addAnotherHero => 'Lägg till en hjälte';

  @override
  String get parentSecurityTitle => 'Föräldraskydd';

  @override
  String get parentSecurityBody =>
      'En valfri lokal PIN-kod skyddar profiler, Mitt kungarike, inställningar och radering. Den ersätter inte enhetens säkerhet.';

  @override
  String get parentPin => 'Föräldra-PIN';

  @override
  String get parentPinConfigured =>
      'En föräldra-PIN är aktiverad på den här enheten.';

  @override
  String get parentPinNotConfigured =>
      'Ingen föräldra-PIN är inställd. Föräldrakontrollerna är öppna.';

  @override
  String get setParentPin => 'Ställ in PIN';

  @override
  String get newStoryReadFirst => 'Läs en bok först';

  @override
  String get newStoryReadFirstTitle => 'Dags att läsa en bok!';

  @override
  String get newStoryReadFirstBody =>
      'Några böcker väntar på dig. Läs en och gör sedan en ny berättelse.';

  @override
  String get newStoryGrownUp => 'En vuxen har en berättelse att titta på';

  @override
  String get newStoryGrownUpBody =>
      'En ny berättelse väntar på att en vuxen ska titta på den. Fråga, och kom sedan tillbaka.';

  @override
  String get unreadLimitTitle => 'Böcker att läsa före en ny berättelse';

  @override
  String get unreadLimitBody =>
      'Ett barn med så här många olästa böcker läser en bok innan en ny berättelse görs.';

  @override
  String unreadLimitValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count olästa böcker',
      one: '1 oläst bok',
      zero: 'Av',
    );
    return '$_temp0';
  }

  @override
  String get unreadLimitChooseTitle => 'Olästa böcker före paus';

  @override
  String get unreadLimitNoPinTitle => 'Ställ in en föräldra-PIN först';

  @override
  String get unreadLimitNoPinBody =>
      'Bara en förälder ska ändra detta. Skapa en föräldra-PIN på den här sidan och kom sedan tillbaka.';

  @override
  String get changeParentPin => 'Byt PIN';

  @override
  String get removeParentPin => 'Ta bort PIN';

  @override
  String get lockParentArea => 'Lås nu';

  @override
  String get parentAreaLocked => 'Föräldraområdet är låst';

  @override
  String get enterParentPin =>
      'Ange den lokala föräldra-PIN-koden för att fortsätta.';

  @override
  String get incorrectParentPin => 'PIN-koden är fel.';

  @override
  String get unlock => 'Lås upp';

  @override
  String get newParentPin => 'Ny PIN';

  @override
  String get confirmParentPin => 'Bekräfta PIN';

  @override
  String get parentPinRequirements => 'Använd 4 till 8 siffror.';

  @override
  String get parentPinMismatch => 'PIN-koderna stämmer inte överens.';

  @override
  String get saveParentPin => 'Spara PIN';

  @override
  String get parentPinSaved => 'Föräldra-PIN sparades';

  @override
  String get parentPinRemoved => 'Föräldra-PIN togs bort';

  @override
  String get removeParentPinTitle => 'Ta bort föräldra-PIN?';

  @override
  String get removeParentPinBody =>
      'Föräldrakontrollerna förblir öppna på enheten tills en ny PIN ställs in.';

  @override
  String parentPinLockedSeconds(int seconds) {
    return 'För många försök. Försök igen om $seconds s.';
  }

  @override
  String parentPinLockedMinutes(int minutes) {
    return 'För många försök. Försök igen om $minutes min.';
  }

  @override
  String get changeParentPinTitle => 'Byt föräldra-PIN';

  @override
  String get currentParentPin => 'Nuvarande PIN';

  @override
  String get parentPinChanged => 'Föräldra-PIN ändrad';

  @override
  String get forgotParentPinBody =>
      'Det finns ingen återställning av PIN-koden. Om koden glöms bort är enda alternativet att radera all appdata; en krypterad säkerhetskopia återställer sedan familjens innehåll, eftersom en säkerhetskopia aldrig innehåller PIN-koden.';

  @override
  String get encryptedBackupTitle => 'Krypterad säkerhetskopia';

  @override
  String get encryptedBackupBody =>
      'Spara en lösenordsskyddad fil och återställ den på en annan enhet. Lösenordet sparas aldrig, så förvara det säkert.';

  @override
  String get exportEncryptedBackup => 'Exportera kopia';

  @override
  String get restoreEncryptedBackup => 'Återställ kopia';

  @override
  String get createBackupPasswordTitle => 'Skapa ett lösenord';

  @override
  String get enterBackupPasswordTitle => 'Ange säkerhetskopians lösenord';

  @override
  String get backupPassword => 'Lösenord för säkerhetskopian';

  @override
  String get confirmBackupPassword => 'Bekräfta lösenordet';

  @override
  String get backupPasswordRequirements =>
      'Använd minst 8 tecken. Lösenordet kan inte återställas.';

  @override
  String get backupPasswordMismatch => 'Lösenorden stämmer inte överens.';

  @override
  String get continueAction => 'Fortsätt';

  @override
  String get backupReadyTitle => 'Den krypterade kopian är klar';

  @override
  String get backupReadyBody =>
      'Välj Hämta säkerhetskopia för att spara den krypterade filen.';

  @override
  String get downloadBackup => 'Hämta säkerhetskopia';

  @override
  String get saveBackupDialogTitle => 'Spara krypterad Iam - hero-kopia';

  @override
  String get backupSaved => 'Den krypterade säkerhetskopian sparades';

  @override
  String restoreFileName(String name) {
    return 'Vald fil: $name';
  }

  @override
  String get confirmRestoreTitle => 'Ersätta lokala familjedata?';

  @override
  String confirmRestoreBody(int profiles, int stories) {
    return 'Kopian innehåller $profiles profiler och $stories berättelser. Återställning ersätter profiler, berättelser, aktiv hjälte och appspråk på den här enheten.';
  }

  @override
  String get restoreNow => 'Återställ nu';

  @override
  String get backupRestored => 'Den krypterade säkerhetskopian återställdes';

  @override
  String get backupWrongPassword =>
      'Lösenordet är fel eller säkerhetskopian har ändrats.';

  @override
  String get backupInvalid =>
      'Det här är inte en säkerhetskopia som stöds av Iam - hero.';

  @override
  String get backupTooLarge =>
      'Säkerhetskopian är för stor för att öppnas säkert.';

  @override
  String get backupFileReadFailed =>
      'Den valda säkerhetskopian kunde inte läsas.';

  @override
  String get backupFailed => 'Säkerhetskopieringen kunde inte slutföras.';

  @override
  String get backupNewerVersion =>
      'Den här säkerhetskopian skapades av en nyare version av appen.';

  @override
  String get backupChoiceTitle => 'Vad ska säkerhetskopian innehålla?';

  @override
  String backupWithPicturesOption(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilder',
      one: '1 bild',
    );
    return 'Med bilder ($_temp0): ungefär $size';
  }

  @override
  String backupWithoutPicturesOption(String size) {
    return 'Utan bilder: ungefär $size';
  }

  @override
  String backupPicturesTooBig(String size) {
    return 'Med bilder blir den ungefär $size, vilket är för stort för en fil. Spara utan bilder, eller dela böckerna en i taget.';
  }

  @override
  String get backupWithPicturesButton => 'Med bilder';

  @override
  String get backupWithoutPicturesButton => 'Utan bilder';

  @override
  String confirmRestorePictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Säkerhetskopian innehåller också $count bilder.',
      one: 'Säkerhetskopian innehåller också 1 bild.',
    );
    return '$_temp0';
  }

  @override
  String get fileStorageFull =>
      'Den här enheten har inte plats för bilderna. Ingenting ändrades.';

  @override
  String get storyPreferencesTitle => 'Berättelseval och trygghet';

  @override
  String storyPreferencesBody(String name) {
    return 'Välj vad som inspirerar ${name}s berättelser och vad AI ska undvika.';
  }

  @override
  String get editStoryPreferences => 'Redigera berättelseval';

  @override
  String get defaultStoryLanguage => 'Förvalt berättelsespråk';

  @override
  String defaultStoryLanguageValue(String language) {
    return 'Förvalt språk: $language';
  }

  @override
  String get favoriteThings => 'Favoritsaker';

  @override
  String get favoriteThingsHint => 'Till exempel: tåg, katter, stjärnor';

  @override
  String favoriteThingsValue(String value) {
    return 'Favoritsaker: $value';
  }

  @override
  String get recurringWorld => 'Återkommande värld';

  @override
  String get recurringWorldHint => 'Till exempel: Det gyllene molnriket';

  @override
  String recurringWorldValue(String value) {
    return 'Återkommande värld: $value';
  }

  @override
  String get safetyControls => 'Ämnen att undvika';

  @override
  String get safetyControlsHint =>
      'Undantagen skickas till framtida berättelser.';

  @override
  String safetyRulesValue(int count) {
    return 'Trygghetsundantag: $count';
  }

  @override
  String get avoidFrighteningContent => 'Skrämmande innehåll';

  @override
  String get avoidViolence => 'Våld eller skada';

  @override
  String get avoidBullying => 'Mobbning eller uteslutning';

  @override
  String get avoidGriefAndLoss => 'Sorg eller förlust';

  @override
  String get savePreferences => 'Spara inställningar';

  @override
  String storyPreferencesSaved(String name) {
    return 'Berättelseval sparades för $name';
  }

  @override
  String savedPreferencesInUse(String name, int count) {
    return 'Använder ${name}s sparade val och $count trygghetsundantag.';
  }

  @override
  String get reviewStoriesTitle => 'Förälders berättelsegranskning';

  @override
  String get reviewStoriesBody =>
      'Skapade utkast hålls utanför barnets bibliotek tills du har läst och godkänt dem.';

  @override
  String get reviewStoryTitle => 'Granska berättelsen';

  @override
  String get reviewStoryBody =>
      'Kontrollera önskemålet och varje sida innan berättelsen blir synlig i biblioteket.';

  @override
  String reviewDraftCount(int count) {
    return 'Granska utkast ($count)';
  }

  @override
  String get approveStory => 'Godkänn berättelse';

  @override
  String get storyApproved =>
      'Berättelsen godkändes och lades till i biblioteket';

  @override
  String get deleteDraft => 'Ta bort utkast';

  @override
  String get deleteDraftTitle => 'Ta bort utkastet?';

  @override
  String get deleteDraftBody =>
      'Det skapade utkastet tas bort permanent från enheten.';

  @override
  String reviewHero(String value) {
    return 'Hjälte: $value';
  }

  @override
  String reviewTheme(String value) {
    return 'Tema: $value';
  }

  @override
  String reviewMoral(String value) {
    return 'Lärdom: $value';
  }

  @override
  String reviewPageNumber(int number) {
    return 'Sida $number';
  }

  @override
  String get reviewEdit => 'Ändra orden';

  @override
  String get reviewTitleLabel => 'Titel';

  @override
  String get reviewLessonLabel => 'Lärdom för barnet';

  @override
  String get reviewLessonHelper =>
      'Visas för barnet efter sista sidan. Lämna tomt för att inte visa något.';

  @override
  String get reviewQuestionLabel => 'Fråga att prata om';

  @override
  String get readerLessonTitle => 'Det här lärde vi oss';

  @override
  String get readerLessonQuestion => 'Nu pratar vi';

  @override
  String get reviewSaveChanges => 'Spara ändringar';

  @override
  String get reviewDiscardChanges => 'Släng ändringar';

  @override
  String get reviewFieldRequired => 'Det här får inte vara tomt.';

  @override
  String get reviewChangesSaved => 'Ändringarna sparades';

  @override
  String get reviewPreview => 'Förhandsgranska';

  @override
  String get reviewPreviewBanner =>
      'Bara förhandsvisning. Det räknas inte som läsning.';

  @override
  String get reviewVersions => 'Tidigare versioner';

  @override
  String get reviewNoVersions => 'Inga tidigare versioner än.';

  @override
  String get reviewRestore => 'Återställ';

  @override
  String get reviewVersionRestored => 'Tidigare version återställd';

  @override
  String get reviewPictureMayNotFit =>
      'Bilden kanske inte passar orden längre.';

  @override
  String reviewPicturesMayNotFit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sidor kan behöva nya bilder.',
      one: 'En sida kan behöva en ny bild.',
    );
    return '$_temp0';
  }

  @override
  String get rewriteButton => 'Skriv om en sida';

  @override
  String get rewriteTitle => 'Skriv om en sida';

  @override
  String get rewriteChoosePage => 'Vilken sida ska skrivas om?';

  @override
  String rewriteEndingPage(int number) {
    return 'Sida $number, slutet';
  }

  @override
  String get rewriteShorter => 'Kortare';

  @override
  String get rewriteSimpler => 'Enklare';

  @override
  String get rewriteFunnier => 'Roligare';

  @override
  String get rewriteOwn => 'Mina egna ord';

  @override
  String get rewriteOwnLabel => 'Vad ska ändras?';

  @override
  String get rewriteGo => 'Skriv om sidan';

  @override
  String get rewriteOtherPage => 'Välj en annan sida';

  @override
  String get rewriteWorking => 'Sidan skrivs. Det kan ta en minut.';

  @override
  String get rewriteCurrent => 'Nu';

  @override
  String get rewriteNew => 'Ny';

  @override
  String get rewriteKeepNew => 'Behåll de nya orden';

  @override
  String get rewriteKeepCurrent => 'Behåll orden jag har';

  @override
  String get rewriteSaved =>
      'Sidan ändrades. Den tidigare versionen finns under Tidigare versioner.';

  @override
  String get rewriteQuota =>
      'Den gratis skrivgränsen är slut för tillfället. Inget ändrades. Försök igen senare.';

  @override
  String get rewriteFailed => 'Sidan kunde inte skrivas om. Inget ändrades.';

  @override
  String get rewriteStopped => 'Stoppad. Inget ändrades.';

  @override
  String get translateStoryAction => 'Två språk';

  @override
  String get translateIntro =>
      'Lägg till sagan på ett andra språk och skriv ut båda på samma sida. Du läser varje sida innan den kan skrivas ut.';

  @override
  String get translateLanguageLabel => 'Andra språk';

  @override
  String translateTitleLabel(String language) {
    return 'Titel på $language';
  }

  @override
  String translatePageLabel(int number, String language) {
    return 'Sida $number på $language';
  }

  @override
  String translateOriginal(String language) {
    return 'Original, $language';
  }

  @override
  String get translateAsk => 'Översätt åt mig';

  @override
  String get translateReplaceQuestion =>
      'Ersätta orden i rutorna med en ny översättning?';

  @override
  String get translateReplace => 'Ersätt';

  @override
  String get translateWorking => 'Boken översätts. Det kan ta en minut.';

  @override
  String get translateDraftNote =>
      'Detta är ett utkast. Läs varje sida och rätta orden innan du markerar den som granskad.';

  @override
  String translateMissingPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sidor är tomma. Fyll i dem före utskrift.',
      one: '1 sida är tom. Fyll i den före utskrift.',
    );
    return '$_temp0';
  }

  @override
  String get translateTitleMissing =>
      'Titeln är tom. Fyll i den före utskrift.';

  @override
  String get translateSave => 'Spara orden';

  @override
  String get translateSaved =>
      'Sparat. Den måste ändå granskas innan den kan skrivas ut.';

  @override
  String get translateUnsaved =>
      'Det finns ändringar som inte är sparade. Spara orden först.';

  @override
  String get translateReview =>
      'Jag har läst varje sida. Markera som granskad.';

  @override
  String get translateReviewedSaved =>
      'Markerad som granskad. Den kan nu skrivas ut.';

  @override
  String get translateReviewedState => 'Granskad. Den kan skrivas ut.';

  @override
  String get translateNeedsReview =>
      'Inte granskad. Den kan inte skrivas ut än.';

  @override
  String get translateOriginalChanged =>
      'Sagan ändrades efter granskningen. Läs den igen och granska den på nytt.';

  @override
  String get translateRemove => 'Ta bort den här översättningen';

  @override
  String get translateRemoveQuestion =>
      'Ta bort översättningen? Orden raderas.';

  @override
  String get translateQuota =>
      'Den gratis skrivgränsen är slut för tillfället. Inget ändrades. Försök igen senare.';

  @override
  String get translateFailed => 'Boken kunde inte översättas. Inget ändrades.';

  @override
  String get translateStopped => 'Stoppad. Inget ändrades.';

  @override
  String get pdfOptionsTwoLanguagesHeading => 'Två språk';

  @override
  String get pdfOptionsTwoLanguagesNote =>
      'En tvåspråkig bok skrivs ut på A4 med båda texterna under bilden.';

  @override
  String pdfOptionsOneLanguage(String language) {
    return 'Bara $language';
  }

  @override
  String pdfOptionsTwoLanguages(String first, String second) {
    return '$first och $second';
  }

  @override
  String reviewVersionSaved(String when) {
    return 'Sparad $when';
  }

  @override
  String get noDrafts => 'Inga berättelser väntar på granskning.';

  @override
  String get moreStoryActions => 'Fler åtgärder för berättelsen';

  @override
  String storyPageCount(int count) {
    return '$count sidor';
  }

  @override
  String get addFavorite => 'Lägg till som favorit';

  @override
  String get removeFavorite => 'Ta bort från favoriter';

  @override
  String get manageCollections => 'Hantera samlingar';

  @override
  String seriesBookLabel(int number) {
    return 'Bok $number';
  }

  @override
  String get continueStory => 'Fortsätt sagan';

  @override
  String get moreOfThisStory => 'Mer av den här sagan';

  @override
  String moreOfThisStoryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count böcker i den här sagan',
      one: '1 bok i den här sagan',
    );
    return '$_temp0';
  }

  @override
  String seriesContinuityTitle(int number, String title) {
    return 'Bok $number efter ”$title”';
  }

  @override
  String get seriesContinuityIntro =>
      'De här delarna av den tidigare boken berättas för skribenten. Stäng av eller ändra det du inte vill ha med.';

  @override
  String get seriesPeopleHeading => 'Vem som kommer tillbaka';

  @override
  String get seriesPlacesHeading => 'Var det händer';

  @override
  String get seriesEventsHeading => 'Vad som hände förut';

  @override
  String get seriesEventField => 'Något som hände';

  @override
  String collectionsHint(int max) {
    return 'Ange upp till $max samlingsnamn, åtskilda med kommatecken eller nya rader.';
  }

  @override
  String get collectionNames => 'Samlingsnamn';

  @override
  String get collectionNamesHint => 'God natt, Rymdäventyr';

  @override
  String get saveCollections => 'Spara samlingar';

  @override
  String tooManyCollections(int max) {
    return 'Använd högst $max samlingar.';
  }

  @override
  String collectionNameTooLong(int max) {
    return 'Varje samlingsnamn får vara högst $max tecken.';
  }

  @override
  String get showLess => 'Visa färre';

  @override
  String allStoriesCount(int count) {
    return 'Alla $count';
  }

  @override
  String get favoriteStories => 'Favoriter';

  @override
  String get notReadStories => 'Inte lästa än';

  @override
  String get finishedStories => 'Utlästa';

  @override
  String get noStoriesInFilter => 'Inga berättelser matchar filtret ännu.';

  @override
  String get noStoriesMatchSearch => 'Ingen titel på hyllan matchar sökningen.';

  @override
  String get generationCenterTitle => 'Lokalt skapandecenter';

  @override
  String get generationCenterBody =>
      'Se vad som fungerar offline nu och försök säkert igen med önskemål som sparats före skapandet.';

  @override
  String get openGenerationCenter => 'Öppna skapandecentret';

  @override
  String get generationQueueTitle => 'Sparad skapandekö';

  @override
  String get generationQueueEmpty =>
      'Inga berättelseönskemål väntar eller har misslyckats.';

  @override
  String get demoGeneratorStatus => 'Offline-demogenerator';

  @override
  String get readyOffline => 'Redo offline';

  @override
  String get ollamaStatus => 'Ollama-berättelsemodell';

  @override
  String get comfyUiStatus => 'ComfyUI-illustrationer';

  @override
  String get notConnectedYet => 'Inte ansluten ännu';

  @override
  String get pcRequirementStatus =>
      'Demon fungerar när datorn är avstängd. Lokala AI-berättelser kräver att datorn, dess brygga och dess modell är igång; sparade böcker öppnas alltid offline.';

  @override
  String get generationQueued => 'I kö och sparad';

  @override
  String get generationRunning => 'Skapas nu';

  @override
  String get generationFailed =>
      'Försöket misslyckades — säkert att försöka igen';

  @override
  String get retryGeneration => 'Försök skapa igen';

  @override
  String get cancelGenerationTitle => 'Ta bort önskemålet?';

  @override
  String get cancelGenerationBody =>
      'Det väntande önskemålet tas bort. Redan sparade berättelser påverkas inte.';

  @override
  String get removeFromQueue => 'Ta bort från kön';

  @override
  String get exportPdf => 'Spara PDF';

  @override
  String get exportPdfDialogTitle => 'Spara berättelsen som PDF';

  @override
  String get exportingPdf => 'Skapar PDF…';

  @override
  String get pdfSaved => 'PDF-filen sparades';

  @override
  String get pdfSaveCancelled => 'Sparandet av PDF avbröts';

  @override
  String get pdfExportFailed => 'Det gick inte att spara PDF-filen';

  @override
  String get exportPdfOptionsTitle => 'PDF-alternativ';

  @override
  String includePhotoOnCover(String name) {
    return 'Ta med ${name}s foto på omslaget';
  }

  @override
  String get exportPdfPhotoNotice =>
      'En sparad PDF är inte krypterad och lämnar appen.';

  @override
  String get pdfPreviewTitle => 'Titta på boken';

  @override
  String pdfPreviewMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sidor saknar bild',
      one: '1 sida saknar bild',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingPages(String pages) {
    return 'Sidor: $pages';
  }

  @override
  String get pdfPreviewTextOnlyNote =>
      'Du kan spara boken ändå; de sidorna får ingen bild.';

  @override
  String get pdfPreviewSaveTextOnly => 'Spara ändå';

  @override
  String get pdfPreviewUnavailable =>
      'Förhandsvisningen kunde inte visas, men PDF-filen är redo att sparas.';

  @override
  String pdfForHero(String name) {
    return 'till $name';
  }

  @override
  String pdfBelongsTo(String name) {
    return 'Den här boken tillhör $name';
  }

  @override
  String pdfMadeOn(String date) {
    return 'Skapad $date';
  }

  @override
  String pdfPageBadge(int number, int total) {
    return 'Sida $number av $total';
  }

  @override
  String get pdfMoralHeading => 'Berättelsens hjärta';

  @override
  String get pdfTheEnd => 'Slut';

  @override
  String get pdfColoringBook => 'Målarbok';

  @override
  String get pdfColoringDrawHere => 'Rita din egen bild här!';

  @override
  String get coloringBookTooltip => 'Gör en målarbok';

  @override
  String get coloringBookDialogTitle => 'Målarbok';

  @override
  String get coloringBookExplain =>
      'Varje bild blir svarta linjer på vitt papper, redo för färgkritor.';

  @override
  String get coloringBookCaptions => 'Skriv ut sagans ord under varje bild';

  @override
  String get coloringBookMake => 'Gör den';

  @override
  String coloringBookWorking(int done, int total) {
    return 'Ritar sida $done av $total…';
  }

  @override
  String get coloringBookFailed => 'Kunde inte göra målarboken';

  @override
  String get pdfVolumeContents => 'Innehåll';

  @override
  String pdfVolumeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sagor',
      one: '1 saga',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingInBook(String title, String pages) {
    return '$title: sidor $pages';
  }

  @override
  String get familyBookAction => 'Gör en familjebok';

  @override
  String get familyBookDialogTitle => 'Familjebok';

  @override
  String get familyBookExplain =>
      'Samla godkända böcker från alla barn i en PDF att skriva ut eller spara.';

  @override
  String get familyBookChosenHeading => 'I boken, i ordning';

  @override
  String get familyBookAvailableHeading => 'Godkända böcker att lägga till';

  @override
  String get familyBookNoBooks =>
      'Det finns inga godkända böcker än. Utkast tas aldrig med.';

  @override
  String familyBookChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count böcker valda',
      one: '1 bok vald',
      zero: 'Välj minst en bok',
    );
    return '$_temp0';
  }

  @override
  String get familyBookTitleLabel => 'Familjebokens titel';

  @override
  String get familyBookDefaultTitle => 'Vår familjebok';

  @override
  String get familyBookDedicationLabel => 'Dedikation (valfritt)';

  @override
  String get familyBookPhotos =>
      'Skriv ut varje barns foto på sagans första sida';

  @override
  String familyBookLimit(int max) {
    return 'En familjebok rymmer upp till $max böcker, så att filen går att hantera på den här enheten.';
  }

  @override
  String familyBookTooLong(int max) {
    return 'Tillsammans är böckerna för långa. En familjebok rymmer upp till $max sagosidor.';
  }

  @override
  String get familyBookMoveUp => 'Flytta upp';

  @override
  String get familyBookMoveDown => 'Flytta ner';

  @override
  String get familyBookRemove => 'Ta bort ur boken';

  @override
  String get familyBookAdd => 'Lägg till i boken';

  @override
  String get familyBookMake => 'Gör boken';

  @override
  String familyBookWorking(int current, int total) {
    return 'Lägger till bok $current av $total…';
  }

  @override
  String get familyBookFailed => 'Kunde inte göra familjeboken';

  @override
  String get familyBookTooBig =>
      'Den färdiga boken skulle bli för lång. Välj färre böcker.';

  @override
  String get pdfQuestionsHeading => 'Låt oss prata om sagan';

  @override
  String get pdfQuestionFavourite => 'Vilken del av sagan tyckte du bäst om?';

  @override
  String get pdfQuestionKind =>
      'Vem var snäll eller modig i sagan, och vad gjorde hen?';

  @override
  String pdfQuestionFeeling(String name) {
    return 'Hur tror du att $name kände sig på slutet?';
  }

  @override
  String get pdfQuestionYou => 'Vad hade du gjort i sagan?';

  @override
  String get pdfActivityHeading => 'Min sagosida';

  @override
  String get pdfActivityDraw => 'Rita din favoritdel';

  @override
  String get pdfActivityWord => 'Mitt favoritord i sagan';

  @override
  String get pdfActivityRemember => 'En sak jag kommer att minnas';

  @override
  String get pdfCertificateHeading => 'Läsdiplom';

  @override
  String pdfCertificateBody(String title) {
    return 'har läst \"$title\" från första sidan till sista. Bra jobbat!';
  }

  @override
  String get pdfCertificateDate => 'Datum';

  @override
  String get pdfCertificateSigned => 'Underskrift';

  @override
  String get pdfOptionsCoverHeading => 'Omslag';

  @override
  String pdfOptionsShowHeroOnCover(String name) {
    return 'Skriv \"till $name\" på omslaget';
  }

  @override
  String get pdfOptionsDedicationLabel =>
      'Ett meddelande till dedikationssidan';

  @override
  String get pdfOptionsDedicationHint => 'Till exempel: Med kärlek, farmor';

  @override
  String get pdfOptionsShowDate => 'Visa datumet';

  @override
  String get pdfOptionsPagesHeading => 'Extra sidor';

  @override
  String get pdfOptionsQuestions => 'Frågor att prata om';

  @override
  String get pdfOptionsActivity => 'Aktivitetssida';

  @override
  String get pdfOptionsCertificate => 'Läsdiplom';

  @override
  String get pdfOptionsOnlyThisBook =>
      'Valen gäller bara den här PDF-filen. Sagan ändras inte.';

  @override
  String get pdfOptionsLayoutHeading => 'Sidlayout';

  @override
  String get pdfLayoutClassic => 'Klassisk';

  @override
  String get pdfLayoutFullArt => 'Helbild';

  @override
  String get pdfLayoutSpread => 'Liggande uppslag';

  @override
  String get pdfLayoutBedtime => 'Läggdags';

  @override
  String get pdfLayoutLowInk => 'Lite bläck';

  @override
  String get pdfOptionsMoreHeading => 'Fler utskriftsval';

  @override
  String get pdfOptionsPaperHeading => 'Papper';

  @override
  String get pdfPaperA4 => 'A4';

  @override
  String get pdfPaperA5 => 'A5';

  @override
  String get pdfPaperSquare => 'Kvadrat';

  @override
  String get pdfOptionsTextSizeHeading => 'Textstorlek';

  @override
  String get pdfTextSizeSmall => 'Liten';

  @override
  String get pdfTextSizeMedium => 'Mellan';

  @override
  String get pdfTextSizeLarge => 'Stor';

  @override
  String get pdfOptionsBooklet => 'Vikt häfte';

  @override
  String get pdfOptionsBookletHint =>
      'Så skriver du ut ett häfte: skriv ut på båda sidor, vänd på kortsidan och vik på mitten. Två sidor delar ark, så A5-sidor kräver A4-papper.';

  @override
  String get pdfOptionsBookletNotWithSpread =>
      'Finns inte med liggande uppslag.';

  @override
  String get pdfOptionsFileHeading => 'Fil';

  @override
  String get pdfFileBest => 'Bäst för utskrift';

  @override
  String get pdfFileSmaller => 'Mindre fil';

  @override
  String get narrationSettings => 'Berättarinställningar';

  @override
  String get narrationSpeed => 'Läshastighet';

  @override
  String get slowSpeed => 'Långsam';

  @override
  String get normalSpeed => 'Normal';

  @override
  String get fastSpeed => 'Snabb';

  @override
  String get narrationScope => 'Läs upp';

  @override
  String get currentPage => 'Aktuell sida';

  @override
  String get remainingStory => 'Från den här sidan till slutet';

  @override
  String get applyNarrationSettings => 'Tillämpa';

  @override
  String get sleepTimer => 'Insomningstimer';

  @override
  String get sleepTimerOff => 'Av';

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String sleepTimerRemaining(int minutes) {
    return 'Berättarrösten slutar om cirka $minutes min.';
  }

  @override
  String get readTogetherTitle => 'Läs tillsammans';

  @override
  String get takeTurnsLabel => 'Turas om';

  @override
  String get takeTurnsHint => 'Rösten läser en sida och sedan läser du nästa.';

  @override
  String get autoTurnLabel => 'Bläddra av sig själv';

  @override
  String get autoTurnHint =>
      'När en sida har lästs upp bläddrar boken till nästa sida.';

  @override
  String get ambienceTitle => 'Tyst bakgrundsljud';

  @override
  String get ambienceOff => 'Av';

  @override
  String get ambienceRain => 'Regn';

  @override
  String get ambienceWaves => 'Vågor';

  @override
  String get ambienceSoft => 'Mjuk musik';

  @override
  String get yourTurnTitle => 'Din tur';

  @override
  String get yourTurnGoOn => 'Fortsätt';

  @override
  String get yourTurnAnnouncement =>
      'Din tur att läsa den här sidan. Tryck på Fortsätt när du är klar.';

  @override
  String get kingdomStyleTitle => 'Min stil';

  @override
  String kingdomStyleBody(String name) {
    return 'Välj tema och favoritsymbol för $name. Temat ändrar hela appen, och utlästa berättelser vinner nya teman.';
  }

  @override
  String kingdomStyleSaved(String name) {
    return 'Kungarikets stil sparad för $name';
  }

  @override
  String get kingdomCastle => 'Slott';

  @override
  String get castleClassicTowers => 'Klassiska torn';

  @override
  String get castleRoundDomes => 'Runda kupoler';

  @override
  String get castleCrystalSpires => 'Kristallspiror';

  @override
  String get castleForestTreehouse => 'Trädkoja i skogen';

  @override
  String get kingdomAvatarFrame => 'Fotoram';

  @override
  String get avatarFrameNone => 'Enkel cirkel';

  @override
  String get avatarFrameStars => 'Stjärnor';

  @override
  String get avatarFrameHearts => 'Hjärtan';

  @override
  String get avatarFrameLaurel => 'Lagerkrans';

  @override
  String get kingdomBackdrop => 'Tema';

  @override
  String get backdropNightSky => 'Natthimmel';

  @override
  String get backdropMeadow => 'Äng';

  @override
  String get backdropOcean => 'Hav';

  @override
  String get backdropSunset => 'Solnedgång';

  @override
  String get backdropCandy => 'Godis';

  @override
  String get backdropDesert => 'Öken';

  @override
  String get backdropSnow => 'Snö';

  @override
  String get backdropJungle => 'Dinodjungel';

  @override
  String get backdropVolcano => 'Vulkan';

  @override
  String get backdropSpace => 'Rymden';

  @override
  String get backdropCastle => 'Kungaslott';

  @override
  String get backdropRainbow => 'Regnbåge';

  @override
  String themeStoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count berättelser till',
      one: '1 berättelse till',
    );
    return '$_temp0';
  }

  @override
  String themeLocked(String stories, String theme) {
    return 'Läs $stories för att vinna $theme';
  }

  @override
  String themeWon(String theme) {
    return 'Nytt tema vunnet: $theme';
  }

  @override
  String get kingdomSymbol => 'Favoritsymbol';

  @override
  String get symbolStar => 'Stjärna';

  @override
  String get symbolRocket => 'Raket';

  @override
  String get symbolCrown => 'Krona';

  @override
  String get symbolButterfly => 'Fjäril';

  @override
  String get symbolDragon => 'Drake';

  @override
  String get symbolFlower => 'Blomma';

  @override
  String get symbolFootball => 'Fotboll';

  @override
  String get symbolMusic => 'Musik';

  @override
  String get symbolBook => 'Bok';

  @override
  String get symbolPaw => 'Tass';

  @override
  String get symbolRainbow => 'Regnbåge';

  @override
  String get symbolSparkles => 'Gnistror';

  @override
  String get readingComfortTitle => 'Läskomfort';

  @override
  String readingComfortBody(String name) {
    return 'Välj hur berättelsesidorna ser ut när $name läser.';
  }

  @override
  String get readerTextSize => 'Textstorlek';

  @override
  String get textSizeSmall => 'Liten';

  @override
  String get textSizeMedium => 'Mellan';

  @override
  String get textSizeLarge => 'Stor';

  @override
  String get textSizeExtraLarge => 'Extra stor';

  @override
  String get easyReadingFont => 'Lättläst typsnitt';

  @override
  String get easyReadingFontHint =>
      'Använder bokstavsformer gjorda för lästräning i berättelser på engelska, svenska och somaliska. Arabiska berättelser behåller sina vanliga bokstäver.';

  @override
  String readingComfortSaved(String name) {
    return 'Läskomforten sparades för $name';
  }

  @override
  String get bedtimeMode => 'Godnattläge';

  @override
  String get turnOffBedtimeMode => 'Stäng av godnattläget';

  @override
  String get hideReaderControls => 'Dölj knapparna';

  @override
  String get showReaderControls => 'Visa knapparna';

  @override
  String get zoomPicture => 'Förstora bilden';

  @override
  String get choosePage => 'Välj sida';

  @override
  String bedtimeSleepTimerApplied(int minutes) {
    return 'Godnattläget satte en sovtimer på $minutes min.';
  }

  @override
  String get readingBadgesTitle => 'Läsmärken';

  @override
  String readingBadgesBody(String name) {
    return 'Märken som $name får genom att läsa ut berättelser. Inga serier och inga dagliga mål.';
  }

  @override
  String storiesFinished(int count) {
    return 'Utlästa berättelser: $count';
  }

  @override
  String get badgeFirstStory => 'Första berättelsen';

  @override
  String get badgeFiveStories => 'Fem berättelser';

  @override
  String get badgeTenStories => 'Tio berättelser';

  @override
  String get badgeTwentyFiveStories => 'Tjugofem berättelser';

  @override
  String badgeEarned(String badge) {
    return 'Nytt märke: $badge';
  }

  @override
  String nextBadgeProgress(int count, String badge) {
    return '$count kvar till $badge.';
  }

  @override
  String get allBadgesEarned => 'Alla märken tagna. Fantastisk läsning!';

  @override
  String get sceneryTitle => 'Landskap';

  @override
  String get sceneryNone => 'Inget landskap';

  @override
  String get sceneryHills => 'Dinosauriedalen';

  @override
  String get sceneryClouds => 'Molnslottet';

  @override
  String get sceneryLanterns => 'Lyktträdgården';

  @override
  String get sceneryAurora => 'Rakethimlen';

  @override
  String sceneryNext(String scenery) {
    return 'Nästa att vinna: $scenery';
  }

  @override
  String sceneryLocked(String scenery) {
    return '$scenery, inte vunnet än';
  }

  @override
  String get storyFinishedTitle => 'Berättelsen är slut!';

  @override
  String sceneryWon(String scenery) {
    return 'Nytt landskap vunnet: $scenery';
  }

  @override
  String storiesToNextTrophy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sagor kvar till nästa trofé!',
      one: 'Bara en saga kvar till nästa trofé!',
    );
    return '$_temp0';
  }

  @override
  String get shareStoryFile => 'Spara berättelsefil';

  @override
  String get storyFileNotice =>
      'Berättelsefilen krypteras med det här lösenordet. Bokens bilder följer med, men barnets foto och hjältebild gör det aldrig.';

  @override
  String get createStoryPasswordTitle =>
      'Skapa ett lösenord för berättelsefilen';

  @override
  String get enterStoryPasswordTitle => 'Ange lösenordet för berättelsefilen';

  @override
  String get storyFilePassword => 'Lösenord för berättelsefil';

  @override
  String get confirmStoryFilePassword =>
      'Bekräfta lösenordet för berättelsefilen';

  @override
  String get storyFilePasswordMismatch =>
      'Lösenorden för berättelsefilen matchar inte.';

  @override
  String get saveStoryFileDialogTitle =>
      'Spara krypterad Iam - hero-berättelse';

  @override
  String get storyFileSaved => 'Den krypterade berättelsefilen sparades';

  @override
  String get storyFileSaveCancelled => 'Sparandet av berättelsefilen avbröts';

  @override
  String get importStoryFile => 'Importera berättelsefil';

  @override
  String get importStoryTitle => 'Importera den här berättelsen?';

  @override
  String importStoryPages(int count) {
    return 'Sidor: $count';
  }

  @override
  String importStoryHero(String name) {
    return 'Hjälte i filen: $name';
  }

  @override
  String get importStoryChooseProfile => 'Lägg berättelsen hos';

  @override
  String get importStoryAction => 'Importera berättelse';

  @override
  String storyImported(String title) {
    return 'Berättelsen importerades: $title';
  }

  @override
  String get storyAlreadyOnDevice =>
      'Den här berättelsen finns redan på enheten.';

  @override
  String get importStoryNeedsProfile =>
      'Lägg till en hjälteprofil innan du importerar en berättelse.';

  @override
  String get storyFileWrongPassword =>
      'Lösenordet är fel eller berättelsefilen har ändrats.';

  @override
  String get storyFileInvalid =>
      'Det här är inte en berättelsefil som stöds av Iam - hero.';

  @override
  String get storyFileTooLarge =>
      'Berättelsefilen är för stor för att öppnas säkert.';

  @override
  String get storyFileReadFailed =>
      'Den valda berättelsefilen kunde inte läsas.';

  @override
  String get storyFileFailed =>
      'Åtgärden med berättelsefilen kunde inte slutföras.';

  @override
  String get storyFileNewerVersion =>
      'Den här berättelsefilen skapades av en nyare version av appen.';

  @override
  String get aiConnectionTitle => 'AI-anslutning';

  @override
  String get aiConnectionBody =>
      'Välj om nya berättelser kommer från exempelgeneratorn offline eller från AI:n som körs på familjens egen dator.';

  @override
  String get aiConnectionParentNotice =>
      'De här kontrollerna är bara för föräldrar. Barn ser aldrig datorns adress eller kopplingen.';

  @override
  String get storyGeneratorMode => 'Berättelsegenerator';

  @override
  String get demoGeneratorMode => 'Demo · exempel offline';

  @override
  String get localAiGeneratorMode => 'Lokal AI på datorn';

  @override
  String get storyGeneratorModeSaved => 'Berättelsegeneratorn uppdaterad';

  @override
  String get bridgeAddress => 'Datorns bryggadress';

  @override
  String get bridgeAddressHint => 'http://127.0.0.1:8765';

  @override
  String get bridgeAddressInvalid =>
      'Ange en fullständig adress, till exempel http://192.168.1.20:8765.';

  @override
  String get saveBridgeAddress => 'Spara adress';

  @override
  String get bridgeAddressSaved => 'Bryggadressen sparad';

  @override
  String get testBridgeConnection => 'Testa anslutningen';

  @override
  String bridgeReachable(String version) {
    return 'Datorns brygga svarade. Version $version.';
  }

  @override
  String get bridgeStatusReady => 'Klar';

  @override
  String get bridgeStatusUnavailable => 'Inte tillgänglig';

  @override
  String get bridgeLibraryStatus => 'Berättelsebibliotek på datorn';

  @override
  String get pairWithPc => 'Koppla till datorn';

  @override
  String get pairDeviceTitle => 'Koppla den här enheten';

  @override
  String get pairDeviceBody =>
      'Titta på datorskärmen: den visar en sexsiffrig kod i två minuter. Skriv koden här tillsammans med ett namn på den här enheten.';

  @override
  String get pairingCode => 'Sexsiffrig kod från datorn';

  @override
  String get pairingCodeInvalid => 'Ange de sex siffrorna som visas på datorn.';

  @override
  String get pairedDeviceNameLabel => 'Namn på den här enheten';

  @override
  String get pairedDeviceNameHint => 'Familjens surfplatta';

  @override
  String pairedDeviceNameInvalid(int max) {
    return 'Ange ett namn på högst $max tecken.';
  }

  @override
  String get confirmPairing => 'Koppla enheten';

  @override
  String get devicePaired => 'Enheten är kopplad till datorn';

  @override
  String devicePairedAs(String name) {
    return 'Kopplad till datorn som $name';
  }

  @override
  String get deviceNotPaired =>
      'Den här enheten är inte kopplad till datorn ännu.';

  @override
  String get forgetPairedDevice => 'Glöm den här enheten';

  @override
  String get forgetPairedDeviceTitle => 'Glömma kopplingen?';

  @override
  String get forgetPairedDeviceBody =>
      'Enheten slutar använda datorn tills den kopplas igen. Ta bort den på datorn också om den inte ska stå kvar i listan där.';

  @override
  String get pairedDeviceForgotten =>
      'Kopplingen borttagen från den här enheten';

  @override
  String get pairedDevicesTitle => 'Enheter kopplade till datorn';

  @override
  String get pairedDevicesBody =>
      'Allt som står här når datorn. Tar du bort en enhet måste den kopplas igen.';

  @override
  String get pairedDevicesEmpty => 'Datorn listar inga kopplade enheter.';

  @override
  String pairedDeviceThisDevice(String name) {
    return '$name · den här enheten';
  }

  @override
  String pairedDeviceSince(String date) {
    return 'Kopplad $date';
  }

  @override
  String pairedDeviceLastSeen(String date) {
    return 'Senast sedd $date';
  }

  @override
  String get pairedDeviceNeverSeen => 'Inte använd sedan kopplingen';

  @override
  String get removePairedDevice => 'Ta bort';

  @override
  String removePairedDeviceTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get removePairedDeviceBody =>
      'Enheten förlorar åtkomsten till datorn direkt. Den kan kopplas igen med en ny kod.';

  @override
  String pairedDeviceRemoved(String name) {
    return '$name når inte datorn längre';
  }

  @override
  String get openAiConnectionSettings => 'Öppna AI-anslutningen';

  @override
  String get localAiModeNotice =>
      'Berättelserna skrivs av AI:n på familjens dator. Datorn, dess brygga och dess modell måste vara igång.';

  @override
  String get localAiSubmitting => 'Skickar förfrågan till datorn…';

  @override
  String get localAiQueued => 'Väntar på att datorn ska börja.';

  @override
  String localAiQueuedPosition(int position) {
    return 'Väntar på datorn · plats $position i kön.';
  }

  @override
  String get localAiWriting => 'Datorn skriver berättelsen…';

  @override
  String get localAiChecking => 'Kontrollerar de färdiga sidorna…';

  @override
  String get bridgeUnreachable =>
      'Datorn svarade inte. Kontrollera att bryggan körs och att adressen stämmer.';

  @override
  String get bridgeBlockedByBrowser =>
      'Webbläsaren lät inte den här sidan kontakta datorn. På datorn själv, eller på en enhet som kör Tailscale, öppna webbläsarens webbplatsinställningar för sidan, sätt \"Åtkomst till lokalt nätverk\" till Tillåt och ladda om. Om det fortfarande inte fungerar, kontrollera att bryggan körs och att adressen stämmer.';

  @override
  String get bridgeTimedOut => 'Datorn tog för lång tid på sig att svara.';

  @override
  String get bridgeNotPaired =>
      'Koppla den här enheten till datorn innan du skapar en berättelse där.';

  @override
  String get bridgeUnauthorized =>
      'Datorn nekade den här enheten. Koppla den igen.';

  @override
  String get bridgeRateLimited =>
      'För många kopplingsförsök. Vänta en minut och försök igen.';

  @override
  String get bridgePairingNotFound =>
      'Den kopplingen väntar inte längre. Starta en ny.';

  @override
  String get bridgePairingExpired => 'Koden har gått ut. Be datorn om en ny.';

  @override
  String get bridgeInvalidPairingCode =>
      'Koden stämmer inte. Fem fel koder avbryter kopplingen.';

  @override
  String get bridgeInvalidRequest =>
      'Datorn nekade den här berättelseförfrågan.';

  @override
  String get bridgeDeviceNotFound =>
      'Datorn känner inte längre till den enheten.';

  @override
  String get bridgeCannotRemoveThisDevice =>
      'Använd ”Glöm den här enheten” för att koppla bort den här enheten.';

  @override
  String get bridgeJobNotFound =>
      'Datorn känner inte längre till den här förfrågan.';

  @override
  String get bridgeGenerationFailed =>
      'Datorn kunde inte slutföra berättelsen. Ingenting sparades.';

  @override
  String get bridgeGenerationCancelled =>
      'Berättelsen avbröts. Ingenting sparades.';

  @override
  String get bridgeInvalidResponse =>
      'Datorn svarade med något appen inte kan läsa.';

  @override
  String get bridgeProblem => 'Datorns brygga rapporterade ett problem.';

  @override
  String get bridgeStoryNotFound =>
      'Datorn har inte längre den här berättelsen.';

  @override
  String get librarySyncTitle => 'Berättelser offline';

  @override
  String get librarySyncBody =>
      'Hämta familjens berättelser från datorn till den här enheten så att de kan läsas när datorn är avstängd.';

  @override
  String get syncNow => 'Synka nu';

  @override
  String get librarySyncRunning => 'Synkar med datorn…';

  @override
  String get librarySyncNever =>
      'Den här enheten har inte synkat med datorn än.';

  @override
  String librarySyncLastRun(String moment) {
    return 'Senaste synk: $moment';
  }

  @override
  String librarySyncResult(int added, int updated, int removed) {
    return '$added nya · $updated uppdaterade · $removed borttagna';
  }

  @override
  String get librarySyncUpToDate => 'Den här enheten stämmer redan med datorn.';

  @override
  String get librarySyncPendingProfilesTitle => 'Väntar på en hjälteprofil';

  @override
  String librarySyncPendingProfile(int count, String name) {
    return '$count berättelser för $name stannar på datorn: den här enheten har ingen profil för det barnet.';
  }

  @override
  String get librarySyncPendingProfilesBody =>
      'Ett barns profil hör till enheten den skapades på. Återställ den enhetens säkerhetskopia här, eller skapa berättelser för barnet från den här enheten, så synkas deras berättelser också.';

  @override
  String get removedStoriesTitle =>
      'Berättelser borttagna från den här enheten';

  @override
  String removedStoriesBody(int count) {
    return '$count berättelser togs bort bara från den här enheten. De finns kvar på datorn, och synken lämnar dem i fred tills du ber om dem.';
  }

  @override
  String get redownloadRemovedStories => 'Hämta dem igen';

  @override
  String get redownloadRemovedStoriesDone =>
      'Nästa synk hämtar tillbaka de berättelserna';

  @override
  String get deleteBridgeStoryTitle => 'Var ska berättelsen tas bort?';

  @override
  String get deleteBridgeStoryBody =>
      'Den här berättelsen finns också i biblioteket på familjens dator, så det finns två olika saker du kan göra.';

  @override
  String get removeStoryFromDevice => 'Ta bort från den här enheten';

  @override
  String get removeStoryFromDeviceDetail =>
      'Tar bort kopian här. Berättelsen stannar på datorn, och den här enheten hämtar den inte igen förrän du ber om det.';

  @override
  String get deleteStoryEverywhere => 'Ta bort överallt';

  @override
  String get deleteStoryEverywhereDetail =>
      'Tar bort berättelsen på datorn och på alla familjens enheter. Det går inte att ångra, och datorn måste vara nåbar.';

  @override
  String get storyRemovedFromDevice =>
      'Berättelsen borttagen från den här enheten';

  @override
  String get storyDeletedEverywhere =>
      'Berättelsen borttagen på datorn och på alla enheter';

  @override
  String get storyAlreadyDeletedEverywhere =>
      'Den berättelsen var redan borttagen för hela familjen';

  @override
  String get close => 'Stäng';

  @override
  String get illustrateStory => 'Skapa bilder till berättelsen';

  @override
  String get illustrateStoryTitle => 'Skapa bilder till den här berättelsen?';

  @override
  String get illustrateStoryBody =>
      'Familjens dator ritar en bild till varje sida. Det tar några minuter per sida, så låt datorn vara igång tills den är klar. Du kan avbryta när som helst, och bilderna som redan är klara sparas.';

  @override
  String get startIllustrating => 'Skapa bilderna';

  @override
  String get stopIllustrating => 'Avbryt';

  @override
  String get illustrationsSendingPhoto => 'Skickar hjältens foto till datorn…';

  @override
  String get illustrationsSubmitting => 'Ber datorn börja rita…';

  @override
  String get illustrationsDrawingAny => 'Datorn ritar bilderna…';

  @override
  String illustrationsDrawing(int done, int total) {
    return 'Ritar bild $done av $total…';
  }

  @override
  String get illustrationsDownloading =>
      'Hämtar de färdiga bilderna till den här enheten…';

  @override
  String illustrationsReady(int count) {
    return '$count bilder är klara.';
  }

  @override
  String illustrationsPartlyReady(int done, int total) {
    return '$done av $total bilder är klara. Datorn kunde inte rita resten.';
  }

  @override
  String get illustrationsNoneDrawn => 'Datorn kunde inte rita några bilder.';

  @override
  String get illustrationsAlreadyDone => 'Varje sida har redan sin bild.';

  @override
  String get illustrationsStopped =>
      'Ritandet avbröts. Bilderna som blev klara sparas.';

  @override
  String illustrationsNotFetched(int count) {
    return '$count bilder kunde inte hämtas till den här enheten.';
  }

  @override
  String get referencePhotoSkipped =>
      'Hjältens foto kunde inte användas, så ansiktena i bilderna är inte deras egna.';

  @override
  String librarySyncPictures(int count) {
    return '$count nya bilder';
  }

  @override
  String get bridgeProfileNotFound =>
      'Datorn känner inte till det här barnet än.';

  @override
  String get bridgePhotoTooLarge => 'Fotot är för stort för datorn.';

  @override
  String get bridgeUnsupportedImage =>
      'Datorn kan bara använda ett foto i JPEG eller PNG.';

  @override
  String get bridgeIllustrationNotFound => 'Datorn har inte längre den bilden.';

  @override
  String get bridgeIllustrationNotReady => 'Den bilden är inte gjord än.';

  @override
  String get heroSheetTitle => 'Så ritas hjälten';

  @override
  String get heroSheetIntro =>
      'Datorn läser barnets foto en gång och ritar sedan samma hjälte i varje saga. Du bestämmer vad hjälten alltid har på sig och bär med sig.';

  @override
  String get heroSheetReadFromPhoto => 'Läst från fotot';

  @override
  String get heroSheetHair => 'Hår';

  @override
  String get heroSheetSkinTone => 'Hudton';

  @override
  String get heroSheetEyeColor => 'Ögon';

  @override
  String get heroSheetNotReadYet => 'Datorn har inte läst det här fotot än.';

  @override
  String get heroSheetOutfit => 'Har alltid på sig';

  @override
  String get heroSheetProp => 'Bär alltid med sig';

  @override
  String get heroSheetWardrobeHelper =>
      'En kort fras på engelska, eftersom ritmodellen läser engelska.';

  @override
  String get heroSheetReadAgain => 'Läs fotot en gång till';

  @override
  String get heroSheetRereadDone => 'Datorn läste fotot en gång till.';

  @override
  String get heroSheetRereadPending =>
      'Datorn är upptagen. Den läser fotot en gång till om en stund.';

  @override
  String get heroSheetRereadFailed =>
      'Datorn kunde inte läsa fotot en gång till.';

  @override
  String get heroSheetSaveFailed =>
      'Det hjälten har på sig kunde inte sparas på datorn.';

  @override
  String get heroSheetUnavailable =>
      'Datorn svarade inte, så hjältens utseende visas inte.';

  @override
  String get settingsSubtitle =>
      'Allt en förälder bestämmer för den här enheten.';

  @override
  String get settingsFamilyTitle => 'Familj';

  @override
  String get settingsFamilyBody =>
      'Hjältarna på den här enheten och språket appen talar.';

  @override
  String get familyPeopleTitle => 'Personer i sagor';

  @override
  String familyPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer',
      one: '1 person',
      zero: 'Ingen sparad än',
    );
    return '$_temp0';
  }

  @override
  String get familyPeopleBody =>
      'Mamma, pappa, systrar, bröder, mor- och farföräldrar och vänner som kan vara med i en saga. Fotona stannar på den här enheten.';

  @override
  String get familyPeopleEmptyTitle => 'Ingen sparad än';

  @override
  String get familyPeopleEmptyBody =>
      'Lägg till personer som en saga kan ha med.';

  @override
  String get addFamilyMember => 'Lägg till en person';

  @override
  String get editFamilyMember => 'Ändra person';

  @override
  String get familyMemberName => 'Namn';

  @override
  String get familyMemberNameRequired => 'Skriv ett namn.';

  @override
  String get familyMemberRole => 'Vem är det?';

  @override
  String get familyRoleMother => 'Mamma';

  @override
  String get familyRoleFather => 'Pappa';

  @override
  String get familyRoleSister => 'Syster';

  @override
  String get familyRoleBrother => 'Bror';

  @override
  String get familyRoleGrandmother => 'Mormor eller farmor';

  @override
  String get familyRoleGrandfather => 'Morfar eller farfar';

  @override
  String get familyRoleFriend => 'Vän';

  @override
  String get familyRoleOther => 'Någon annan';

  @override
  String get familyMemberLooks => 'Hur ser personen ut? (valfritt)';

  @override
  String get familyMemberLooksHint => 'Hår, glasögon, en halsduk';

  @override
  String get familyMemberPhotoNote =>
      'Fotot stannar på den här enheten. Det skickas för att rita en berättelse bara när du godkänner det varje gång.';

  @override
  String get familyMemberSave => 'Spara';

  @override
  String familyMemberDeleteTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get familyMemberDeleteBody => 'Fotot tas bort från den här enheten.';

  @override
  String familyMemberLimit(int count) {
    return 'Du kan spara högst $count personer.';
  }

  @override
  String get familyMemberSaveFailed => 'Det gick inte att spara. Försök igen.';

  @override
  String get settingsReadingTitle => 'Läsning';

  @override
  String get settingsReadingBody =>
      'Hur sagosidorna ser ut och hur de läses högt.';

  @override
  String get settingsPcTitle => 'Datorn';

  @override
  String get settingsPcBody =>
      'Var berättelser skrivs, vilka enheter datorn litar på och biblioteket offline.';

  @override
  String get settingsSafetyTitle => 'Säkerhet';

  @override
  String get settingsSafetyBody =>
      'Föräldra-PIN samt varje barns berättelsespråk, idéer och ämnen att undvika.';

  @override
  String get settingsDataTitle => 'Dina data';

  @override
  String get settingsDataBody =>
      'Säkerhetskopior, vad som stannar på enheten och att radera allt.';

  @override
  String get settingsAboutSummary =>
      'Vad appen är och vad som skriver berättelserna';

  @override
  String get appsTitle => 'Appar';

  @override
  String get appsSummary => 'Iam - hero för Android och iPhone';

  @override
  String get appsBody => 'Lägg Iam - hero på en telefon eller surfplatta.';

  @override
  String get appsAndroidTitle => 'Android';

  @override
  String get appsAndroidDownload => 'Ladda ner för Android (APK)';

  @override
  String get appsAndroidOpen =>
      'Tryck på knappen i telefonen och öppna sedan den nedladdade filen.';

  @override
  String get appsAndroidAllow =>
      'Om Android frågar, tillåt webbläsaren att installera appar och tryck sedan på Installera.';

  @override
  String get appsAndroidUpdate =>
      'För att uppdatera, ladda ner igen och installera den nya versionen över den gamla. Böckerna finns kvar.';

  @override
  String get appsIphoneTitle => 'iPhone och iPad';

  @override
  String get appsIphoneHome =>
      'Det enkla sättet: öppna webbplatsen i Safari, tryck på Dela och sedan Lägg till på hemskärmen. Ingen fil behövs.';

  @override
  String get appsIphoneDownload => 'Ladda ner för iPhone (IPA)';

  @override
  String get appsIphoneSideload =>
      'Om du hellre vill ha appfilen, ladda ner den på en dator och installera den med Sideloadly (sideloadly.io) och familjens eget Apple-ID. Filen är osignerad och kan därför inte öppnas direkt i telefonen.';

  @override
  String get appsIphoneRenew =>
      'Med ett gratis Apple-ID måste appen förnyas från datorn var sjunde dag.';

  @override
  String get appsThisDevice => 'För den här enheten';

  @override
  String get appsGoodToKnow => 'Bra att veta';

  @override
  String appsBooksStay(String page) {
    return 'Böckerna stannar där de gjordes. En app och en webbläsare har var sin hylla, även på samma telefon. Spara en säkerhetskopia under Inställningar > $page och återställ den på det andra stället för att flytta böcker.';
  }

  @override
  String get appsPasswordOnce =>
      'I appen skriver en förälder in familjens lösenord en gång.';

  @override
  String get appsUpdateHere =>
      'Öppna den här sidan på webbplatsen och jämför versionsnumren för att se om det finns en uppdatering.';

  @override
  String appsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get appsVersionNone =>
      'Den här versionen är byggd för hand och saknar nummer.';

  @override
  String appsLinkFailed(String link) {
    return 'Länken kunde inte öppnas: $link';
  }

  @override
  String get cloudPasswordTitle => 'Familjens lösenord';

  @override
  String get cloudPasswordBody =>
      'Skriv in lösenordet som du använder på webbplatsen. Det sparas bara i enhetens skyddade lagring, skickas bara till familjens egen webbplats och ingår aldrig i en säkerhetskopia.';

  @override
  String get cloudPasswordShow => 'Visa lösenordet';

  @override
  String get cloudPasswordHide => 'Dölj lösenordet';

  @override
  String get cloudPasswordCheck => 'Kontrollera och spara';

  @override
  String get cloudPasswordSaved => 'Lösenordet stämmer. Nu kan du skapa sagor.';

  @override
  String get cloudPasswordWrong =>
      'Lösenordet godkändes inte. Kontrollera stora och små bokstäver och försök igen.';

  @override
  String get cloudPasswordUnreachable =>
      'Webbplatsen svarade inte. Kontrollera internetanslutningen och försök igen.';

  @override
  String get cloudPasswordNotKept =>
      'Enheten kunde inte spara lösenordet. Försök igen.';

  @override
  String get cloudPasswordForget => 'Ta bort lösenordet från enheten';

  @override
  String get cloudPasswordEnter => 'Skriv in familjens lösenord';

  @override
  String get cloudPasswordNeeded =>
      'Innan enheten kan skapa sagor skriver en förälder in familjens lösenord en gång.';

  @override
  String get cloudPasswordChanged =>
      'Familjens lösenord har ändrats. Skriv in det nya för att fortsätta.';

  @override
  String get cloudPasswordWebsite =>
      'Bara apparna för Android och iPhone behöver detta. På webbplatsen frågar webbläsaren efter lösenordet.';

  @override
  String get cloudAccessReady => 'Inskrivet på enheten';

  @override
  String get cloudAccessMissing => 'Inte inskrivet än';

  @override
  String get cloudAccessRefused => 'Godkänns inte längre';

  @override
  String get cloudNoAddressTitle => 'Den här appen kan inte skapa sagor';

  @override
  String get cloudNoAddressBody =>
      'Den här kopian av appen byggdes utan adressen till familjens webbplats och kan därför inte skapa nya sagor. Allt annat fungerar.';

  @override
  String get cloudSignedOut =>
      'Familjens lösenord saknas eller har ändrats. Skriv in det och fortsätt sedan. Färdiga sidor finns kvar.';

  @override
  String get settingsNoHeroes => 'Inga hjälteprofiler på den här enheten än';

  @override
  String settingsReadingTextSizeValue(String size) {
    return 'Textstorlek: $size';
  }

  @override
  String get settingsReadingMixed => 'Blandat';

  @override
  String get settingsReadingEasyOn => 'lättläst typsnitt på';

  @override
  String get settingsReadingEasyOff => 'lättläst typsnitt av';

  @override
  String get settingsReadingEasySome => 'lättläst typsnitt för vissa hjältar';

  @override
  String get settingsPcDemo => 'Demoberättelser';

  @override
  String get settingsPcNotPaired => 'Datorn · inte kopplad än';

  @override
  String get settingsPcPaired => 'Kopplad till datorn';

  @override
  String get settingsPcNeverSynced => 'inte synkad än';

  @override
  String settingsPcSyncedAt(String moment) {
    return 'synkad $moment';
  }

  @override
  String get settingsSafetyPinOn => 'Föräldra-PIN på';

  @override
  String get settingsSafetyPinOff => 'Ingen föräldra-PIN';

  @override
  String settingsDataSummary(int count) {
    return 'Berättelser på enheten: $count';
  }

  @override
  String get settingsNarrationTitle => 'Läsa högt';

  @override
  String get settingsNarrationBody =>
      'Läshastighet, hur mycket som läses och insomningstimern väljs i läsaren varje gång en berättelse läses högt. Inget av det sparas på enheten.';

  @override
  String get settingsDangerZone => 'Kan inte ångras';

  @override
  String get nameSpellingsTitle => 'Namnet på varje språk';

  @override
  String nameSpellingsBody(String name) {
    return 'Hur ${name}s namn skrivs på varje berättelsespråk. Lämna en ruta tom så används namnet precis som du skrev det.';
  }

  @override
  String get nameSpellingsHint => 'Samma namn, det språkets bokstäver';

  @override
  String get suggestNameSpellings => 'Fråga datorn';

  @override
  String get nameSpellingsSuggesting => 'Frågar datorn hur namnet skrivs…';

  @override
  String get nameSpellingsSuggested =>
      'Datorn fyllde i dessa. Kontrollera dem innan du sparar.';

  @override
  String get nameSpellingsSuggestFailed =>
      'Datorn kunde inte föreslå stavningar. Du kan skriva dem själv.';

  @override
  String get nameSpellingsNeedName => 'Skriv namnet först.';

  @override
  String get nameSpellingsNeedPc =>
      'Anslut familjens dator så fylls de i åt dig.';

  @override
  String get nameSpellingTooLong => 'Det är för långt för ett namn.';

  @override
  String cloudConsentTitle(String name) {
    return 'Använd fotot på $name?';
  }

  @override
  String get cloudNotice =>
      'Cloudflare AI får ett förminskat foto, ett närbildsfoto av ansiktet, en kort beskrivning av hur hjälten ser ut, ålder, kön, idéer, önskemål och ämnen att undvika. Hjältens namn stannar på enheten; namn och beskrivningar på familjemedlemmar som du väljer till en saga skickas. Undvik privata detaljer. Böckerna sparas på enheten.';

  @override
  String get cloudWordsTitle => 'Skicka sagans ord?';

  @override
  String get cloudWordsNotice =>
      'Bara sagans ord, läsåldern och dina innehållsregler skickas till Cloudflare AI. Inget foto och ingen bild skickas, och hjältens namn byts ut först.';

  @override
  String get cloudAccept => 'Tillåt för denna bok';

  @override
  String get cloudConsentPeople =>
      'Fotona av de här personerna skickas också, så att de liknar sig själva i bilderna. Avmarkera en person för att rita personen enbart utifrån ord.';

  @override
  String get cloudQuota => 'Gränsen för AI har nåtts. Försök igen senare.';

  @override
  String get cloudFailed =>
      'Boken kunde inte slutföras. Kontrollera anslutningen och försök igen.';

  @override
  String get cloudStorageFull =>
      'Det finns inte plats för bilderna på den här enheten. Färdiga sidor sparas. Frigör utrymme och fortsätt sedan.';

  @override
  String generationPicturesDrawn(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total bilder',
      one: '1 bild',
    );
    return '$done av $_temp0 ritade';
  }

  @override
  String get keepWithoutPictures => 'Behåll utan de saknade bilderna';

  @override
  String get liveStageWriting => 'Berättelsen skrivs';

  @override
  String get liveStageHero => 'Hjälten görs redo';

  @override
  String get liveStageFinishing => 'Boken sätts ihop';

  @override
  String get liveKeepOpen =>
      'Låt appen vara öppen medan boken görs. Stänger du den avbryts arbetet. Öppna appen igen och tryck på pilen vid boken för att fortsätta där den slutade.';

  @override
  String get liveDraftNotice =>
      'Utkastbilder som inte är godkända än. Bara en förälder ser dem här.';

  @override
  String liveEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minuter',
      one: '1 minut',
    );
    return 'Cirka $_temp0 kvar';
  }

  @override
  String get liveBookInProgress => 'En bok görs just nu';

  @override
  String get liveSeeProgress => 'Se hur långt den har kommit';

  @override
  String cloudQuotaDaily(String time) {
    return 'Dagens gratis AI-kvot är slut. Den börjar om kl. $time. Färdiga sidor sparas.';
  }

  @override
  String get cloudQuotaShort =>
      'AI:n är upptagen en stund. Vänta några minuter och fortsätt sedan.';

  @override
  String get storyFlavors => 'Berättelsens stil';

  @override
  String get islamicFlavor => 'Islamisk';

  @override
  String get funnyFlavor => 'Rolig';

  @override
  String get learningFlavor => 'Lärorik';

  @override
  String get bedtimeFlavor => 'Godnattsaga';

  @override
  String get surpriseBook => 'Överraska mig';

  @override
  String get ramadanWorld => 'Ramadan';

  @override
  String get spaceWorld => 'Rymden';

  @override
  String get oceanWorld => 'Havet';

  @override
  String get dinoWorld => 'Dinosaurier';

  @override
  String get castleWorld => 'Slott';

  @override
  String get dreamWorld => 'Drömmar';

  @override
  String get ramadanIdea => 'Ramadankvällar i Egypten';

  @override
  String get spaceIdea => 'En raketresa till Saturnus';

  @override
  String get oceanIdea => 'En gömd stad under havet';

  @override
  String get dinoIdea => 'Ett äventyr med en liten dinosaurie';

  @override
  String get castleIdea => 'Ett slott ovanför molnen';

  @override
  String get dreamIdea => 'En sömnig räv på månen';

  @override
  String get surpriseIdea01 => 'En liten stjärna som tappade sitt blink';

  @override
  String get surpriseIdea02 => 'En picknick på en snäll komet';

  @override
  String get surpriseIdea03 => 'En robot som vill lära sig dansa';

  @override
  String get surpriseIdea04 => 'En sköldpadda som bär på ett fyrtorn';

  @override
  String get surpriseIdea05 => 'En kapplöpning med sjöhästar bland korallerna';

  @override
  String get surpriseIdea06 =>
      'Ett meddelande i en flaska från en vän långt borta';

  @override
  String get surpriseIdea07 => 'En liten drake som är rädd för eld';

  @override
  String get surpriseIdea08 =>
      'En liten dinosaurie som hittar ett jättestort ägg';

  @override
  String get surpriseIdea09 => 'En dinosaurie som älskar att måla';

  @override
  String get surpriseIdea10 => 'En riddare som är rädd för mörkret';

  @override
  String get surpriseIdea11 => 'Ett slott där varje rum har sin egen årstid';

  @override
  String get surpriseIdea12 => 'Ett moln som vill röra vid bergen';

  @override
  String get surpriseIdea13 => 'En läggdagslykta som besöker sömniga djur';

  @override
  String get surpriseIdea14 => 'En katt som seglar på en kuddbåt';

  @override
  String get surpriseIdea15 => 'En regnbågsrutschkana till drömskogen';

  @override
  String get surpriseIdea16 => 'Ett lyktetåg genom gamla stan';

  @override
  String get surpriseIdea17 => 'En liten trädgård som växte över natten';

  @override
  String get surpriseIdea18 => 'En modig liten snigel på en lång resa';

  @override
  String get surpriseIdea19 => 'En skattkarta ritad av en vänlig björn';

  @override
  String get surpriseIdea20 => 'En regnig dag som förvandlas till en parad';

  @override
  String get surpriseIdea21 => 'Ett bageri där brödet berättar skämt';

  @override
  String get surpriseIdea22 => 'Ett tåg som åker genom alla fyra årstider';

  @override
  String get surpriseIdea23 => 'Två vänner som bygger en båt av kartonger';

  @override
  String get surpriseIdea24 => 'En bortflugen flygdrake som hittar hem';

  @override
  String get kindLesson => 'Vänlighet';

  @override
  String get shareLesson => 'Dela med sig';

  @override
  String get braveLesson => 'Mod';

  @override
  String get patientLesson => 'Tålamod';

  @override
  String get gratefulLesson => 'Tacksamhet';

  @override
  String get yourBook => 'Din bok';

  @override
  String get heroReuse =>
      'Fotot används för att skriva sagan och skapa en tecknad hjälte. Figuren sparas på enheten och används för varje bild, tillsammans med en närbild av ansiktet och en kort beskrivning av utseendet. Ett nytt foto skapar en ny figur i nästa saga.';

  @override
  String get nameSpellingsBodyUnnamed =>
      'Hur barnets namn skrivs på varje berättelsespråk. Lämna en ruta tom så används namnet precis som du skrev det.';

  @override
  String storyStep(int step, int count) {
    return 'Steg $step av $count';
  }

  @override
  String get celebrationTitle => 'Hurra!';

  @override
  String get importStoryFileBody =>
      'Lägg till en berättelse som en annan familj har delat med dig.';

  @override
  String get iconCredits =>
      'Navigeringsikoner: Solar av 480 Design, CC BY 4.0. 3D-bilder: Fluent Emoji av Microsoft, MIT.';

  @override
  String get picturesTitle => 'Bilder';

  @override
  String picturesDrawMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rita de $count saknade bilderna',
      one: 'Rita den saknade bilden',
    );
    return '$_temp0';
  }

  @override
  String picturesDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bilder ritades.',
      one: 'En bild ritades.',
      zero: 'Inga bilder ritades.',
    );
    return '$_temp0';
  }

  @override
  String get picturesAnother => 'Rita en ny version';

  @override
  String get picturesDrawing => 'Ritar bilden. Det kan ta en minut.';

  @override
  String get picturesAbsent => 'Ingen bild än';

  @override
  String get picturesCoverTitle => 'Omslag';

  @override
  String get picturesCoverDraw => 'Rita ett omslag';

  @override
  String get picturesCoverAnother => 'Rita ett nytt omslag';

  @override
  String get picturesCoverAbsent =>
      'Inget omslag än. Hyllan visar första bilden.';

  @override
  String get picturesCurrent => 'Nu';

  @override
  String get picturesNew => 'Ny';

  @override
  String get picturesKeepNew => 'Behåll den nya';

  @override
  String get picturesKeepCurrent => 'Behåll den jag har';

  @override
  String get picturesSaved => 'Bilden sparades.';

  @override
  String get picturesQuota =>
      'Den kostnadsfria ritgränsen är slut just nu. Inget ändrades. Försök igen senare.';

  @override
  String get picturesNoRoom =>
      'Enheten har inte plats för bilden. Den nuvarande bilden behölls.';

  @override
  String get picturesFailed =>
      'Bilden kunde inte ritas. Den nuvarande bilden behölls.';

  @override
  String get faceFramerTitle => 'Rama in ansiktet';

  @override
  String get faceFramerHint => 'Dra och zooma tills ansiktet fyller rutan.';

  @override
  String get faceTipOnePerson => 'Bara en person på fotot.';

  @override
  String get faceTipFacing => 'Vänd mot kameran, i bra ljus.';

  @override
  String get faceTipNoCovering => 'Ingen hatt eller solglasögon.';

  @override
  String get faceFramerUse => 'Använd rutan';

  @override
  String get frameFaceButton => 'Rama in ansiktet';

  @override
  String get heroLookTitle => 'Hur hjälten ser ut';

  @override
  String get heroLookOpen => 'Granska hjälten';

  @override
  String get heroLookSaveFirst =>
      'Spara profilen först och granska sedan hjälten.';

  @override
  String get heroLookPhoto => 'Foto';

  @override
  String get heroLookHero => 'Hjälte';

  @override
  String get heroLookNoHero =>
      'Ingen hjälte ritad än. Första boken ritar en, eller rita den nu.';

  @override
  String get heroLookWordsLabel => 'Vad syns: hår, ögon, hud, glasögon';

  @override
  String get heroLookReadPhoto => 'Läs från fotot';

  @override
  String get heroLookSaveWords => 'Spara orden';

  @override
  String get heroLookWordsSaved => 'Orden sparades. Nästa hjälte använder dem.';

  @override
  String get heroLookDescribed =>
      'Kontrollera orden, ändra vid behov och spara.';

  @override
  String get heroLookDraw => 'Rita hjälten';

  @override
  String get heroLookAnother => 'En annan version';

  @override
  String get heroLookDrawing => 'Ritar hjälten. Det kan ta en minut.';

  @override
  String get heroLookKept =>
      'Sparad. Alla böcker använder den här hjälten tills fotot eller orden ändras.';

  @override
  String get picturesStopped => 'Stoppad. Inget ändrades.';
}
