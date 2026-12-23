import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Extra sentences that lengthen page [pageNumber] of a demo story to [amount].
///
/// The demo's own line is one sentence, so these are what make the choice
/// visible: none for a little, two for some, five for a lot. They describe the
/// scene and the friend, never the hero, so they fit a girl and a boy alike.
List<String> demoStoryDetails(
  AppLanguage language,
  int pageNumber,
  StoryTextAmount amount,
) {
  final page = switch (language) {
    AppLanguage.english => _english,
    AppLanguage.arabic => _arabic,
    AppLanguage.swedish => _swedish,
    AppLanguage.somali => _somali,
  }[pageNumber - 1];
  return page.take(amount.minimumSentences - 1).toList(growable: false);
}

/// Five details for each of the ten pages, in reading order.
const _english = <List<String>>[
  [
    'Tall grass moved softly on both sides.',
    'The air smelled of rain and warm bread.',
    'Tiny white stones showed where to walk.',
    'Somewhere ahead, a bell rang three times.',
    '"Come and see!" the bell seemed to say.',
  ],
  [
    'The ground was soft, like a thick blanket.',
    'Little lights blinked between the leaves.',
    'A butterfly flew in front, as if it knew the way.',
    'The wind hummed a quiet tune.',
    'Every step made a small, happy sound.',
  ],
  [
    '"Hello," said the friend in a tiny voice.',
    'Two round eyes looked up from behind a leaf.',
    '"I took a wrong turn by the river."',
    'The sun was still high, so there was plenty of time.',
    'Side by side, the road felt much shorter.',
  ],
  [
    'For a moment everything was quiet.',
    'Even the birds stopped to listen.',
    'A leaf floated down and landed without a sound.',
    '"That is a good thought," whispered the friend.',
    'It felt warm, like holding a cup of cocoa.',
  ],
  [
    'The pieces were made of smooth blue wood.',
    '"Try turning that one," said the friend.',
    'Click! The first piece slid into place.',
    'Then came the second, and then the third.',
    'A small door opened, and golden light came out.',
  ],
  [
    'First it was yellow, then orange, then gold.',
    '"Look, it likes that!" laughed the friend.',
    'Flowers opened along the edge, one by one.',
    'A sleepy snail woke up and waved.',
    'Soon the whole path looked like a ribbon of light.',
  ],
  [
    'A wide stream ran across the path.',
    '"How do we get over?" asked the friend.',
    'There were five flat stones in the water.',
    'One step, then another, slowly and carefully.',
    'On the other side, they both cheered.',
  ],
  [
    'Lanterns lit up in every tree.',
    'The birds began to sing all together.',
    '"I will remember this," said the friend.',
    'The stream sparkled as if it were full of stars.',
    'Nobody wanted to be anywhere else.',
  ],
  [
    'They sat down and shared a sweet red apple.',
    '"Will you come back?" asked the friend.',
    '"Of course!" came the answer.',
    'They shook hands and laughed.',
    'The butterfly flew one last circle above them.',
  ],
  [
    'The lamp by the door was already lit.',
    'Something good was cooking in the kitchen.',
    '"Tell us everything!" said the family.',
    'Outside, the first star came out.',
    'And far away, a small bell rang good night.',
  ],
];

