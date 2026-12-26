// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appName => 'Iam - hero';

  @override
  String get home => 'Hoyga';

  @override
  String get create => 'Abuur';

  @override
  String get library => 'Maktabadda';

  @override
  String get settings => 'Dejinta';

  @override
  String get createFirstStory => 'Abuur sheekada ugu horreysa';

  @override
  String get profileIncompleteTitle => 'Qalcaddan waxay u baahan tahay geesi!';

  @override
  String get profileIncompleteBody =>
      'Ku dar ilmo, sheeko kasta oo halkan taalna isaga ama iyada ayay ku saabsanaan doontaa.';

  @override
  String get setUpProfile => 'Ku dar bog';

  @override
  String get readingAs => 'Waxaad u akhrinaysaa';

  @override
  String get greetingMorning => 'Subax wanaagsan';

  @override
  String get greetingAfternoon => 'Galab wanaagsan';

  @override
  String get greetingEvening => 'Fiid wanaagsan';

  @override
  String get greetingNight => 'Habeen wanaagsan';

  @override
  String get greetingDraftsWaiting =>
      'Sheekooyin cusub waxay sugayaan in waalid akhriyo.';

  @override
  String get greetingCreateStory => 'Sheekada caawa weli lama qorin.';

  @override
  String get keepReading => 'Sii wad akhriska';

  @override
  String get newStory => 'Sheeko cusub';

  @override
  String readingBadgesEarned(int earned, int total) {
    return '$earned ka $total';
  }

  @override
  String draftsWaitingForReview(int count) {
    return 'Qoraallo dib-u-eegis sugaya: $count';
  }

  @override
  String get draftsWaitingHint => 'Waalidiinta keliya · khaanadda kama muuqato';

  @override
  String get onTheShelf => 'Khaanadda buugta';

  @override
  String get seeAll => 'Arag dhammaan';

  @override
  String get editProfile => 'Wax ka beddel bogga halyeyga';

  @override
  String get profileTitle => 'Bogga halyeyga';

  @override
  String get profilesTitle => 'Bogagga halyeeyada';

  @override
  String get profilesSubtitle =>
      'Ku dar bog gaar ah ilmo kasta oo halyey ka noqon kara sheeko.';

  @override
  String get addProfile => 'Ku dar bog';

  @override
  String get manageProfiles => 'Maamul bogagga halyeeyada';

  @override
  String profileCount(int count) {
    return 'Bogagga: $count';
  }

  @override
  String get noProfilesTitle => 'Weli bog halyey ma jiro';

  @override
  String get noProfilesBody =>
      'Ku dar bogga ilmaha ugu horreeya si aad u bilowdo sheekooyin gaar ah.';

  @override
  String get profileIntro =>
      'Macluumaadka ilmahan wuxuu ku ekaanayaa qalabkan, lagumana kaydiyo koodhka app-ka.';

  @override
  String get childName => 'Magaca ilmaha';

  @override
  String get age => 'Da\'da';

  @override
  String get genderTitle => 'Halyeygani ma gabar baa mise wiil?';

  @override
  String get girl => 'Gabar';

  @override
  String get boy => 'Wiil';

  @override
  String get genderRequired => 'Dooro gabar ama wiil.';

  @override
  String get genderNotSet => 'Gabar/wiil lama dooran';

  @override
  String get referencePhoto => 'Sawirka tixraaca';

  @override
  String get choosePhoto => 'Dooro sawir';

  @override
  String get replacePhoto => 'Beddel sawirka';

  @override
  String get removePhoto => 'Ka saar sawirka';

  @override
  String get saveProfile => 'Kaydi bogga';

  @override
  String get profileSaved => 'Bogga waa la kaydiyay';

  @override
  String get nameRequired => 'Geli magaca ilmaha.';

  @override
  String get ageInvalid => 'Geli da\' u dhexeysa 1 iyo 17.';

  @override
  String get birthDate => 'Taariikhda dhalashada';

  @override
  String get chooseBirthDate => 'Dooro taariikhda dhalashada';

  @override
  String get changeBirthDate => 'Beddel taariikhda';

  @override
  String get birthDateHelper =>
      'Da\'da sheekooyinka lagu isticmaalo waxay is-cusboonaysiisaa maalin walba oo dhalasho.';

  @override
  String birthDateLegacyAge(int age) {
    return 'Da\'da la kaydiyay: $age. Dooro taariikh dhalasho si ay sax u sii ahaato.';
  }

  @override
  String get birthDateRequired => 'Dooro taariikhda dhalashada ilmaha.';

  @override
  String get photoTooLarge => 'Dooro sawir ka yar 2 MB.';

  @override
  String get photoReadFailed => 'Sawirka la doortay lama akhrin karin.';

  @override
  String get photoRequired => 'Dooro sawir tixraac ah.';

  @override
  String get createStoryTitle => 'Sheeko cusub';

  @override
  String get whoIsTheHero => 'Yaa ah halyeyga?';

  @override
  String get add => 'Ku dar';

  @override
  String heroAgeGender(int age, String gender) {
    return '$age · $gender';
  }

  @override
  String get whatHappens => 'Maxaa dhacaya?';

  @override
  String get lessonHint => 'Iyo casharka ay barayso';

  @override
  String get howLong => 'Intee le\'eg?';

  @override
  String get pages => 'bog';

  @override
  String get textPerPage => 'Qoraalka bog kasta';

  @override
  String get textLittle => 'Yar';

  @override
  String get textSome => 'Dhexdhexaad';

  @override
  String get textLots => 'Badan';

  @override
  String sentencesPerPage(int min, int max) {
    return '$min–$max weedhood';
  }

  @override
  String get storyMood => 'Dareenka';

  @override
  String get moodCalm => 'Degan';

  @override
  String get moodCheerful => 'Farxad leh';

  @override
  String get moodAdventurous => 'Sixir leh';

  @override
  String readingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Qiyaastii $count daqiiqo oo akhris ah',
      one: 'Qiyaastii hal daqiiqo oo akhris ah',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryTitle => 'Daqiiqad run ah (ikhtiyaar)';

  @override
  String get storyMemoryIntro =>
      'Erayadan waxaa lala diraa sheekada. Haddii aad doorato dad kaydsan, marka hore ayaa lagu weydiinayaa in sawirradooda sidoo kale la diri karo.';

  @override
  String get storyMemoryEvent => 'Dhacdo run ah';

  @override
  String get storyMemoryEventHint => 'Maalinta ugu horreysa ee dugsiga';

  @override
  String get storyMemoryObject => 'Shay jecel';

  @override
  String get storyMemoryObjectHint => 'Boorso casaan ah';

  @override
  String get personRoleMother => 'Hooyo';

  @override
  String get personRoleFather => 'Aabo';

  @override
  String get personRoleSister => 'Walaasha';

  @override
  String get personRoleBrother => 'Walaalka';

  @override
  String get personRoleGrandmother => 'Ayeeyo';

  @override
  String get personRoleGrandfather => 'Awoowe';

  @override
  String get storyMemoryPeople => 'Yaa ula socda?';

  @override
  String get storyMemoryName => 'Magac (ikhtiyaar)';

  @override
  String get storyMemoryOthers => 'Qof kale';

  @override
  String get storyMemoryAddPerson => 'Ku dar qof';

  @override
  String storyMemoryRemovePerson(String role) {
    return 'Ka saar $role';
  }

  @override
  String get storyPersonAddPhoto => 'Ku dar sawir';

  @override
  String storyPersonAddPhotoOf(String name) {
    return 'Ku dar sawirka $name';
  }

  @override
  String storyPersonEdit(String name) {
    return 'Wax ka beddel $name';
  }

  @override
  String storyPeopleFull(int count, String name) {
    return '$count qof ayaa raaci kara. $name waa loo kaydiyay sheeko kale.';
  }

  @override
  String get personRoleFriend => 'Saaxiib';

  @override
  String storyMemoryPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count qof',
      one: '1 qof',
    );
    return '$_temp0';
  }

  @override
  String get storyMemoryPreviewTitle => 'Faahfaahinta sheekada lala diro';

  @override
  String storyMemoryPreviewEvent(String event) {
    return 'Dhacdo: $event';
  }

  @override
  String storyMemoryPreviewObject(String object) {
    return 'Shay jecel: $object';
  }

  @override
  String storyMemoryPreviewPerson(String name, String role) {
    return '$name, $role';
  }

  @override
  String get birthdayBookTitle => 'Buug dhalasho';

  @override
  String get birthdayBookIntro =>
      'Sheeko u dabaaldegaysa dhalasho. Waxa la diraa oo kaliya da\'da iyo wakhtiyada ugu fiican. Hadiyadda qoraalka waxay ku hadhaysaa qalabkan.';

  @override
  String get birthdayAgeLabel => 'Da\'da la xusayo';

  @override
  String birthdayAgeYears(int age) {
    String _temp0 = intl.Intl.pluralLogic(
      age,
      locale: localeName,
      other: '$age sano',
      one: '1 sano',
    );
    return '$_temp0';
  }

  @override
  String get birthdayYounger => 'Hal sano yar';

  @override
  String get birthdayOlder => 'Hal sano weyn';

  @override
  String get birthdayHighlightsTitle =>
      'Wakhtiyada ugu fiican sanadka (ilaa 5)';

  @override
  String get birthdayHighlightLabel => 'Wakhti fiican';

  @override
  String get birthdayHighlightHint => 'Wuxuu bartay inuu baaskiil kaxeeyo';

  @override
  String get birthdayHighlightRemove => 'Ka saar wakhtigan';

  @override
  String get birthdayHighlightAdd => 'Ku dar wakhti fiican';

  @override
  String get birthdayFromBooks => 'Buugaagta hore';

  @override
  String get birthdayDedicationLabel => 'Hadiyadda qoraalka (ikhtiyaari)';

  @override
  String get birthdayDedicationHint =>
      'Dhalasho wanaagsan naga mid ah dhammaanteen';

  @override
  String get birthdayPreviewTitle =>
      'Faahfaahinta dhalashada ee sheekada la socota';

  @override
  String birthdayPreviewAge(int age) {
    return 'Waxaa la xusayaa da\'da $age';
  }

  @override
  String birthdayPreviewHighlight(String text) {
    return 'Wakhti fiican: $text';
  }

  @override
  String birthdayPreviewDedication(String text) {
    return 'Hadiyadda qoraalka, waxay ku hadhaysaa qalabkan: $text';
  }

  @override
  String get lookAndLanguage => 'Muuqaalka iyo luqadda';

  @override
  String get storyLanguageEnglish => 'English';

  @override
  String get storyLanguageArabic => 'العربية';

  @override
  String get storyLanguageSwedish => 'Svenska';

  @override
  String get storyLanguageSomali => 'Soomaali';

  @override
  String get writeTheStory => 'Qor sheekada';

  @override
  String get demoGeneratorLabel => 'Tijaabo';

  @override
  String get localAiGeneratorLabel => 'AI maxalli ah';

  @override
  String get profileSelectionRequired => 'Dooro ilmaha noqonaya halyeyga.';

  @override
  String get theme => 'Mawduuca tacaburka';

  @override
  String get themeHint => 'Tusaale: beer dayaxa ku taal';

  @override
  String get moral => 'Casharka ama qiimaha';

  @override
  String get pictureBookStyle => 'Buug sawir';

  @override
  String get watercolorStyle => 'Midab-biyood';

  @override
  String get threeDStyle => '3D midabbo badan';

  @override
  String get classicWatercolorStyle => 'Midab-biyood caadi ah';

  @override
  String get paperCutoutStyle => 'Warqad la gooyay';

  @override
  String get coloredPencilStyle => 'Qalin midab leh';

  @override
  String get cozy3dStyle => '3D diirran';

  @override
  String get scandinavianStyle => 'Isbaandhawi (Scandinavian)';

  @override
  String get arabicStorybookStyle => 'Sheeko-buug Carabi ah';

  @override
  String get demoModeNotice =>
      'Habka tijaabadu wuxuu abuuraa sheeko tusaale ah oo si cad loo calaamadeeyay, PC la\'aan iyo AI la\'aan. Ku beddel abuuraha sheekada AI-ga maxalliga ah ee goobaha si loogu qoro PC-ga qoyska.';

  @override
  String get themeRequired => 'Sharax mawduuca tacaburka.';

  @override
  String get moralRequired => 'Ku dar cashar ama qiime.';

  @override
  String get generatingTitle => 'Tacaburka ayaa la dhisayaa';

  @override
  String get generatingBody =>
      'Bogagga ayaa la qorayaa, buugga gaarka ahna waa la diyaarinayaa…';

  @override
  String get storyCreated => 'Sheekadu waa diyaar';

  @override
  String get libraryTitle => 'Khaanadda buugaagta';

  @override
  String get librarySubtitle => 'Waxaa lagu kaydiyaa qalabkan oo keliya';

  @override
  String get libraryStoredWithPc =>
      'Waa la isku waafajiyaa kombiyuutarka qoyska';

  @override
  String get searchStoryTitles => 'Raadi cinwaannada';

  @override
  String get clearStorySearch => 'Nadiifi raadinta';

  @override
  String get emptyLibraryTitle => 'Khaanadda buugtu way sugaysaa';

  @override
  String get emptyLibraryBody =>
      'Abuur tacaburkii ugu horreeyay, halkan ayuuna ka muuqan doonaa.';

  @override
  String get openStory => 'Fur sheekada';

  @override
  String get delete => 'Tirtir';

  @override
  String get deleteStoryTitle => 'Ma tirtirtaa sheekadan?';

  @override
  String get deleteStoryBody =>
      'Sheekada si joogto ah ayaa looga tirtiri doonaa qalabkan.';

  @override
  String get cancel => 'Jooji';

  @override
  String get confirmDelete => 'Si joogto ah u tirtir';

  @override
  String get readStory => 'Akhri sheekada';

  @override
  String get previousPage => 'Hore';

  @override
  String get nextPage => 'Xiga';

  @override
  String pageProgress(int current, int total) {
    return 'Bogga $current ee $total';
  }

  @override
  String get readToMe => 'Ii akhri';

  @override
  String get playNarration => 'Daar akhriska';

  @override
  String get pauseNarration => 'Hakad akhriska';

  @override
  String get resumeNarration => 'Sii wad akhriska';

  @override
  String get stopNarration => 'Jooji akhriska';

  @override
  String get narrationUnavailable =>
      'Cod ku habboon luqaddan kuma rakibna qalabka.';

  @override
  String get narrationRecordTitle => 'Duub codkaaga';

  @override
  String get narrationRecordIntro =>
      'Bog kasta kor ugu akhri. Duubisyadu waxay ku hadaan qalabkan. Marnaba lama soo geliyo internetka, PDF-ka lagama daabaco, faylka sheekadana lagama keydiyo.';

  @override
  String narrationRecordedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bog ayaa la duubay',
      one: '1 bog ayaa la duubay',
      zero: 'Weli bog lama duubin',
    );
    return '$_temp0';
  }

  @override
  String narrationRecordingNow(int seconds) {
    return 'Waa la duubayaa... $seconds ilbiriqsi';
  }

  @override
  String get narrationRecordReview =>
      'Dhegayso, ka dibna keydi ama mar kale isku day.';

  @override
  String get narrationRecordOutdated =>
      'Erayada bogga waa isbeddeleen. Mar kale duub.';

  @override
  String get narrationRecordSaved =>
      'Waa la duubay. Codkaagu wuxuu akhriyaa bogga.';

  @override
  String get narrationRecordNone =>
      'Duub ma jiro. Codka qalabku wuxuu akhriyaa bogga.';

  @override
  String get narrationRecordStart => 'Duub';

  @override
  String get narrationRecordReplace => 'Mar kale duub';

  @override
  String get narrationRecordStop => 'Jooji';

  @override
  String get narrationRecordKeep => 'Keydi';

  @override
  String get narrationRecordListen => 'Dhegayso';

  @override
  String get narrationRecordRetry => 'Mar kale isku day';

  @override
  String get narrationRecordDelete => 'Tirtir duubista';

  @override
  String get narrationRecordDenied =>
      'Makarafoonka waa la xannibay. Ka ogolow dejinta daalacashada, kadibna mar kale isku day.';

  @override
  String get narrationRecordNoMic => 'Makarafoon laguma helin qalabkan.';

  @override
  String get narrationRecordUnsupported =>
      'Daalacashadan ma duubi karto halkan. Ku fur appka Safari, Chrome ama Firefox isku xirka ammaanka ah.';

  @override
  String get narrationRecordFailed =>
      'Duubistu ma shaqayn. Fadlan mar kale isku day.';

  @override
  String get narrationRecordInterrupted =>
      'Duubistu way joogsatay sababtoo ah app-ku shaashadda kama muuqan. Fadlan mar kale duub boggan.';

  @override
  String get narrationRecordSaveFailed =>
      'Duubista lagama keydin karo qalabkan.';

  @override
  String get narrationRecordEntry => 'Duub codkaaga';

  @override
  String get settingsTitle => 'Dejinta iyo gaar ahaanshaha';

  @override
  String get appLanguage => 'Luqadda app-ka';

  @override
  String get privacyTitle => 'Maxalli iyo gaar ah';

  @override
  String get privacyBody =>
      'Xogta bogagga, sawirrada iyo sheekooyinka waxay ku jiraan kaydka qalabka ilaa aad gacanta uga dhoofiso kayd sirgaxan. Falanqayn ama adeeg daruureed oo lacag leh lama isticmaalo.';

  @override
  String get deleteAllData => 'Tirtir dhammaan xogta maxalliga ah';

  @override
  String get deleteAllTitle => 'Wax walba ma tirtirtaa?';

  @override
  String get deleteAllBody =>
      'Dhammaan bogagga, xubnaha qoyska, sawirrada, iyo sheekooyinka si joogto ah ayaa looga tirtiri doonaa qalabkan.';

  @override
  String get allDataDeleted => 'Dhammaan xogta maxalliga ah waa la tirtiray';

  @override
  String get aboutTitle => 'Ku saabsan Iam - hero';

  @override
  String get aboutBody =>
      'Buug sheeko qoys oo gaar ah. Sheekooyinka waxaa qora moodel Ollama ah, sawirradana waxaa sawira ComfyUI, labaduba PC-gaaga ayay ku shaqeeyaan.';

  @override
  String get english => 'Ingiriisi';

  @override
  String get arabic => 'Carabi';

  @override
  String get swedish => 'Iswiidhish';

  @override
  String get somali => 'Soomaali';

  @override
  String get somethingWentWrong => 'Waxbaa khaldamay.';

  @override
  String get retry => 'Mar kale isku day';

  @override
  String get demoBadge => 'TIJAABO';

  @override
  String yearsOld(int age) {
    return '$age sano jir';
  }

  @override
  String storyByHero(String name) {
    return 'Tacabur ay $name halyey ka tahay';
  }

  @override
  String get myKingdom => 'Boqortooyadayda';

  @override
  String get kingdomTitle => 'Boqortooyadayda';

  @override
  String get kingdomSubtitle => 'Dooro muuqaalkaaga oo arag calaamadahaaga.';

  @override
  String get activeHero => 'Halyeyga hadda';

  @override
  String get chooseHero => 'Dooro ilmo';

  @override
  String get editHeroProfile => 'Beddel magaca iyo bogga';

  @override
  String get addAnotherHero => 'Ku dar halyey kale';

  @override
  String get parentSecurityTitle => 'Ilaalinta waalidka';

  @override
  String get parentSecurityBody =>
      'PIN maxalli ah oo ikhtiyaari ah ayaa ilaaliya bogagga, Boqortooyadayda, dejinta iyo tirtirka. Ma beddelayo amniga qalabka.';

  @override
  String get parentPin => 'PIN-ka waalidka';

  @override
  String get parentPinConfigured => 'PIN waalid ayaa ka shaqaynaya qalabkan.';

  @override
  String get parentPinNotConfigured =>
      'PIN waalid lama dejin. Xakamaynta waalidka way furan tahay.';

  @override
  String get setParentPin => 'Deji PIN waalid';

  @override
  String get newStoryReadFirst => 'Marka hore buug akhri';

  @override
  String get newStoryReadFirstTitle => 'Waa waqtigii buug la akhrin lahaa!';

  @override
  String get newStoryReadFirstBody =>
      'Buugag ayaa kuu sugaya. Mid akhri, ka dibna samee sheeko cusub.';

  @override
  String get newStoryGrownUp => 'Qof weyn ayaa sheeko hubin leh haysta';

  @override
  String get newStoryGrownUpBody =>
      'Sheeko cusub ayaa sugaysa qof weyn inuu eego. Weydii, ka dibna soo laabo.';

  @override
  String get unreadLimitTitle => 'Buugaag la akhriyo ka hor sheeko cusub';

  @override
  String get unreadLimitBody =>
      'Ilmaha leh tiradan buug ee aan la akhriyin wuxuu akhriyaa buug ka hor inta aan sheeko cusub la samayn.';

  @override
  String unreadLimitValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buug oo aan la akhriyin',
      one: '1 buug oo aan la akhriyin',
      zero: 'Dansan',
    );
    return '$_temp0';
  }

  @override
  String get unreadLimitChooseTitle =>
      'Buugaag aan la akhriyin ka hor joogsiga';

  @override
  String get unreadLimitNoPinTitle => 'Marka hore deji PIN waalid';

  @override
  String get unreadLimitNoPinBody =>
      'Waalid keliya ayaa tan bedeli kara. Samee PIN waalid bogganan, kadibna soo laabo.';

  @override
  String get changeParentPin => 'Beddel PIN';

  @override
  String get removeParentPin => 'Ka saar PIN';

  @override
  String get lockParentArea => 'Hadda quful';

  @override
  String get parentAreaLocked => 'Qaybta waalidka waa qufulan tahay';

  @override
  String get enterParentPin =>
      'Geli PIN-ka waalidka ee maxalliga ah si aad u sii waddo.';

  @override
  String get incorrectParentPin => 'PIN-kaasi waa khalad.';

  @override
  String get unlock => 'Fur qufulka';

  @override
  String get newParentPin => 'PIN cusub';

  @override
  String get confirmParentPin => 'Xaqiiji PIN';

  @override
  String get parentPinRequirements => 'Isticmaal 4 ilaa 8 lambar.';

  @override
  String get parentPinMismatch => 'PIN-yadu isma laha.';

  @override
  String get saveParentPin => 'Kaydi PIN';

  @override
  String get parentPinSaved => 'PIN-ka waalidka waa la kaydiyay';

  @override
  String get parentPinRemoved => 'PIN-ka waalidka waa laga saaray';

  @override
  String get removeParentPinTitle => 'Ma ka saartaa PIN-ka waalidka?';

  @override
  String get removeParentPinBody =>
      'Xakamaynta waalidku way furnaan doontaa ilaa PIN cusub la dejiyo.';

  @override
  String parentPinLockedSeconds(int seconds) {
    return 'Isku dayo aad u badan. Isku day mar kale $seconds ilbiriqsi ka dib.';
  }

  @override
  String parentPinLockedMinutes(int minutes) {
    return 'Isku dayo aad u badan. Isku day mar kale $minutes daqiiqo ka dib.';
  }

  @override
  String get changeParentPinTitle => 'Beddel PIN-ka waalidka';

  @override
  String get currentParentPin => 'PIN-ka hadda';

  @override
  String get parentPinChanged => 'PIN-ka waalidka waa la beddelay';

  @override
  String get forgotParentPinBody =>
      'Ma jirto hab lagu soo celiyo PIN-ka. Haddii PIN-ka la illoobo, xulashada kaliya waa in la tirtiro dhammaan xogta app-ka; kadibna kayd sirgaxan wuxuu soo celinayaa xogta qoyska, maxaa yeelay kaydku waligiis PIN-ka kuma jiro.';

  @override
  String get encryptedBackupTitle => 'Kayd sirgaxan';

  @override
  String get encryptedBackupBody =>
      'Kaydi fayl eray-sir leh oo ku soo celi qalab kale. Erayga sirta lama kaydiyo, si ammaan ah u xafid.';

  @override
  String get exportEncryptedBackup => 'Dhoofi kaydka';

  @override
  String get restoreEncryptedBackup => 'Soo celi kaydka';

  @override
  String get createBackupPasswordTitle => 'Samee erayga sirta kaydka';

  @override
  String get enterBackupPasswordTitle => 'Geli erayga sirta kaydka';

  @override
  String get backupPassword => 'Erayga sirta kaydka';

  @override
  String get confirmBackupPassword => 'Xaqiiji erayga sirta';

  @override
  String get backupPasswordRequirements =>
      'Isticmaal ugu yaraan 8 xaraf. Eraygan sirta ah dib looma heli karo.';

  @override
  String get backupPasswordMismatch => 'Erayada sirta ahi isma laha.';

  @override
  String get continueAction => 'Sii wad';

  @override
  String get backupReadyTitle => 'Kaydka sirgaxan waa diyaar';

  @override
  String get backupReadyBody =>
      'Dooro Soo dejiso kaydka si aad u kaydiso faylka sirgaxan.';

  @override
  String get downloadBackup => 'Soo dejiso kaydka';

  @override
  String get saveBackupDialogTitle => 'Kaydi nuqulka sirgaxan ee Iam - hero';

  @override
  String get backupSaved => 'Kaydka sirgaxan waa la kaydiyay';

  @override
  String restoreFileName(String name) {
    return 'Faylka la doortay: $name';
  }

  @override
  String get confirmRestoreTitle => 'Ma beddeshaa xogta qoyska ee qalabkan?';

  @override
  String confirmRestoreBody(int profiles, int stories) {
    return 'Kaydkani wuxuu leeyahay $profiles bog iyo $stories sheeko. Soo celintu waxay beddelaysaa bogagga, sheekooyinka, halyeyga firfircoon iyo luqadda app-ka.';
  }

  @override
  String get restoreNow => 'Hadda soo celi';

  @override
  String get backupRestored => 'Kaydka sirgaxan waa la soo celiyay';

  @override
  String get backupWrongPassword =>
      'Erayga sirta waa khalad ama kaydka waa la beddelay.';

  @override
  String get backupInvalid => 'Kani ma aha kayd Iam - hero oo la taageero.';

  @override
  String get backupTooLarge =>
      'Kaydkani aad buu u weyn yahay in si ammaan ah loo furo.';

  @override
  String get backupFileReadFailed => 'Kaydka la doortay lama akhrin karin.';

  @override
  String get backupFailed => 'Hawsha kaydka lama dhammaystiri karin.';

  @override
  String get backupNewerVersion =>
      'Kaydkan waxaa sameeyay nooc app ah oo ka cusub kan.';

  @override
  String get backupChoiceTitle => 'Maxay kaydku ka koobnaan doonaa?';

  @override
  String backupWithPicturesOption(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sawir',
      one: '1 sawir',
    );
    return 'Sawirro la socda ($_temp0): qiyaastii $size';
  }

  @override
  String backupWithoutPicturesOption(String size) {
    return 'Sawirro la\'aan: qiyaastii $size';
  }

  @override
  String backupPicturesTooBig(String size) {
    return 'Sawirro la socda waxay noqonaysaa qiyaastii $size, taasoo ka weyn hal fayl. Ku kaydi sawirro la\'aan, ama la wadaag buugaagta mid mid.';
  }

  @override
  String get backupWithPicturesButton => 'Sawirro la socda';

  @override
  String get backupWithoutPicturesButton => 'Sawirro la\'aan';

  @override
  String confirmRestorePictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kaydku wuxuu sidoo kale ka kooban yahay $count sawir.',
      one: 'Kaydku wuxuu sidoo kale ka kooban yahay 1 sawir.',
    );
    return '$_temp0';
  }

  @override
  String get fileStorageFull =>
      'Qalabkan ma haysto booska sawirrada. Wax isbeddel ah lama samayn.';

  @override
  String get storyPreferencesTitle => 'Doorbidka sheekada iyo badbaadada';

  @override
  String storyPreferencesBody(String name) {
    return 'Dooro waxa dhiirrigeliya sheekooyinka $name iyo waxa AI-gu ka fogaanayo.';
  }

  @override
  String get editStoryPreferences => 'Beddel doorbidka sheekada';

  @override
  String get defaultStoryLanguage => 'Luqadda sheekada ee caadiga ah';

  @override
  String defaultStoryLanguageValue(String language) {
    return 'Luqadda caadiga ah: $language';
  }

  @override
  String get favoriteThings => 'Waxyaabaha uu jecel yahay';

  @override
  String get favoriteThingsHint => 'Tusaale: tareenno, bisado, xiddigo';

  @override
  String favoriteThingsValue(String value) {
    return 'Waxyaabaha la jecel yahay: $value';
  }

  @override
  String get recurringWorld => 'Dunida soo noqnoqota';

  @override
  String get recurringWorldHint => 'Tusaale: Boqortooyada Daruurta Dahabka';

  @override
  String recurringWorldValue(String value) {
    return 'Dunida soo noqnoqota: $value';
  }

  @override
  String get safetyControls => 'Mawduucyada laga fogaado';

  @override
  String get safetyControlsHint =>
      'Ka-reebitaannadan waxaa loo gudbin doonaa codsiyada sheekooyinka dambe.';

  @override
  String safetyRulesValue(int count) {
    return 'Ka-reebitaannada badbaadada: $count';
  }

  @override
  String get avoidFrighteningContent => 'Waxyaabo cabsi leh';

  @override
  String get avoidViolence => 'Rabshad ama dhaawac';

  @override
  String get avoidBullying => 'Cagajuglayn ama ka-saarid';

  @override
  String get avoidGriefAndLoss => 'Murugo ama lumis';

  @override
  String get savePreferences => 'Kaydi doorbidka';

  @override
  String storyPreferencesSaved(String name) {
    return 'Doorbidka sheekada ee $name waa la kaydiyay';
  }

  @override
  String savedPreferencesInUse(String name, int count) {
    return 'Waxaa la isticmaalayaa doorbidka $name iyo $count ka-reebitaan badbaado.';
  }

  @override
  String get reviewStoriesTitle => 'Dib-u-eegista sheekada ee waalidka';

  @override
  String get reviewStoriesBody =>
      'Qabyada la sameeyay kama muuqato maktabadda ilmaha ilaa aad akhrido oo ansixiso.';

  @override
  String get reviewStoryTitle => 'Dib u eeg sheekadan';

  @override
  String get reviewStoryBody =>
      'Hubi codsiga iyo bog kasta ka hor inta sheekadu ka muuqan maktabadda.';

  @override
  String reviewDraftCount(int count) {
    return 'Dib u eeg qabyada ($count)';
  }

  @override
  String get approveStory => 'Ansixi sheekada';

  @override
  String get storyApproved =>
      'Sheekada waa la ansixiyay oo maktabadda lagu daray';

  @override
  String get deleteDraft => 'Tirtir qabyada';

  @override
  String get deleteDraftTitle => 'Ma tirtirtaa qabyadan?';

  @override
  String get deleteDraftBody =>
      'Qabyadan la sameeyay si joogto ah ayaa qalabka looga tirtirayaa.';

  @override
  String reviewHero(String value) {
    return 'Halyeyga: $value';
  }

  @override
  String reviewTheme(String value) {
    return 'Mawduuca: $value';
  }

  @override
  String reviewMoral(String value) {
    return 'Casharka: $value';
  }

  @override
  String reviewPageNumber(int number) {
    return 'Bogga $number';
  }

  @override
  String get reviewEdit => 'Wax ka beddel erayada';

  @override
  String get reviewTitleLabel => 'Cinwaan';

  @override
  String get reviewLessonLabel => 'Casharka ilmaha';

  @override
  String get reviewLessonHelper =>
      'Waxaa ilmaha la tusaa bogga ugu dambeeya kaddib. Madhan uga tag si aan waxba loo muujin.';

  @override
  String get reviewQuestionLabel => 'Su\'aal laga wada hadlo';

  @override
  String get readerLessonTitle => 'Waxaan baranay';

  @override
  String get readerLessonQuestion => 'Aan ka wada hadalno';

  @override
  String get reviewSaveChanges => 'Kaydi isbeddellada';

  @override
  String get reviewDiscardChanges => 'Iska tuur isbeddellada';

  @override
  String get reviewFieldRequired => 'Tani madhan ma noqon karto.';

  @override
  String get reviewChangesSaved => 'Isbeddellada waa la kaydiyay';

  @override
  String get reviewPreview => 'Horay u eeg';

  @override
  String get reviewPreviewBanner =>
      'Horay u eeg kaliya. Looma tirinayo akhris.';

  @override
  String get reviewVersions => 'Nuqulladii hore';

  @override
  String get reviewNoVersions => 'Weli nuqullo hore ma jiraan.';

  @override
  String get reviewRestore => 'Soo celi';

  @override
  String get reviewVersionRestored => 'Nuqulkii hore waa la soo celiyay';

  @override
  String get reviewPictureMayNotFit =>
      'Sawirku laga yaabaa inuusan erayadan ku habboonayn.';

  @override
  String reviewPicturesMayNotFit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bog ayaa laga yaabaa inay u baahdaan sawirro cusub.',
      one: 'Hal bog ayaa laga yaabaa inuu u baahdo sawir cusub.',
    );
    return '$_temp0';
  }

  @override
  String get rewriteButton => 'Dib u qor bogga';

  @override
  String get rewriteTitle => 'Dib u qor bogga';

  @override
  String get rewriteChoosePage => 'Bogga kee ayaa dib loo qoraa?';

  @override
  String rewriteEndingPage(int number) {
    return 'Bogga $number, dhammaadka';
  }

  @override
  String get rewriteShorter => 'Gaabnaan';

  @override
  String get rewriteSimpler => 'Fudud';

  @override
  String get rewriteFunnier => 'Qosol badan';

  @override
  String get rewriteOwn => 'Ereyadayda';

  @override
  String get rewriteOwnLabel => 'Maxaa isbeddelaya?';

  @override
  String get rewriteGo => 'Dib u qor bogga';

  @override
  String get rewriteOtherPage => 'Dooro bog kale';

  @override
  String get rewriteWorking =>
      'Bogga waa la qorayaa. Daqiiqad ayay qaadan kartaa.';

  @override
  String get rewriteCurrent => 'Hadda';

  @override
  String get rewriteNew => 'Cusub';

  @override
  String get rewriteKeepNew => 'Ilaali ereyada cusub';

  @override
  String get rewriteKeepCurrent => 'Ilaali ereyada aan haysto';

  @override
  String get rewriteSaved =>
      'Bogga waa la beddelay. Nooca hore waxaa ku jira Noocyadii hore.';

  @override
  String get rewriteQuota =>
      'Xadka qorista bilaashka ah waa dhammaaday hadda. Waxba lama beddelin. Dib u isku day.';

  @override
  String get rewriteFailed =>
      'Bogga dib looma qori karin. Waxba lama beddelin.';

  @override
  String get rewriteStopped => 'Waa la joojiyay. Waxba lama beddelin.';

  @override
  String get translateStoryAction => 'Laba luqadood';

  @override
  String get translateIntro =>
      'Ku dar sheekada luqad labaad oo labadaba ku daabac bog isku mid ah. Bog kasta waad akhrisaa ka hor intaan la daabacin.';

  @override
  String get translateLanguageLabel => 'Luqadda labaad';

  @override
  String translateTitleLabel(String language) {
    return 'Cinwaanka ee $language';
  }

  @override
  String translatePageLabel(int number, String language) {
    return 'Bogga $number ee $language';
  }

  @override
  String translateOriginal(String language) {
    return 'Asalka, $language';
  }

  @override
  String get translateAsk => 'Ii tarjun';

  @override
  String get translateReplaceQuestion =>
      'Ma ku beddelaa erayada sanduuqyada tarjumaad cusub?';

  @override
  String get translateReplace => 'Beddel';

  @override
  String get translateWorking =>
      'Buugga waa la tarjumayaa. Waxay qaadan kartaa daqiiqad.';

  @override
  String get translateDraftNote =>
      'Kani waa qabyo. Bog kasta akhri oo ereyada saxda ka hor intaadan u calaamadin la eegay.';

  @override
  String translateMissingPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bog ayaa madhan. Buuxi ka hor daabacaadda.',
      one: '1 bog ayaa madhan. Buuxi ka hor daabacaadda.',
    );
    return '$_temp0';
  }

  @override
  String get translateTitleMissing =>
      'Cinwaanku waa madhan yahay. Buuxi ka hor daabacaadda.';

  @override
  String get translateSave => 'Kaydi erayada';

  @override
  String get translateSaved =>
      'Waa la kaydiyay. Weli waa in la eegaa ka hor intaan la daabacin.';

  @override
  String get translateUnsaved =>
      'Isbeddello aan la kaydin ayaa jira. Marka hore kaydi erayada.';

  @override
  String get translateReview =>
      'Bog kasta waan akhriyay. U calaamadi la eegay.';

  @override
  String get translateReviewedSaved =>
      'Waa la eegay. Hadda waa la daabacaa karaa.';

  @override
  String get translateReviewedState => 'La eegay. Waa la daabacaa karaa.';

  @override
  String get translateNeedsReview => 'Lama eegin. Weli lama daabacaan karo.';

  @override
  String get translateOriginalChanged =>
      'Sheekada waa la beddelay ka dib eegistii. Mar kale akhri oo mar kale eeg.';

  @override
  String get translateRemove => 'Tirtir tarjumaadan';

  @override
  String get translateRemoveQuestion =>
      'Ma tirtirtaa turjumaaddan? Erayadeeda waa la tirtirayaa.';

  @override
  String get translateQuota =>
      'Xadka qorista bilaashka ah waa dhammaaday hadda. Waxba lama beddelin. Dib isku day mar dambe.';

  @override
  String get translateFailed =>
      'Buugga lama tarjumi karin. Waxba lama beddelin.';

  @override
  String get translateStopped => 'Waa la joojiyay. Waxba lama beddelin.';

  @override
  String get pdfOptionsTwoLanguagesHeading => 'Laba luqadood';

  @override
  String get pdfOptionsTwoLanguagesNote =>
      'Buugga laba-luqadood wuxuu ku daabacmaa A4, labada qoraalna waxay ka hooseeyaan sawirka.';

  @override
  String pdfOptionsOneLanguage(String language) {
    return '$language oo keliya';
  }

  @override
  String pdfOptionsTwoLanguages(String first, String second) {
    return '$first iyo $second';
  }

  @override
  String reviewVersionSaved(String when) {
    return 'La kaydiyay $when';
  }

  @override
  String get noDrafts => 'Sheeko dib-u-eegis sugaysa ma jirto.';

  @override
  String get moreStoryActions => 'Ficillo kale oo sheekada';

  @override
  String storyPageCount(int count) {
    return '$count bogag';
  }

  @override
  String get addFavorite => 'Ku dar kuwa la jecel yahay';

  @override
  String get removeFavorite => 'Ka saar kuwa la jecel yahay';

  @override
  String get manageCollections => 'Maamul ururinta';

  @override
  String seriesBookLabel(int number) {
    return 'Buugga $number';
  }

  @override
  String get continueStory => 'Sii wad sheekadan';

  @override
  String get moreOfThisStory => 'Sheekadan wax dheeraad ah';

  @override
  String moreOfThisStoryTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buug oo sheekadan ku jira',
      one: '1 buug oo sheekadan ku jira',
    );
    return '$_temp0';
  }

  @override
  String seriesContinuityTitle(int number, String title) {
    return 'Buugga $number kadib “$title”';
  }

  @override
  String get seriesContinuityIntro =>
      'Qaybahan buuggii hore waxaa loo sheegayaa qoraaga. Hakadi ama beddel wixii aadan rabin.';

  @override
  String get seriesPeopleHeading => 'Yaa soo noqda';

  @override
  String get seriesPlacesHeading => 'Halka ay ka dhacayso';

  @override
  String get seriesEventsHeading => 'Wixii hore u dhacay';

  @override
  String get seriesEventField => 'Wax dhacay';

  @override
  String collectionsHint(int max) {
    return 'Geli ilaa $max magac ururin, kuna kala saar hakad ama sadar cusub.';
  }

  @override
  String get collectionNames => 'Magacyada ururinta';

  @override
  String get collectionNamesHint => 'Waqtiga hurdada, Tacaburrada hawada';

  @override
  String get saveCollections => 'Kaydi ururinta';

  @override
  String tooManyCollections(int max) {
    return 'Isticmaal ugu badnaan $max ururin.';
  }

  @override
  String collectionNameTooLong(int max) {
    return 'Magac kasta oo ururin ahi ha ahaado $max xaraf ama ka yar.';
  }

  @override
  String get showLess => 'Muuji in yar';

  @override
  String allStoriesCount(int count) {
    return 'Dhammaan $count';
  }

  @override
  String get favoriteStories => 'Kuwa la jecel yahay';

  @override
  String get notReadStories => 'Aan weli la akhriyin';

  @override
  String get finishedStories => 'La dhammeeyay';

  @override
  String get noStoriesInFilter =>
      'Weli sheeko ku habboon kala-saarkan ma jirto.';

  @override
  String get noStoriesMatchSearch =>
      'Khaanaddan kuma jiro cinwaan raadintaas u dhigma.';

  @override
  String get generationCenterTitle => 'Xarunta samaynta maxalliga ah';

  @override
  String get generationCenterBody =>
      'Arag waxa hadda offline u shaqeeya oo si ammaan ah dib ugu celi codsiyada la kaydiyay ka hor samaynta.';

  @override
  String get openGenerationCenter => 'Fur xarunta samaynta';

  @override
  String get generationQueueTitle => 'Safka samaynta ee kaydsan';

  @override
  String get generationQueueEmpty =>
      'Codsi sheeko oo sugaya ama fashilmay ma jiro.';

  @override
  String get demoGeneratorStatus => 'Sameeyaha tijaabada offline';

  @override
  String get readyOffline => 'Offline ayuu diyaar yahay';

  @override
  String get ollamaStatus => 'Qaabka sheekada Ollama';

  @override
  String get comfyUiStatus => 'Sawirrada ComfyUI';

  @override
  String get notConnectedYet => 'Weli lama xirin';

  @override
  String get pcRequirementStatus =>
      'Tijaabadu way shaqaysaa marka PC-gu damsan yahay. Sheekooyinka AI-ga maxalliga ah waxay u baahan yihiin in PC-ga, buundadiisa iyo moodelkiisu shaqaynayaan; buugaagta kaydsan had iyo jeer offline ayay u furmaan.';

  @override
  String get generationQueued => 'Saf ku jira oo kaydsan';

  @override
  String get generationRunning => 'Hadda ayaa la samaynayaa';

  @override
  String get generationFailed =>
      'Isku daygu wuu fashilmay — si ammaan ah dib ugu celi';

  @override
  String get retryGeneration => 'Dib u samee';

  @override
  String get cancelGenerationTitle => 'Ma ka saartaa codsigan?';

  @override
  String get cancelGenerationBody =>
      'Codsiga sugaya waa laga saarayaa. Sheekooyinka hore loo kaydiyay waxba ma gaarayaan.';

  @override
  String get removeFromQueue => 'Ka saar safka';

  @override
  String get exportPdf => 'Keydi PDF';

  @override
  String get exportPdfDialogTitle => 'Sheekada PDF ahaan u keydi';

  @override
  String get exportingPdf => 'PDF ayaa la diyaarinayaa…';

  @override
  String get pdfSaved => 'PDF waa la keydiyay';

  @override
  String get pdfSaveCancelled => 'Keydinta PDF waa la joojiyay';

  @override
  String get pdfExportFailed => 'PDF lama keydin karin';

  @override
  String get exportPdfOptionsTitle => 'Doorashooyinka PDF';

  @override
  String includePhotoOnCover(String name) {
    return 'Ku dar sawirka $name daboolka';
  }

  @override
  String get exportPdfPhotoNotice =>
      'PDF-ka la kaydiyay sir kuma jiro oo app-ka wuu ka baxayaa.';

  @override
  String get pdfPreviewTitle => 'Hubi buugga';

  @override
  String pdfPreviewMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bog ayaan sawir lahayn',
      one: '1 bog ayaan sawir lahayn',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingPages(String pages) {
    return 'Boggaga: $pages';
  }

  @override
  String get pdfPreviewTextOnlyNote =>
      'Weli waad keydin kartaa buugga; boggagaas sawir ma yeelan doonaan.';

  @override
  String get pdfPreviewSaveTextOnly => 'Si kasta u keydi';

  @override
  String get pdfPreviewUnavailable =>
      'Muuqaalka lama tusi karin, laakiin PDF-ka waa diyaar in la keydiyo.';

  @override
  String pdfForHero(String name) {
    return 'loogu talagalay $name';
  }

  @override
  String pdfBelongsTo(String name) {
    return 'Buuggan waxaa iska leh $name';
  }

  @override
  String pdfMadeOn(String date) {
    return 'Waxaa la sameeyay $date';
  }

  @override
  String pdfPageBadge(int number, int total) {
    return 'Bogga $number ee $total';
  }

  @override
  String get pdfMoralHeading => 'Wadnaha sheekadan';

  @override
  String get pdfTheEnd => 'Dhammaad';

  @override
  String get pdfColoringBook => 'Buug midabayn';

  @override
  String get pdfColoringDrawHere => 'Halkan ku sawir sawirkaaga!';

  @override
  String get coloringBookTooltip => 'Samee buug midabayn';

  @override
  String get coloringBookDialogTitle => 'Buug midabayn';

  @override
  String get coloringBookExplain =>
      'Sawir kasta wuxuu noqonayaa xariijimo madow oo ku yaal warqad cad, diyaar u ah midabaynta.';

  @override
  String get coloringBookCaptions =>
      'Hoos ka daabac erayada sheekada sawir kasta';

  @override
  String get coloringBookMake => 'Samee';

  @override
  String coloringBookWorking(int done, int total) {
    return 'Waxaa la sawirayaa bogga $done ee $total…';
  }

  @override
  String get coloringBookFailed => 'Lama samayn karin buug midabayn';

  @override
  String get pdfVolumeContents => 'Tusmada';

  @override
  String pdfVolumeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sheeko',
      one: '1 sheeko',
    );
    return '$_temp0';
  }

  @override
  String pdfPreviewMissingInBook(String title, String pages) {
    return '$title: boggag $pages';
  }

  @override
  String get familyBookAction => 'Samee buugga qoyska';

  @override
  String get familyBookDialogTitle => 'Buugga qoyska';

  @override
  String get familyBookExplain =>
      'Buugaagta la ansixiyey ee ilmo kasta ku ururi hal PDF si aad u daabacdo ama u keydsato.';

  @override
  String get familyBookChosenHeading => 'Buugga ku jira, nidaamka';

  @override
  String get familyBookAvailableHeading =>
      'Buugaag la ansixiyey oo lagu dari karo';

  @override
  String get familyBookNoBooks =>
      'Weli ma jiraan buugaag la ansixiyey. Qabyada lama darayo marnaba.';

  @override
  String familyBookChosenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buug ayaa la doortay',
      one: '1 buug ayaa la doortay',
      zero: 'Dooro ugu yaraan hal buug',
    );
    return '$_temp0';
  }

  @override
  String get familyBookTitleLabel => 'Cinwaanka buugga qoyska';

  @override
  String get familyBookDefaultTitle => 'Buuggeenna qoyska';

  @override
  String get familyBookDedicationLabel => 'Hadiyad (ikhtiyaari)';

  @override
  String get familyBookPhotos =>
      'Ku daabac sawirka ilmo kasta bogga ugu horreeya ee sheekadiisa';

  @override
  String familyBookLimit(int max) {
    return 'Buugga qoysku wuxuu qaadaa ilaa $max buug, si faylku ugu yaraado qalabkan.';
  }

  @override
  String familyBookTooLong(int max) {
    return 'Buugaagtan isku darkood aad bay u dheer yihiin. Buugga qoysku wuxuu qaadaa ilaa $max bog oo sheeko ah.';
  }

  @override
  String get familyBookMoveUp => 'Kor u dhaaf';

  @override
  String get familyBookMoveDown => 'Hoos u dhaaf';

  @override
  String get familyBookRemove => 'Ka saar buugga';

  @override
  String get familyBookAdd => 'Ku dar buugga';

  @override
  String get familyBookMake => 'Samee buugga';

  @override
  String familyBookWorking(int current, int total) {
    return 'Waxaa la darayaa buugga $current ee $total…';
  }

  @override
  String get familyBookFailed => 'Lama samayn karin buugga qoyska';

  @override
  String get familyBookTooBig =>
      'Buugga dhammaaday aad buu u dheeraan lahaa. Dooro buugaag yar.';

  @override
  String get pdfQuestionsHeading => 'Aan ka sheekaysanno sheekada';

  @override
  String get pdfQuestionFavourite => 'Qaybtee sheekada ayaad ugu jeceshahay?';

  @override
  String get pdfQuestionKind =>
      'Yaa naxariis leh ama geesi ahaa sheekadan, maxayna sameeyeen?';

  @override
  String pdfQuestionFeeling(String name) {
    return 'Sidee ayaad u malaynaysaa inuu $name dareemay dhammaadka?';
  }

  @override
  String get pdfQuestionYou =>
      'Maxaad samayn lahayd haddii aad sheekada ku jirtay?';

  @override
  String get pdfActivityHeading => 'Bogga sheekadayda';

  @override
  String get pdfActivityDraw => 'Sawir qaybta aad ugu jeceshahay';

  @override
  String get pdfActivityWord => 'Ereygayga ugu jecel sheekada';

  @override
  String get pdfActivityRemember => 'Hal shay oo aan xusuusan doono';

  @override
  String get pdfCertificateHeading => 'Shahaadada akhriska';

  @override
  String pdfCertificateBody(String title) {
    return 'wuxuu akhriyay \"$title\" bogga koowaad ilaa kan ugu dambeeya. Aad bay u fiicantahay!';
  }

  @override
  String get pdfCertificateDate => 'Taariikhda';

  @override
  String get pdfCertificateSigned => 'Saxiixa';

  @override
  String get pdfOptionsCoverHeading => 'Daboolka';

  @override
  String pdfOptionsShowHeroOnCover(String name) {
    return 'Daboolka ku qor \"loogu talagalay $name\"';
  }

  @override
  String get pdfOptionsDedicationLabel =>
      'Farriin loogu talagalay bogga hadiyadda';

  @override
  String get pdfOptionsDedicationHint => 'Tusaale: Jacayl, Ayeeyo';

  @override
  String get pdfOptionsShowDate => 'Muuji taariikhda';

  @override
  String get pdfOptionsPagesHeading => 'Boggag dheeraad ah';

  @override
  String get pdfOptionsQuestions => 'Su\'aalo laga sheekeysto';

  @override
  String get pdfOptionsActivity => 'Bogga hawsha';

  @override
  String get pdfOptionsCertificate => 'Shahaadada akhriska';

  @override
  String get pdfOptionsOnlyThisBook =>
      'Doorashooyinkan waxay u gaar yihiin PDF-kan. Sheekada ma isbeddesho.';

  @override
  String get pdfOptionsLayoutHeading => 'Qaabka bogagga';

  @override
  String get pdfLayoutClassic => 'Caadi';

  @override
  String get pdfLayoutFullArt => 'Sawir buuxa';

  @override
  String get pdfLayoutSpread => 'Bog dhinac jiifa';

  @override
  String get pdfLayoutBedtime => 'Habeenka';

  @override
  String get pdfLayoutLowInk => 'Khad yar';

  @override
  String get pdfOptionsMoreHeading => 'Doorashooyin kale oo daabacaad';

  @override
  String get pdfOptionsPaperHeading => 'Warqad';

  @override
  String get pdfPaperA4 => 'A4';

  @override
  String get pdfPaperA5 => 'A5';

  @override
  String get pdfPaperSquare => 'Labajibbaar';

  @override
  String get pdfOptionsTextSizeHeading => 'Cabbirka qoraalka';

  @override
  String get pdfTextSizeSmall => 'Yar';

  @override
  String get pdfTextSizeMedium => 'Dhexe';

  @override
  String get pdfTextSizeLarge => 'Weyn';

  @override
  String get pdfOptionsBooklet => 'Buug yar oo la laabay';

  @override
  String get pdfOptionsBookletHint =>
      'Si aad buug yar u daabacdo: ka daabac labada dhinac, ka rog geeska gaaban, kadibna badhkii ka laab. Laba bog ayaa wada deggan warqad kasta, sidaas darteed bogagga A5 waxay u baahan yihiin warqad A4.';

  @override
  String get pdfOptionsBookletNotWithSpread =>
      'Lama heli karo qaabka bogga dhinac jiifa.';

  @override
  String get pdfOptionsFileHeading => 'Faylka';

  @override
  String get pdfFileBest => 'Ugu fiican daabacaadda';

  @override
  String get pdfFileSmaller => 'Fayl yar';

  @override
  String get narrationSettings => 'Dejinta akhrinta codka';

  @override
  String get narrationSpeed => 'Xawaaraha akhrinta';

  @override
  String get slowSpeed => 'Gaabis';

  @override
  String get normalSpeed => 'Caadi';

  @override
  String get fastSpeed => 'Degdeg';

  @override
  String get narrationScope => 'Kor u akhri';

  @override
  String get currentPage => 'Bogga hadda';

  @override
  String get remainingStory => 'Boggan ilaa dhammaadka';

  @override
  String get applyNarrationSettings => 'Dhaqan geli';

  @override
  String get sleepTimer => 'Waqtiga hurdada';

  @override
  String get sleepTimerOff => 'Damin';

  @override
  String sleepTimerMinutes(int minutes) {
    return '$minutes daqiiqo';
  }

  @override
  String sleepTimerRemaining(int minutes) {
    return 'Akhrisku wuxuu joogsan doonaa qiyaastii $minutes daqiiqo.';
  }

  @override
  String get readTogetherTitle => 'Aan wada akhrino';

  @override
  String get takeTurnsLabel => 'Isu beddel akhriska';

  @override
  String get takeTurnsHint =>
      'Codku wuxuu akhriyaa hal bog, kaddib adigu bogga xiga.';

  @override
  String get autoTurnLabel => 'Bogagu iskood u rogmo';

  @override
  String get autoTurnHint =>
      'Marka bog hadhow loo akhriyo, buuggu wuxuu u rogmaa bogga xiga.';

  @override
  String get ambienceTitle => 'Cod hoose oo gadaal ka socda';

  @override
  String get ambienceOff => 'Damin';

  @override
  String get ambienceRain => 'Roob';

  @override
  String get ambienceWaves => 'Mawjado';

  @override
  String get ambienceSoft => 'Muusig jilicsan';

  @override
  String get yourTurnTitle => 'Waa jeedkaaga';

  @override
  String get yourTurnGoOn => 'Sii wad';

  @override
  String get yourTurnAnnouncement =>
      'Waa jeedkaaga inaad akhrido bogga. Taabo Sii wad marka aad dhammayso.';

  @override
  String get kingdomStyleTitle => 'Muuqaalkayga';

  @override
  String kingdomStyleBody(String name) {
    return 'Dooro muuqaalka iyo calaamadda uu jecel yahay $name. Muuqaalku wuxuu beddelaa app-ka oo dhan, sheekooyinka la dhammeeyana waxay furaan kuwo cusub.';
  }

  @override
  String kingdomStyleSaved(String name) {
    return 'Qaabka boqortooyada waa loo keydiyay $name';
  }

  @override
  String get kingdomCastle => 'Qalcad';

  @override
  String get castleClassicTowers => 'Munaarado hore';

  @override
  String get castleRoundDomes => 'Qubado wareegsan';

  @override
  String get castleCrystalSpires => 'Fiiqyo dhalaalaya';

  @override
  String get castleForestTreehouse => 'Guri geed oo kaynta ku yaal';

  @override
  String get kingdomAvatarFrame => 'Qaybta sawirka';

  @override
  String get avatarFrameNone => 'Goobaabin fudud';

  @override
  String get avatarFrameStars => 'Xiddigo';

  @override
  String get avatarFrameHearts => 'Wadnayaal';

  @override
  String get avatarFrameLaurel => 'Taaj caleemo ah';

  @override
  String get kingdomBackdrop => 'Muuqaal';

  @override
  String get backdropNightSky => 'Cirka habeenkii';

  @override
  String get backdropMeadow => 'Doog cagaaran';

  @override
  String get backdropOcean => 'Badweyn';

  @override
  String get backdropSunset => 'Qorrax dhac';

  @override
  String get backdropCandy => 'Nacnac';

  @override
  String get backdropDesert => 'Lamadegaan';

  @override
  String get backdropSnow => 'Baraf';

  @override
  String get backdropJungle => 'Kaynta dinosaur';

  @override
  String get backdropVolcano => 'Foolkaano';

  @override
  String get backdropSpace => 'Hawada sare';

  @override
  String get backdropCastle => 'Qalcadda boqorka';

  @override
  String get backdropRainbow => 'Qaanso roobaad';

  @override
  String themeStoriesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sheeko oo kale',
      one: '1 sheeko oo kale',
    );
    return '$_temp0';
  }

  @override
  String themeLocked(String stories, String theme) {
    return 'Akhri $stories si aad ugu guulaysato $theme';
  }

  @override
  String themeWon(String theme) {
    return 'Muuqaal cusub oo app-ka ah: $theme';
  }

  @override
  String get kingdomSymbol => 'Calaamadda la jecel yahay';

  @override
  String get symbolStar => 'Xiddig';

  @override
  String get symbolRocket => 'Gantaal';

  @override
  String get symbolCrown => 'Taaj';

  @override
  String get symbolButterfly => 'Balanbaalis';

  @override
  String get symbolDragon => 'Masduulaa';

  @override
  String get symbolFlower => 'Ubax';

  @override
  String get symbolFootball => 'Kubbadda cagta';

  @override
  String get symbolMusic => 'Muusik';

  @override
  String get symbolBook => 'Buug';

  @override
  String get symbolPaw => 'Cago xayawaan';

  @override
  String get symbolRainbow => 'Qaanso roobaad';

  @override
  String get symbolSparkles => 'Dhalaal';

  @override
  String get readingComfortTitle => 'Raaxada akhriska';

  @override
  String readingComfortBody(String name) {
    return 'Dooro sida bogagga sheekada u muuqdaan marka $name akhrinayo.';
  }

  @override
  String get readerTextSize => 'Cabbirka qoraalka';

  @override
  String get textSizeSmall => 'Yar';

  @override
  String get textSizeMedium => 'Dhexdhexaad';

  @override
  String get textSizeLarge => 'Weyn';

  @override
  String get textSizeExtraLarge => 'Aad u weyn';

  @override
  String get easyReadingFont => 'Far akhris fudud';

  @override
  String get easyReadingFontHint =>
      'Waxay isticmaashaa xarfo loo sameeyay tababarka akhriska ee sheekooyinka Ingiriisiga, Iswidhishka iyo Soomaaliga. Sheekooyinka Carabiga waxay sii haystaan xarfahooda caadiga ah.';

  @override
  String readingComfortSaved(String name) {
    return 'Raaxada akhriska ee $name waa la kaydiyay';
  }

  @override
  String get bedtimeMode => 'Habka waqtiga hurdada';

  @override
  String get turnOffBedtimeMode => 'Dami habka waqtiga hurdada';

  @override
  String get hideReaderControls => 'Qari badhamada';

  @override
  String get showReaderControls => 'Muuji badhamada';

  @override
  String get zoomPicture => 'Weyni sawirka';

  @override
  String get choosePage => 'Dooro bog';

  @override
  String bedtimeSleepTimerApplied(int minutes) {
    return 'Habka waqtiga hurdada wuxuu dejiyay saacad hurdo $minutes daqiiqo ah.';
  }

  @override
  String get readingBadgesTitle => 'Calaamadaha akhriska';

  @override
  String readingBadgesBody(String name) {
    return 'Calaamadaha $name ku helo dhammaystirka sheekooyinka. Ma leh tiro-maalmeed ama himilo maalinle.';
  }

  @override
  String storiesFinished(int count) {
    return 'Sheekooyinka la dhammeeyay: $count';
  }

  @override
  String get badgeFirstStory => 'Sheekada koowaad';

  @override
  String get badgeFiveStories => 'Shan sheeko';

  @override
  String get badgeTenStories => 'Toban sheeko';

  @override
  String get badgeTwentyFiveStories => 'Shan iyo labaatan sheeko';

  @override
  String badgeEarned(String badge) {
    return 'Calaamad cusub: $badge';
  }

  @override
  String nextBadgeProgress(int count, String badge) {
    return 'Waxaa hadhay $count inta lagu gaarayo $badge.';
  }

  @override
  String get allBadgesEarned =>
      'Dhammaan calaamadaha waa la helay. Akhris cajiib ah!';

  @override
  String get sceneryTitle => 'Muuqaalka';

  @override
  String get sceneryNone => 'Muuqaal la\'aan';

  @override
  String get sceneryHills => 'Dooxada dinosaurka';

  @override
  String get sceneryClouds => 'Qalcadda daruuraha';

  @override
  String get sceneryLanterns => 'Beerta faynuusta';

  @override
  String get sceneryAurora => 'Cirka gantaalka';

  @override
  String sceneryNext(String scenery) {
    return 'Xiga ee la guuleysanayo: $scenery';
  }

  @override
  String sceneryLocked(String scenery) {
    return '$scenery, wali lama guuleysan';
  }

  @override
  String get storyFinishedTitle => 'Sheekadii way dhammaatay!';

  @override
  String sceneryWon(String scenery) {
    return 'Muuqaal cusub oo la helay: $scenery';
  }

  @override
  String storiesToNextTrophy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sheeko ayaa ka hartay abaalmarinta xigta!',
      one: 'Hal sheeko ayaa ka hartay abaalmarinta xigta!',
    );
    return '$_temp0';
  }

  @override
  String get shareStoryFile => 'Kaydi faylka sheekada';

  @override
  String get storyFileNotice =>
      'Faylka sheekada waxaa lagu sirgaliyay erayga sirtan. Sawirrada buugga waa ku jiraan; sawirka ilmaha iyo sawirka geesiga marnaba lama darin.';

  @override
  String get createStoryPasswordTitle => 'Samee eray sir oo faylka sheekada';

  @override
  String get enterStoryPasswordTitle => 'Geli erayga sirta ee faylka sheekada';

  @override
  String get storyFilePassword => 'Erayga sirta ee faylka sheekada';

  @override
  String get confirmStoryFilePassword =>
      'Xaqiiji erayga sirta ee faylka sheekada';

  @override
  String get storyFilePasswordMismatch =>
      'Erayada sirta ee faylka sheekada isku mid ma aha.';

  @override
  String get saveStoryFileDialogTitle =>
      'Kaydi sheekada sirgaxan ee Iam - hero';

  @override
  String get storyFileSaved => 'Faylka sheekada sirgaxan waa la kaydiyay';

  @override
  String get storyFileSaveCancelled =>
      'Kaydinta faylka sheekada waa la joojiyay';

  @override
  String get importStoryFile => 'Soo deji faylka sheekada';

  @override
  String get importStoryTitle => 'Ma soo dejinaysaa sheekadan?';

  @override
  String importStoryPages(int count) {
    return 'Bogag: $count';
  }

  @override
  String importStoryHero(String name) {
    return 'Halyeyga faylka: $name';
  }

  @override
  String get importStoryChooseProfile => 'Sheekada ku dar';

  @override
  String get importStoryAction => 'Soo deji sheekada';

  @override
  String storyImported(String title) {
    return 'Sheekada waa la soo dejiyay: $title';
  }

  @override
  String get storyAlreadyOnDevice =>
      'Sheekadan mar hore waa ku jirtaa qalabkan.';

  @override
  String get importStoryNeedsProfile =>
      'Ku dar bog halyey ka hor inta aad sheeko soo dejin.';

  @override
  String get storyFileWrongPassword =>
      'Erayga sirta waa khalad ama faylka sheekada waa la beddelay.';

  @override
  String get storyFileInvalid =>
      'Kani ma aha fayl sheeko Iam - hero oo la taageero.';

  @override
  String get storyFileTooLarge =>
      'Faylkan sheekada aad buu u weyn yahay in si ammaan ah loo furo.';

  @override
  String get storyFileReadFailed =>
      'Faylka sheekada la doortay lama akhrin karin.';

  @override
  String get storyFileFailed =>
      'Hawsha faylka sheekada lama dhammaystiri karin.';

  @override
  String get storyFileNewerVersion =>
      'Faylkan sheekada waxaa sameeyay nooc app ah oo ka cusub kan.';

  @override
  String get aiConnectionTitle => 'Xiriirka AI-ga';

  @override
  String get aiConnectionBody =>
      'Dooro in sheekooyinka cusub ka yimaadaan tusaalaha offline mise AI-ga ku shaqeeya PC-ga qoyska.';

  @override
  String get aiConnectionParentNotice =>
      'Xakamayntanu waxay u gaar tahay waalidiinta oo keliya. Carruurtu waligood ma arkaan cinwaanka PC-ga ama xiriirinta.';

  @override
  String get storyGeneratorMode => 'Abuuraha sheekada';

  @override
  String get demoGeneratorMode => 'Tijaabo · tusaale offline';

  @override
  String get localAiGeneratorMode => 'AI maxalli ah oo PC-ga ku jira';

  @override
  String get storyGeneratorModeSaved =>
      'Abuuraha sheekada waa la cusboonaysiiyay';

  @override
  String get bridgeAddress => 'Cinwaanka buundada PC-ga';

  @override
  String get bridgeAddressHint => 'http://127.0.0.1:8765';

  @override
  String get bridgeAddressInvalid =>
      'Geli cinwaan buuxa, tusaale http://192.168.1.20:8765.';

  @override
  String get saveBridgeAddress => 'Kaydi cinwaanka';

  @override
  String get bridgeAddressSaved => 'Cinwaanka buundada PC-ga waa la kaydiyay';

  @override
  String get testBridgeConnection => 'Tijaabi xiriirka';

  @override
  String bridgeReachable(String version) {
    return 'Buundada PC-gu way jawaabtay. Nooca $version.';
  }

  @override
  String get bridgeStatusReady => 'Diyaar';

  @override
  String get bridgeStatusUnavailable => 'Lama helo';

  @override
  String get bridgeLibraryStatus => 'Maktabadda sheekooyinka PC-ga';

  @override
  String get pairWithPc => 'Ku xir PC-ga';

  @override
  String get pairDeviceTitle => 'Xir qalabkan';

  @override
  String get pairDeviceBody =>
      'Eeg shaashadda PC-ga: waxay muujinaysaa koodh 6 lambar ah muddo laba daqiiqo ah. Halkan ku qor koodhka iyo magac qalabkan.';

  @override
  String get pairingCode => 'Koodhka 6-da lambar ee PC-ga';

  @override
  String get pairingCodeInvalid => 'Geli lixda lambar ee PC-ga lagu muujiyay.';

  @override
  String get pairedDeviceNameLabel => 'Magaca qalabkan';

  @override
  String get pairedDeviceNameHint => 'Tabletka qoyska';

  @override
  String pairedDeviceNameInvalid(int max) {
    return 'Geli magac aan ka badnayn $max xaraf.';
  }

  @override
  String get confirmPairing => 'Xir qalabka';

  @override
  String get devicePaired => 'Qalabka waa lagu xiray PC-ga';

  @override
  String devicePairedAs(String name) {
    return 'Lagu xiray PC-ga magaca $name';
  }

  @override
  String get deviceNotPaired => 'Qalabkan weli lagama xirin PC-ga.';

  @override
  String get forgetPairedDevice => 'Iloow qalabkan';

  @override
  String get forgetPairedDeviceTitle => 'Ma illoobaysaa xiriirintan?';

  @override
  String get forgetPairedDeviceBody =>
      'Qalabkani wuu joojinayaa isticmaalka PC-ga ilaa mar kale la xiro. Sidoo kale PC-ga ka saar haddii aanad rabin inuu liiska ku sii jiro.';

  @override
  String get pairedDeviceForgotten => 'Xiriirinta waa laga saaray qalabkan';

  @override
  String get pairedDevicesTitle => 'Qalabka lagu xiray PC-ga';

  @override
  String get pairedDevicesBody =>
      'Wax kasta oo halkan ku qoran wuu gaari karaa PC-ga. Haddii aad mid ka saarto waa inuu mar kale xirmo.';

  @override
  String get pairedDevicesEmpty => 'PC-gu ma liisgareeyo qalab xiran.';

  @override
  String pairedDeviceThisDevice(String name) {
    return '$name · qalabkan';
  }

  @override
  String pairedDeviceSince(String date) {
    return 'Waa la xiray $date';
  }

  @override
  String pairedDeviceLastSeen(String date) {
    return 'Markii ugu dambeysay $date';
  }

  @override
  String get pairedDeviceNeverSeen => 'Lama isticmaalin tan iyo xiriirintii';

  @override
  String get removePairedDevice => 'Ka saar';

  @override
  String removePairedDeviceTitle(String name) {
    return 'Ma ka saaraysaa $name?';
  }

  @override
  String get removePairedDeviceBody =>
      'Qalabkaasi isla markiiba wuu waayayaa gelitaanka PC-ga. Wuxuu mar kale ku xiran karaa lambar cusub.';

  @override
  String pairedDeviceRemoved(String name) {
    return '$name mar dambe ma gaari karo PC-ga';
  }

  @override
  String get openAiConnectionSettings => 'Fur goobaha xiriirka AI-ga';

  @override
  String get localAiModeNotice =>
      'Sheekooyinka waxaa qora AI-ga PC-ga qoyska. PC-ga, buundadiisa iyo moodelkiisu waa inay shaqaynayaan.';

  @override
  String get localAiSubmitting => 'Codsiga waxaa loo dirayaa PC-ga…';

  @override
  String get localAiQueued => 'Sugaya in PC-gu bilaabo.';

  @override
  String localAiQueuedPosition(int position) {
    return 'Sugaya PC-ga · kaalinta $position safka.';
  }

  @override
  String get localAiWriting => 'PC-gu wuxuu qorayaa sheekada…';

  @override
  String get localAiChecking => 'Waxaa la hubinayaa bogagga dhammaaday…';

  @override
  String get bridgeUnreachable =>
      'PC-gu ma jawaabin. Hubi in buundadu shaqaynayso iyo in cinwaanku sax yahay.';

  @override
  String get bridgeBlockedByBrowser =>
      'Browser-ku uma oggolaan boggan inuu la xiriiro PC-ga. PC-ga laftiisa, ama qalab Tailscale ku shaqeeyo, fur dejinta bogga ee browser-ka, u deji \"Local network access\" Oggolow, kadibna dib u kici bogga. Haddii ay weli fashilanto, hubi in buundadu shaqaynayso iyo in cinwaanku sax yahay.';

  @override
  String get bridgeTimedOut =>
      'PC-gu wuxuu qaatay waqti aad u dheer inuu jawaabo.';

  @override
  String get bridgeNotPaired =>
      'Qalabkan ku xir PC-ga ka hor inta aanad sheeko halkaas ka samayn.';

  @override
  String get bridgeUnauthorized =>
      'PC-gu wuu diiday qalabkan. Mar kale ku xir.';

  @override
  String get bridgeRateLimited =>
      'Codsiyo xiriirin ah oo aad u badan. Sug daqiiqad kadibna isku day.';

  @override
  String get bridgePairingNotFound =>
      'Xiriirintaas hadda ma sugayso. Mid cusub bilow.';

  @override
  String get bridgePairingExpired =>
      'Koodhku wuu dhacay. PC-ga ka codso mid cusub.';

  @override
  String get bridgeInvalidPairingCode =>
      'Koodhkaas sax ma aha. Shan koodh oo khaldan ayaa xiriirinta joojinaysa.';

  @override
  String get bridgeInvalidRequest => 'PC-gu wuu diiday codsigan sheeko.';

  @override
  String get bridgeDeviceNotFound => 'PC-gu mar dambe ma yaqaano qalabkaas.';

  @override
  String get bridgeCannotRemoveThisDevice =>
      'Isticmaal “Iloow qalabkan” si aad xiriirinta uga jarto qalabkan.';

  @override
  String get bridgeJobNotFound => 'PC-gu hadda ma garanayo codsigan sheeko.';

  @override
  String get bridgeGenerationFailed =>
      'PC-gu ma dhammaystiri karin sheekada. Waxba lama kaydin.';

  @override
  String get bridgeGenerationCancelled =>
      'Samaynta sheekada waa la joojiyay. Waxba lama kaydin.';

  @override
  String get bridgeInvalidResponse =>
      'PC-gu wuxuu ku jawaabay wax uusan app-ku akhrin karin.';

  @override
  String get bridgeProblem => 'Buundada PC-gu waxay soo sheegtay dhibaato.';

  @override
  String get bridgeStoryNotFound => 'PC-gu hadda ma haysto sheekadan.';

  @override
  String get librarySyncTitle => 'Maktabad sheeko offline ah';

  @override
  String get librarySyncBody =>
      'Sheekooyinka qoyska ka soo dejiso PC-ga qalabkan si loo akhriyi karo xataa marka PC-gu damsan yahay.';

  @override
  String get syncNow => 'Isku hab hadda';

  @override
  String get librarySyncRunning => 'Waa la isku habaynayaa PC-ga…';

  @override
  String get librarySyncNever => 'Qalabkan weli lama isku habayn PC-ga.';

  @override
  String librarySyncLastRun(String moment) {
    return 'Isku habaynta ugu dambeysay: $moment';
  }

  @override
  String librarySyncResult(int added, int updated, int removed) {
    return '$added cusub · $updated cusboonaysiiyay · $removed laga saaray';
  }

  @override
  String get librarySyncUpToDate => 'Qalabkan horeba wuu la mid yahay PC-ga.';

  @override
  String get librarySyncPendingProfilesTitle => 'Sugaya bogga halyeeyga';

  @override
  String librarySyncPendingProfile(int count, String name) {
    return '$count sheeko oo $name leeyahay waxay ku hadhayaan PC-ga: qalabkan bog uma laha ilmahaas.';
  }

  @override
  String get librarySyncPendingProfilesBody =>
      'Bogga ilmaha wuxuu ka tirsan yahay qalabkii lagu abuuray. Halkan ku soo celi kaydka qalabkaas, ama sheekooyin ilmahaas u samee qalabkan, markaas sheekooyinkiisana way isku habayn doonaan.';

  @override
  String get removedStoriesTitle => 'Sheekooyin laga saaray qalabkan';

  @override
  String removedStoriesBody(int count) {
    return '$count sheeko waxaa laga saaray oo keliya qalabkan. Weli waxay ku jiraan PC-ga, isku habayntuna kama soo dejinayso ilaa aad codsato.';
  }

  @override
  String get redownloadRemovedStories => 'Mar kale soo dejiso';

  @override
  String get redownloadRemovedStoriesDone =>
      'Isku habaynta soo socota ayaa sheekooyinkaas soo celinaysa';

  @override
  String get deleteBridgeStoryTitle => 'Xagee sheekada laga tirtirayo?';

  @override
  String get deleteBridgeStoryBody =>
      'Sheekadan waxay sidoo kale ku jirtaa maktabadda PC-ga qoyska, sidaas darteed laba dooro oo kala duwan ayaa jira.';

  @override
  String get removeStoryFromDevice => 'Ka saar qalabkan';

  @override
  String get removeStoryFromDeviceDetail =>
      'Waxay tirtiraysaa nuqulka halkan. Sheekadu waxay ku sii jirtaa PC-ga, qalabkanna mar dambe kama soo dejinayo ilaa aad codsato.';

  @override
  String get deleteStoryEverywhere => 'Meel kasta ka tirtir';

  @override
  String get deleteStoryEverywhereDetail =>
      'Waxay sheekada ka tirtiraysaa PC-ga iyo qalab kasta oo qoyska. Lama noqon karo, PC-guna waa inuu la xiriirayo.';

  @override
  String get storyRemovedFromDevice => 'Sheekada waa laga saaray qalabkan';

  @override
  String get storyDeletedEverywhere =>
      'Sheekada waa laga tirtiray PC-ga iyo qalab kasta';

  @override
  String get storyAlreadyDeletedEverywhere =>
      'Sheekadaas horeba waa loo tirtiray qoyska oo dhan';

  @override
  String get close => 'Xir';

  @override
  String get illustrateStory => 'Sawirro u samee sheekadan';

  @override
  String get illustrateStoryTitle => 'Ma sawirro u samaynaysaa sheekadan?';

  @override
  String get illustrateStoryBody =>
      'PC-ga qoyska wuxuu bog kasta u sawiraa hal sawir. Bog kasta waxay qaadataa dhowr daqiiqo, sidaas darteed PC-ga sii shid ilaa uu dhammaysto. Waqti kasta waad joojin kartaa, sawirradii diyaar noqday na way sii hadhayaan.';

  @override
  String get startIllustrating => 'Samee sawirrada';

  @override
  String get stopIllustrating => 'Jooji';

  @override
  String get illustrationsSendingPhoto =>
      'Sawirka halyeeyga waxaa loo dirayaa PC-ga…';

  @override
  String get illustrationsSubmitting =>
      'PC-ga waxaa laga codsanayaa inuu sawirka bilaabo…';

  @override
  String get illustrationsDrawingAny => 'PC-gu wuxuu sawirayaa sawirrada…';

  @override
  String illustrationsDrawing(int done, int total) {
    return 'Waxaa la sawirayaa sawirka $done ee $total…';
  }

  @override
  String get illustrationsDownloading =>
      'Sawirrada dhammaaday waxaa loo soo dejinayaa qalabkan…';

  @override
  String illustrationsReady(int count) {
    return '$count sawir diyaar bay yihiin.';
  }

  @override
  String illustrationsPartlyReady(int done, int total) {
    return '$done sawir oo $total ah diyaar bay yihiin. PC-gu ma sawiri karin kuwa kale.';
  }

  @override
  String get illustrationsNoneDrawn => 'PC-gu sawir midna ma sawiri karin.';

  @override
  String get illustrationsAlreadyDone =>
      'Bog kastaa horeba wuxuu leeyahay sawirkiisa.';

  @override
  String get illustrationsStopped =>
      'Sawirku waa istaagay. Sawirradii dhammaaday way sii hadhayaan.';

  @override
  String illustrationsNotFetched(int count) {
    return '$count sawir lama soo dejin karin qalabkan.';
  }

  @override
  String get referencePhotoSkipped =>
      'Sawirka halyeeyga lama isticmaali karin, sidaas darteed wejiyada sawirrada ku jira kuwiisa ma aha.';

  @override
  String librarySyncPictures(int count) {
    return '$count sawir cusub';
  }

  @override
  String get bridgeProfileNotFound => 'PC-gu weli ma garanayo ilmahan.';

  @override
  String get bridgePhotoTooLarge => 'Sawirkaas aad buu u weyn yahay PC-ga.';

  @override
  String get bridgeUnsupportedImage =>
      'PC-gu wuxuu keliya isticmaali karaa sawir JPEG ama PNG ah.';

  @override
  String get bridgeIllustrationNotFound => 'PC-gu hadda ma haysto sawirkaas.';

  @override
  String get bridgeIllustrationNotReady => 'Sawirkaas weli lama samayn.';

  @override
  String get heroSheetTitle => 'Sida geesiga loo sawiro';

  @override
  String get heroSheetIntro =>
      'PC-gu hal mar buu akhriyaa sawirka ilmahan, sheeko kastana wuxuu ku sawiraa geesi isku mid ah. Adigaa go\'aaminaya waxa uu geesigu had iyo jeer xidho iyo waxa uu wato.';

  @override
  String get heroSheetReadFromPhoto => 'Sawirka laga akhriyay';

  @override
  String get heroSheetHair => 'Timaha';

  @override
  String get heroSheetSkinTone => 'Midabka maqaarka';

  @override
  String get heroSheetEyeColor => 'Indhaha';

  @override
  String get heroSheetNotReadYet => 'PC-gu weli ma akhrin sawirkan.';

  @override
  String get heroSheetOutfit => 'Had iyo jeer wuxuu xidhaa';

  @override
  String get heroSheetProp => 'Had iyo jeer wuxuu wataa';

  @override
  String get heroSheetWardrobeHelper =>
      'Weedh gaaban oo Ingiriisi ah, maxaa yeelay moodalka sawiridda wuxuu akhriyaa Ingiriisi.';

  @override
  String get heroSheetReadAgain => 'Mar kale ka akhri sawirka';

  @override
  String get heroSheetRereadDone => 'PC-gu mar kale ayuu akhriyay sawirka.';

  @override
  String get heroSheetRereadPending =>
      'PC-gu waa mashquul. Wuxuu dhawaan mar kale akhrinayaa sawirka.';

  @override
  String get heroSheetRereadFailed => 'PC-gu ma akhrin karin sawirka mar kale.';

  @override
  String get heroSheetSaveFailed =>
      'Waxa geesigu xidho lagu kaydin waayay PC-ga.';

  @override
  String get heroSheetUnavailable =>
      'PC-gu ma jawaabin, sidaas darteed muuqaalka geesiga lama tusayo.';

  @override
  String get settingsSubtitle =>
      'Wax kasta oo waalidku uu ka go\'aamiyo qalabkan.';

  @override
  String get settingsFamilyTitle => 'Qoyska';

  @override
  String get settingsFamilyBody =>
      'Halyeeyada qalabkan iyo luqadda uu appku ku hadlo.';

  @override
  String get familyPeopleTitle => 'Dadka sheekooyinka ku jira';

  @override
  String familyPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count qof',
      one: '1 qof',
      zero: 'Qofna lama kaydin',
    );
    return '$_temp0';
  }

  @override
  String get familyPeopleBody =>
      'Hooyo, aabo, walaalo, awoowayaal iyo saaxiibbo ku jiri kara sheeko. Sawirrada waxay ku sii jiraan qalabkan.';

  @override
  String get familyPeopleEmptyTitle => 'Qofna lama kaydin';

  @override
  String get familyPeopleEmptyBody =>
      'Ku dar dadka sheekadu ka mid noqon karto.';

  @override
  String get addFamilyMember => 'Ku dar qof';

  @override
  String get editFamilyMember => 'Wax ka beddel qofka';

  @override
  String get familyMemberName => 'Magac';

  @override
  String get familyMemberNameRequired => 'Geli magac.';

  @override
  String get familyMemberRole => 'Waa kuma?';

  @override
  String get familyRoleMother => 'Hooyo';

  @override
  String get familyRoleFather => 'Aabo';

  @override
  String get familyRoleSister => 'Walaasha';

  @override
  String get familyRoleBrother => 'Walaalka';

  @override
  String get familyRoleGrandmother => 'Ayeeyo';

  @override
  String get familyRoleGrandfather => 'Awoowe';

  @override
  String get familyRoleFriend => 'Saaxiib';

  @override
  String get familyRoleOther => 'Qof kale';

  @override
  String get familyMemberLooks => 'Sidee u eg yahay? (ikhtiyaar)';

  @override
  String get familyMemberLooksHint => 'Timo, muraayad, shaal';

  @override
  String get familyMemberPhotoNote =>
      'Sawirku wuxuu ku sii jiraa qalabkan. Waxaa loo diraa in sheeko lagu sawiro oo keliya marka aad oggolaato mar kasta.';

  @override
  String get familyMemberSave => 'Kaydi';

  @override
  String familyMemberDeleteTitle(String name) {
    return 'Tirtir $name?';
  }

  @override
  String get familyMemberDeleteBody => 'Sawirkiisa waa laga saaraa qalabkan.';

  @override
  String familyMemberLimit(int count) {
    return 'Waxaad kaydin kartaa ugu badnaan $count qof.';
  }

  @override
  String get familyMemberSaveFailed => 'Lama kaydin karo. Isku day mar kale.';

  @override
  String get settingsReadingTitle => 'Akhriska';

  @override
  String get settingsReadingBody =>
      'Sida boggagga sheekada u muuqdaan iyo sida kor loogu akhriyo.';

  @override
  String get settingsPcTitle => 'PC-ga';

  @override
  String get settingsPcBody =>
      'Meesha sheekooyinka lagu qoro, qalabka PC-gu aamino, iyo maktabadda offline-ka.';

  @override
  String get settingsSafetyTitle => 'Badbaadada';

  @override
  String get settingsSafetyBody =>
      'PIN-ka waalidka, iyo luqadda sheekooyinka, fikradaha iyo mawduucyada laga fogaado ee ilmo kasta.';

  @override
  String get settingsDataTitle => 'Xogtaada';

  @override
  String get settingsDataBody =>
      'Kaydka, waxa qalabkan ku haray, iyo tirtiridda dhammaan.';

  @override
  String get settingsAboutSummary =>
      'Waxa uu appkani yahay iyo waxa sheekooyinka qora';

  @override
  String get appsTitle => 'Appyada';

  @override
  String get appsSummary => 'Iam - hero ee Android iyo iPhone';

  @override
  String get appsBody => 'Iam - hero ku rakib taleefan ama tablet.';

  @override
  String get appsAndroidTitle => 'Android';

  @override
  String get appsAndroidDownload => 'Kala soo deg Android (APK)';

  @override
  String get appsAndroidOpen =>
      'Badhanka ka taabo taleefankaaga, kaddib fur faylka la soo dejiyey.';

  @override
  String get appsAndroidAllow =>
      'Haddii Android ku weydiiyo, u oggolow biraawsarka inuu appyo rakibo, kaddib taabo Install.';

  @override
  String get appsAndroidUpdate =>
      'Si aad u cusboonaysiiso, mar kale soo deji oo nooca cusub ku dul rakib kii hore. Buugaagtaadu way sii jirayaan.';

  @override
  String get appsIphoneTitle => 'iPhone iyo iPad';

  @override
  String get appsIphoneHome =>
      'Habka fudud: website-ka ka fur Safari, taabo Share, kaddib Add to Home Screen. Fayl looma baahna.';

  @override
  String get appsIphoneDownload => 'Kala soo deg iPhone (IPA)';

  @override
  String get appsIphoneSideload =>
      'Haddii aad rabto faylka appka, kala soo deg kombiyuutar oo ku rakib Sideloadly (sideloadly.io) iyo Apple ID-ga qoyskaaga. Faylku ma saxiixna, sidaas darteed si toos ah loogama furi karo iPhone-ka.';

  @override
  String get appsIphoneRenew =>
      'Apple ID bilaash ah, appka waa in kombiyuutarka laga cusboonaysiiyaa 7-dii maalmoodba mar.';

  @override
  String get appsThisDevice => 'Qalabkan';

  @override
  String get appsGoodToKnow => 'Waa wanaagsan tahay in la ogaado';

  @override
  String appsBooksStay(String page) {
    return 'Buugaagtu waxay ku jiraan halkii lagu sameeyey. App kasta iyo biraawsar kasta wuxuu leeyahay shelf u gaar ah, xitaa isla taleefanka. Si aad buugaagta u rariso, fayl kayd ah ka samee Dejinta > $page oo ku soo celi meesha kale.';
  }

  @override
  String get appsPasswordOnce =>
      'Appka gudihiisa, waalidku erayga sirta ee qoyska hal mar ayuu geliyaa.';

  @override
  String get appsUpdateHere =>
      'Si aad u ogaato inuu jiro nooc cusub, boggan ka fur website-ka oo isbarbar dhig lambarrada nooca.';

  @override
  String appsVersion(String version) {
    return 'Nooca $version';
  }

  @override
  String get appsVersionNone =>
      'Noocan gacanta ayaa lagu dhisay, lambarna ma leh.';

  @override
  String appsLinkFailed(String link) {
    return 'Linkiga lama furi karin: $link';
  }

  @override
  String get cloudPasswordTitle => 'Erayga sirta ee qoyska';

  @override
  String get cloudPasswordBody =>
      'Geli erayga sirta ee aad website-ka ku isticmaasho. Waxaa lagu hayaa oo keliya kaydka la ilaaliyo ee qalabkan, waxaa loo diraa oo keliya website-ka qoyskaaga, weligiisna kuma jiro kayd la dhoofiyo.';

  @override
  String get cloudPasswordShow => 'Muuji erayga sirta';

  @override
  String get cloudPasswordHide => 'Qari erayga sirta';

  @override
  String get cloudPasswordCheck => 'Hubi oo kaydi';

  @override
  String get cloudPasswordSaved =>
      'Erayga sirtu waa sax. Hadda sheekooyin ayaad samayn kartaa.';

  @override
  String get cloudPasswordWrong =>
      'Erayga sirta lama aqbalin. Hubi xarfaha waaweyn oo mar kale isku day.';

  @override
  String get cloudPasswordUnreachable =>
      'Website-ku ma jawaabin. Hubi internetka, kaddib mar kale isku day.';

  @override
  String get cloudPasswordNotKept =>
      'Qalabkani ma kaydin karin erayga sirta. Mar kale isku day.';

  @override
  String get cloudPasswordForget => 'Ka saar erayga sirta qalabkan';

  @override
  String get cloudPasswordEnter => 'Geli erayga sirta ee qoyska';

  @override
  String get cloudPasswordNeeded =>
      'Ka hor inta qalabkani sheekooyin samayn, waalid ayaa hal mar gelinaya erayga sirta ee qoyska.';

  @override
  String get cloudPasswordChanged =>
      'Erayga sirta ee qoyska waa la beddelay. Geli kan cusub si aad u sii waddo.';

  @override
  String get cloudPasswordWebsite =>
      'Kaliya appyada Android iyo iPhone ayaa tan u baahan. Website-ka, biraawsarka ayaa erayga sirta ku weydiinaya.';

  @override
  String get cloudAccessReady => 'Qalabkan waa la geliyey';

  @override
  String get cloudAccessMissing => 'Weli lama gelin';

  @override
  String get cloudAccessRefused => 'Lama aqbalo hadda';

  @override
  String get cloudNoAddressTitle => 'Appkani sheekooyin ma samayn karo';

  @override
  String get cloudNoAddressBody =>
      'Nuqulkan appka waxaa la dhisay iyadoo aan la siin cinwaanka website-ka qoyskaaga, sidaas darteed sheekooyin cusub ma samayn karo. Wax kasta oo kale way shaqeeyaan.';

  @override
  String get cloudSignedOut =>
      'Erayga sirta ee qoyska ma jiro ama waa la beddelay. Geli, kaddib sii wad. Boggagii dhammaaday way kaydsan yihiin.';

  @override
  String get settingsNoHeroes =>
      'Weli ma jiraan bogag halyeey oo qalabkan ku jira';

  @override
  String settingsReadingTextSizeValue(String size) {
    return 'Cabbirka qoraalka: $size';
  }

  @override
  String get settingsReadingMixed => 'Isku dhafan';

  @override
  String get settingsReadingEasyOn => 'farta akhriska fudud waa shidan';

  @override
  String get settingsReadingEasyOff => 'farta akhriska fudud waa damisan';

  @override
  String get settingsReadingEasySome =>
      'farta akhriska fudud oo qaar halyeey ah';

  @override
  String get settingsPcDemo => 'Sheekooyin tijaabo ah';

  @override
  String get settingsPcNotPaired => 'PC-ga · weli lama xidhin';

  @override
  String get settingsPcPaired => 'Lagu xiray PC-ga';

  @override
  String get settingsPcNeverSynced => 'weli lama isku habayn';

  @override
  String settingsPcSyncedAt(String moment) {
    return 'la isku habeeyay $moment';
  }

  @override
  String get settingsSafetyPinOn => 'PIN-ka waalidka waa shidan';

  @override
  String get settingsSafetyPinOff => 'PIN waalid ma jiro';

  @override
  String settingsDataSummary(int count) {
    return 'Sheekooyinka qalabkan ku jira: $count';
  }

  @override
  String get settingsNarrationTitle => 'Kor u akhrinta';

  @override
  String get settingsNarrationBody =>
      'Xawaaraha akhriska, inta la akhriyo, iyo saacadda hurdada waxaa lagu doortaa akhristaha mar kasta oo sheeko kor loo akhriyo. Midna qalabkan lagama kaydiyo.';

  @override
  String get settingsDangerZone => 'Lama celin karo';

  @override
  String get nameSpellingsTitle => 'Magaca luqad kasta';

  @override
  String nameSpellingsBody(String name) {
    return 'Sida magaca $name loo qoro luqad kasta oo sheeko. Mid ka tag madhan si loo isticmaalo magaca sidii aad u qortay.';
  }

  @override
  String get nameSpellingsHint => 'Isla magaca, xarfaha luqaddaas';

  @override
  String get suggestNameSpellings => 'Weydii PC-ga';

  @override
  String get nameSpellingsSuggesting =>
      'Waxaa la weydiinayaa PC-ga sida magaca loo qoro…';

  @override
  String get nameSpellingsSuggested =>
      'PC-gu wuu buuxiyay. Hubi ka hor inta aanad kaydin.';

  @override
  String get nameSpellingsSuggestFailed =>
      'PC-gu ma soo jeedin karin qorista. Adigu waad qori kartaa.';

  @override
  String get nameSpellingsNeedName => 'Marka hore qor magaca.';

  @override
  String get nameSpellingsNeedPc => 'Ku xir PC-ga qoyska si laguu buuxiyo.';

  @override
  String get nameSpellingTooLong => 'Taasi waa u dheer tahay magac.';

  @override
  String cloudConsentTitle(String name) {
    return 'Ma isticmaashaa sawirka $name?';
  }

  @override
  String get cloudNotice =>
      'Cloudflare AI waxay helaysaa sawir la yareeyay, sawir dhow oo wejiga ah, sharaxaad gaaban oo ku saabsan muuqaalka halyeeyga, da’da, jinsiga, fikradaha, dookhyada iyo waxyaabaha laga reebayo. Magaca halyeeygu wuxuu ku harayaa qalabkan; magacyada iyo sharaxaadda xubnaha qoyska ee aad sheekada u doorato waa la diraa. Ka fogow xog gaar ah. Buugaagtu waxay ku kaydsan yihiin qalabkan.';

  @override
  String get cloudWordsTitle => 'Ma dirnaa erayada sheekadan?';

  @override
  String get cloudWordsNotice =>
      'Kaliya erayada sheekada, da’da akhristaha iyo xeerarkaaga nuxurka ayaa loo diraa Cloudflare AI. Sawir lama diro, magaca halyeeygana marka hore waa la beddelaa.';

  @override
  String get cloudAccept => 'U oggolow buuggan';

  @override
  String get cloudConsentPeople =>
      'Sawirrada dadkan sidoo kale waa la diraa si ay sawirrada ugu eg yihiin naftooda. Ka saar calaamadda qofka si loo sawiro erayo kaliya.';

  @override
  String get cloudQuota =>
      'Xadka AI ayaa la gaaray. Mar kale isku day codsiga kaydsan.';

  @override
  String get cloudFailed =>
      'Buuggu ma dhammaan. Hubi internetka oo mar kale isku day.';

  @override
  String get cloudStorageFull =>
      'Qalabkan ma haysto meel ku filan sawirrada. Bogagga dhammaaday waa la ilaaliyay. Meel xalli, kaddibna sii wad.';

  @override
  String generationPicturesDrawn(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total sawir',
      one: '1 sawir',
    );
    return '$done ka mid ah $_temp0 ayaa la sawiray';
  }

  @override
  String get keepWithoutPictures => 'Ku hay sawirrada maqan la\'aantood';

  @override
  String get liveStageWriting => 'Sheekada waa la qorayaa';

  @override
  String get liveStageHero => 'Geesiga waa la diyaarinayaa';

  @override
  String get liveStageFinishing => 'Buugga waa la isku dubaridayaa';

  @override
  String get liveKeepOpen =>
      'Ha xirin app-ka inta buugga la sameynayo. Xiriddiisu shaqada way joojisaa. Mar kale fur app-ka oo taabo fallaadhaha buuggan si uu u sii wado meeshii uu istaagay.';

  @override
  String get liveDraftNotice =>
      'Sawirro qabyo ah oo aan wali la ansixin. Waalidka oo kaliya ayaa halkan ka arka.';

  @override
  String liveEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes daqiiqo',
      one: '1 daqiiqo',
    );
    return 'Waxaa harsan qiyaastii $_temp0';
  }

  @override
  String get liveBookInProgress => 'Buug ayaa la sameynayaa';

  @override
  String get liveSeeProgress => 'Arag intuu marayo';

  @override
  String cloudQuotaDaily(String time) {
    return 'Xadka AI ee bilaashka ah ee maanta waa dhammaaday. Wuxuu dib u bilaabmayaa $time. Bogagga dhammaaday waa la kaydiyay.';
  }

  @override
  String get cloudQuotaShort =>
      'AI waa mashquul xoogaa. Sug daqiiqado dhawr ah, kaddib sii wad.';

  @override
  String get storyFlavors => 'Nooca sheekada';

  @override
  String get islamicFlavor => 'Islaami';

  @override
  String get funnyFlavor => 'Qosol';

  @override
  String get learningFlavor => 'Waxbarasho';

  @override
  String get bedtimeFlavor => 'Hurdo';

  @override
  String get surpriseBook => 'I yaabi';

  @override
  String get ramadanWorld => 'Ramadan';

  @override
  String get spaceWorld => 'Hawada';

  @override
  String get oceanWorld => 'Badda';

  @override
  String get dinoWorld => 'Diinosoor';

  @override
  String get castleWorld => 'Qasri';

  @override
  String get dreamWorld => 'Riyooyin';

  @override
  String get ramadanIdea => 'Habeennada Ramadaanka ee Masar';

  @override
  String get spaceIdea => 'Safar gantaal oo loo aado meeraha Saturn';

  @override
  String get oceanIdea => 'Magaalo qarsoon oo badda hoosteeda ah';

  @override
  String get dinoIdea => 'Tacabur la socda diinosoor yar';

  @override
  String get castleIdea => 'Qasri daruuraha korkooda ah';

  @override
  String get dreamIdea => 'Dawaco hurdoon oo dayaxa saaran';

  @override
  String get surpriseIdea01 => 'Xiddig yar oo luntay iftiinkeedii';

  @override
  String get surpriseIdea02 => 'Cunto-dibadeed xiddig dabo leh dushiisa';

  @override
  String get surpriseIdea03 => 'Robot rabaa inuu baro sida loo qoob-ka-ciyaaro';

  @override
  String get surpriseIdea04 => 'Diin sita nal-dhaje';

  @override
  String get surpriseIdea05 =>
      'Tartan fardo-badeed oo ku dhex jira dhagaxyada badda';

  @override
  String get surpriseIdea06 => 'Warqad dhalo ku jirta oo ka timid saaxiib fog';

  @override
  String get surpriseIdea07 => 'Masduulaag yar oo ka baqaya dabka';

  @override
  String get surpriseIdea08 => 'Dinosaur yar oo helay ukun weyn';

  @override
  String get surpriseIdea09 => 'Dinosaur jecel rinjiyeynta';

  @override
  String get surpriseIdea10 => 'Halyey ka baqaya gudcurka';

  @override
  String get surpriseIdea11 =>
      'Qalcad qolkeeda kastaa leeyahay xilli kala duwan';

  @override
  String get surpriseIdea12 => 'Daruur doonaysa inay taabato buuraha';

  @override
  String get surpriseIdea13 => 'Faanuus hurdo oo booqda xayawaanka hurdada';

  @override
  String get surpriseIdea14 => 'Bisad ku shiraacsan doon barkimo ah';

  @override
  String get surpriseIdea15 =>
      'Sibiibi qaanso roobaad oo geedka riyada ku geliya';

  @override
  String get surpriseIdea16 => 'Socod faanuusyo ah oo magaalada hore mara';

  @override
  String get surpriseIdea17 => 'Beer yar oo habeen ku koray';

  @override
  String get surpriseIdea18 =>
      'Xamaarato yar oo geesi ah oo safar dheer tegaya';

  @override
  String get surpriseIdea19 =>
      'Khariidad khasnad oo uu sawiray orso saaxiibtinimo leh';

  @override
  String get surpriseIdea20 => 'Maalin roob ah oo isu beddeshay xaflad';

  @override
  String get surpriseIdea21 => 'Dukaan rooti oo rootigu sheeko-qosol ka sheego';

  @override
  String get surpriseIdea22 => 'Tareen mara afarta xilli';

  @override
  String get surpriseIdea23 => 'Laba saaxiib oo doon ka dhisaya sanaaduuq';

  @override
  String get surpriseIdea24 =>
      'Gorgor warqad ah oo luntay oo helay jidkii gurigiisa';

  @override
  String get kindLesson => 'Naxariis';

  @override
  String get shareLesson => 'Wadaag';

  @override
  String get braveLesson => 'Geesinimo';

  @override
  String get patientLesson => 'Dulqaad';

  @override
  String get gratefulLesson => 'Mahadnaq';

  @override
  String get yourBook => 'Buuggaaga';

  @override
  String get heroReuse =>
      'Sawirka waxaa loo isticmaalaa qorista sheekada iyo abuurista halyeey la sawiray. Halyeeyga waxaa lagu kaydiyaa qalabkan oo loo adeegsadaa sawir kasta, iyadoo la socota sawir dhow oo wejiga ah iyo sharaxaad gaaban oo muuqaalka ah. Sawir cusub ayaa beddelaya halyeeyga sheekada xigta.';

  @override
  String get nameSpellingsBodyUnnamed =>
      'Sida magaca ilmahan loogu qoro luqad kasta oo sheeko. Mid ka tag madhan si loo isticmaalo magaca sidii aad u qortay.';

  @override
  String storyStep(int step, int count) {
    return 'Tallaabo $step oo ka mid ah $count';
  }

  @override
  String get celebrationTitle => 'Hambalyo!';

  @override
  String get importStoryFileBody => 'Ku dar sheeko qoys kale kula wadaagay.';

  @override
  String get iconCredits =>
      'Astaamaha hagidda: Solar oo ay samaysay 480 Design, CC BY 4.0. Sawirrada 3D: Fluent Emoji oo ay samaysay Microsoft, MIT.';

  @override
  String get picturesTitle => 'Sawirrada';

  @override
  String picturesDrawMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sawir $count sawir oo maqan',
      one: 'Sawir sawirka maqan',
    );
    return '$_temp0';
  }

  @override
  String picturesDrawn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sawir ayaa la sawiray.',
      one: 'Hal sawir ayaa la sawiray.',
      zero: 'Sawir lama sawirin.',
    );
    return '$_temp0';
  }

  @override
  String get picturesAnother => 'Sawir nooc kale';

  @override
  String get picturesDrawing =>
      'Sawirka waa la sawirayaa. Waxay qaadan kartaa daqiiqad.';

  @override
  String get picturesAbsent => 'Weli sawir ma jiro';

  @override
  String get picturesCoverTitle => 'Jaldiga';

  @override
  String get picturesCoverDraw => 'Sawir jaldig';

  @override
  String get picturesCoverAnother => 'Sawir jaldig kale';

  @override
  String get picturesCoverAbsent =>
      'Weli jaldig ma jiro. Hoygu wuxuu muujinayaa sawirka koowaad.';

  @override
  String get picturesCurrent => 'Hadda';

  @override
  String get picturesNew => 'Cusub';

  @override
  String get picturesKeepNew => 'Hay kan cusub';

  @override
  String get picturesKeepCurrent => 'Hay kan aan hadda haysto';

  @override
  String get picturesSaved => 'Sawirka waa la keydiyay.';

  @override
  String get picturesQuota =>
      'Xadka sawirka bilaashka ah waa dhammaaday hadda. Waxba lama beddelin. Mar dambe isku day.';

  @override
  String get picturesNoRoom =>
      'Qalabkan meel uu sawirka ku yaal ma laha. Sawirka hadda jira waa la hayay.';

  @override
  String get picturesFailed =>
      'Sawirka lama sawiri karin. Sawirka hadda jira waa la hayay.';

  @override
  String get faceFramerTitle => 'Ku qaab wejiga';

  @override
  String get faceFramerHint =>
      'Jiid oo weyni ilaa wejigu buuxiyo afargeesoodka.';

  @override
  String get faceTipOnePerson => 'Hal qof oo keliya ayaa sawirka ku jira.';

  @override
  String get faceTipFacing => 'Kamarada u jeeda, iftiin wanaagsan.';

  @override
  String get faceTipNoCovering => 'Koofiyad ama muraayad qorrax la\'aan.';

  @override
  String get faceFramerUse => 'Isticmaal qaabkan';

  @override
  String get frameFaceButton => 'Ku qaab wejiga';

  @override
  String get heroLookTitle => 'Sida halyeeygu u eg yahay';

  @override
  String get heroLookOpen => 'Hubi halyeeyga';

  @override
  String get heroLookSaveFirst =>
      'Marka hore kaydi astaanta, kadibna hubi halyeeyga.';

  @override
  String get heroLookPhoto => 'Sawir';

  @override
  String get heroLookHero => 'Halyeey';

  @override
  String get heroLookNoHero =>
      'Weli lama sawirin halyeey. Buugga ugu horreeya ayaa sawiraya, ama hadda sawir.';

  @override
  String get heroLookWordsLabel =>
      'Waxa muuqda: timaha, indhaha, maqaarka, muraayadaha';

  @override
  String get heroLookReadPhoto => 'Ka akhri sawirka';

  @override
  String get heroLookSaveWords => 'Kaydi erayada';

  @override
  String get heroLookWordsSaved =>
      'Erayada waa la kaydiyay. Halyeeyga soo socda ayaa isticmaalaya.';

  @override
  String get heroLookDescribed =>
      'Hubi erayada, ka saxo haddii loo baahdo, kadibna kaydi.';

  @override
  String get heroLookDraw => 'Sawir halyeeyga';

  @override
  String get heroLookAnother => 'Nuqul kale';

  @override
  String get heroLookDrawing =>
      'Waa la sawirayaa halyeeyga. Wuxuu qaadan karaa daqiiqad.';

  @override
  String get heroLookKept =>
      'Waa la hayay. Buug kasta wuxuu isticmaalayaa halyeeygan ilaa sawirka ama erayadu is beddelaan.';

  @override
  String get picturesStopped => 'Waa la joojiyay. Waxba lama beddelin.';
}