const _arabic = <List<String>>[
  [
    'كان العشب الطويل يتمايل بهدوء على الجانبين.',
    'وكانت رائحة المطر والخبز الدافئ تملأ الهواء.',
    'أظهرت حجارة بيضاء صغيرة مكان السير.',
    'ومن بعيد رنّ جرس ثلاث مرات.',
    'وكأن الجرس يقول: "تعالوا وانظروا!"',
  ],
  [
    'كانت الأرض ناعمة مثل بطانية سميكة.',
    'ولمعت أضواء صغيرة بين الأوراق.',
    'طارت فراشة في الأمام وكأنها تعرف الطريق.',
    'وهمست الريح بلحن هادئ.',
    'وكان لكل خطوة صوت صغير سعيد.',
  ],
  [
    'قال الصديق بصوت خافت: "مرحبًا".',
    'ونظرت عينان مستديرتان من خلف ورقة شجر.',
    '"لقد أخطأت الطريق عند النهر."',
    'كانت الشمس ما تزال عالية، والوقت كافيًا.',
    'ومع الرفقة بدا الطريق أقصر بكثير.',
  ],
  [
    'ساد الهدوء المكان للحظة.',
    'حتى العصافير توقفت لتستمع.',
    'وهبطت ورقة شجر على الأرض بلا صوت.',
    'همس الصديق: "هذه فكرة جميلة".',
    'كان الشعور دافئًا مثل كوب من الكاكاو.',
  ],
  [
    'كانت القطع من خشب أزرق أملس.',
    'قال الصديق: "لندِر هذه القطعة".',
    'طق! دخلت القطعة الأولى في مكانها.',
    'ثم جاءت الثانية، وبعدها الثالثة.',
    'وانفتح باب صغير وخرج منه ضوء ذهبي.',
  ],
  [
    'صار أصفر، ثم برتقاليًا، ثم ذهبيًا.',
    'ضحك الصديق وقال: "انظر، الطريق سعيد!"',
    'وتفتحت الأزهار على الجانبين واحدة بعد أخرى.',
    'واستيقظ حلزون نعسان ولوّح بقرنيه.',
    'وبعد قليل بدا الطريق كله مثل شريط من نور.',
  ],
  [
    'كان جدول واسع يقطع الطريق.',
    'سأل الصديق: "كيف نعبر؟"',
    'وكانت في الماء خمسة أحجار مسطحة.',
    'خطوة ثم خطوة، ببطء وحذر.',
    'وعلى الجانب الآخر علت الضحكات.',
  ],
  [
    'أضاءت الفوانيس فوق كل شجرة.',
    'وبدأت العصافير تغني معًا.',
    'قال الصديق: "سأتذكر هذا اليوم".',
    'ولمع الجدول كأنه مليء بالنجوم.',
    'كان المكان أجمل من أي مكان آخر.',
  ],
  [
    'وتقاسما تفاحة حمراء حلوة.',
    'سأل الصديق: "هل سنلتقي مرة أخرى؟"',
    'وجاء الجواب: "بالتأكيد!"',
    'ثم تصافحا وضحكا.',
    'ودارت الفراشة فوقهما دورة أخيرة.',
  ],
  [
    'كان المصباح عند الباب مضاءً.',
    'ورائحة طعام لذيذ تأتي من المطبخ.',
    'قالت العائلة: "نريد أن نسمع كل شيء!"',
    'وفي الخارج ظهرت أول نجمة.',
    'ومن بعيد رنّ جرس صغير يقول: تصبحون على خير.',
  ],
];

const _swedish = <List<String>>[
  [
    'Det höga gräset rörde sig mjukt på båda sidor.',
    'Luften doftade av regn och varmt bröd.',
    'Små vita stenar visade var man skulle gå.',
    'Längre fram ringde en klocka tre gånger.',
    '"Kom och titta!" tycktes klockan säga.',
  ],
  [
    'Marken var mjuk som en tjock filt.',
    'Små ljus blinkade mellan bladen.',
    'En fjäril flög före, som om den kunde vägen.',
    'Vinden nynnade en stilla melodi.',
    'Varje steg lät litet och glatt.',
  ],
  [
    '"Hej", sa vännen med pytteliten röst.',
    'Två runda ögon tittade fram bakom ett blad.',
    '"Jag gick fel nere vid floden."',
    'Solen stod fortfarande högt, så det fanns gott om tid.',
    'Sida vid sida kändes vägen mycket kortare.',
  ],
  [
    'En stund var allting tyst.',
    'Till och med fåglarna stannade upp och lyssnade.',
    'Ett löv svävade ner och landade utan ett ljud.',
    '"Det var en fin tanke", viskade vännen.',
    'Det kändes varmt, som att hålla i en kopp choklad.',
  ],
  [
    'Bitarna var gjorda av slätt blått trä.',
    '"Prova att vrida på den där", sa vännen.',
    'Klick! Den första biten gled på plats.',
    'Sedan kom den andra, och sedan den tredje.',
    'En liten dörr öppnades och ett gyllene ljus strömmade ut.',
  ],
  [
    'Först var den gul, sedan orange, sedan guld.',
    '"Titta, den tycker om det!" skrattade vännen.',
    'Blommor slog ut längs kanten, en efter en.',
    'En sömnig snigel vaknade och vinkade.',
    'Snart såg hela stigen ut som ett band av ljus.',
  ],
  [
    'En bred bäck rann tvärs över stigen.',
    '"Hur kommer vi över?" frågade vännen.',
    'Det låg fem platta stenar i vattnet.',
    'Ett steg, sedan ett till, långsamt och försiktigt.',
    'På andra sidan jublade de båda två.',
  ],
  [
    'Lyktor tändes i varje träd.',
    'Fåglarna började sjunga tillsammans.',
    '"Det här ska jag minnas", sa vännen.',
    'Bäcken glittrade som om den var full av stjärnor.',
    'Ingen ville vara någon annanstans.',
  ],
  [
    'De satte sig ner och delade på ett sött rött äpple.',
    '"Kommer du tillbaka?" frågade vännen.',
    '"Självklart!" blev svaret.',
    'De skakade hand och skrattade.',
    'Fjärilen flög ett sista varv ovanför dem.',
  ],
  [
    'Lampan vid dörren var redan tänd.',
    'Något gott lagades i köket.',
    '"Berätta allt!" sa familjen.',
    'Utanför tändes den första stjärnan.',
    'Och långt borta ringde en liten klocka god natt.',
  ],
];

const _somali = <List<String>>[
  [
    'Cawska dheer ayaa si tartiib ah u dhaqaaqayay.',
    'Hawadu waxay ka urtay roob iyo rooti diirran.',
    'Dhagxaan yaryar oo cad ayaa jidka tusayay.',
    'Meel fog ayaa gambaleel saddex jeer ka yeertay.',
    '"Kaalay oo arag!" ayay u ekayd inay leedahay.',
  ],
  [
    'Dhulku wuu jilicsanaa sida buste oo kale.',
    'Nalal yaryar ayaa caleemaha dhexdooda ka bidhaamayay.',
    'Balanbaalis ayaa hore u duulay sidii iyadoo jidka taqaan.',
    'Dabayshu waxay ku heesaysay cod deggan.',
    'Tallaabo kasta waxay lahayd dhawaaq yar oo farxad leh.',
  ],
  [
    '"Salaan," ayuu saaxiibkii ku yiri cod yar.',
    'Laba indhood oo wareegsan ayaa caleen gadaasheed ka soo eegay.',
    '"Waxaan ku lumay webiga agtiisa."',
    'Qorraxdu weli way sarraysay, waqti badanna waa la haystay.',
    'Marka la wada socdo, jidku wuu gaabnaa.',
  ],
  [
    'In yar ayay wax walba aamuseen.',
    'Xitaa shimbiruhu way joogsadeen si ay u dhegaystaan.',
    'Caleen ayaa si aamusnaan ah dhulka ugu soo degtay.',
    '"Taasi waa fikrad wanaagsan," ayuu saaxiibkii ku yiri cod hoose.',
    'Dareenku wuu diirranaa sida koob shaah ah.',
  ],
  [
    'Qaybuhu waxay ka samaysnaayeen alwaax buluug ah.',
    '"Isku day inaad kan wareejiso," ayuu yiri saaxiibkii.',
    'Tag! Qaybtii koowaad ayaa meesheedii gashay.',
    'Dabadeed waxaa yimid tii labaad, kaddibna tii saddexaad.',
    'Albaab yar ayaa furmay, iftiin dahabi ahna wuu ka soo baxay.',
  ],
  [
    'Marka hore huruud, kaddib oranji, kaddibna dahabi.',
    '"Eeg, way jeceshahay!" ayuu saaxiibkii ku qoslay.',
    'Ubaxyo ayaa jidka dhinaciisa ka furmay, mid mid.',
    'Xalazoon hurdaysan ayaa toostay.',
    'Dhowaan jidka oo dhan wuxuu u ekaaday xarig iftiin ah.',
  ],
  [
    'Durdur ballaaran ayaa jidka goynayay.',
    '"Sideen uga gudubnaa?" ayuu saaxiibkii weydiiyay.',
    'Shan dhagax oo siman ayaa biyaha ku jiray.',
    'Tallaabo, kaddib tallaabo kale, si tartiib ah oo taxaddar leh.',
    'Dhinaca kale labadooduba way ku farxeen.',
  ],
  [
    'Faynuusyo ayaa geed kasta ka shidmay.',
    'Shimbiruhu waxay bilaabeen inay wada heesaan.',
    '"Maalintan waan xasuusan doonaa," ayuu yiri saaxiibkii.',
    'Durdurku wuxuu u dhalaalay sidii isagoo xiddigo ka buuxaan.',
    'Qofna ma doonayn inuu meel kale joogo.',
  ],
  [
    'Way fadhiisteen oo waxay qaybsadeen tufaax cas oo macaan.',
    '"Ma soo noqon doontaa?" ayuu saaxiibkii weydiiyay.',
    '"Dabcan!" ayay jawaabtu noqotay.',
    'Way is gacan qaadeen oo way qosleen.',
    'Balanbaalistii ayaa mar ugu dambaysay dushooda ku wareegtay.',
  ],
  [
    'Nalka albaabka agtiisa horay ayaa loo shiday.',
    'Cunto macaan ayaa jikada lagu karinayay.',
    '"Wax walba noo sheeg!" ayay qoysku yiraahdeen.',
    'Dibadda waxaa ka soo baxday xiddigtii ugu horreysay.',
    'Meel fog gambaleel yar ayaa habeen wanaagsan ku yeertay.',
  ],
];
