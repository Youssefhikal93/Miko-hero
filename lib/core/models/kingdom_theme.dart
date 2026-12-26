import 'package:miko_hero/core/models/kingdom_scenery.dart';

/// Decorative castle drawn as the header of one child's My Kingdom page.
enum CastleStyle {
  /// Square keeps with crenellated battlements.
  classicTowers,

  /// Rounded palace domes on wide towers.
  roundDomes,

  /// Tall, faceted crystal spires.
  crystalSpires,

  /// Wooden hut nestled between forest canopies.
  forestTreehouse,
}

/// Decoration drawn around a child's reference photo.
enum AvatarFrameStyle {
  /// The plain circle used before frames existed.
  none,

  /// Small stars orbiting the photo.
  stars,

  /// Small hearts orbiting the photo.
  hearts,

  /// A laurel wreath along both sides of the photo.
  laurel,
}

/// App-wide theme of one child: the colours every screen is painted in.
///
/// The first six are free. The others are prizes, each won by reading:
/// it opens after [requiredStories] different stories are finished. Those
/// numbers fall between the reading badges', so a win of either kind comes on a
/// book of its own.
enum KingdomBackdrop {
  /// The deep night palette the application already uses everywhere.
  nightSky(0),

  /// Soft green meadow light.
  meadow(0),

  /// Cool blue-green ocean light.
  ocean(0),

  /// Warm orange sunset light.
  sunset(0),

  /// Pink sweet-shop light.
  candy(0),

  /// Golden desert light.
  desert(0),

  /// Pale, cold winter light.
  snow(3),

  /// Bright green light under giant leaves.
  jungle(7),

  /// Red glow of a sleeping volcano.
  volcano(12),

  /// Deep indigo between the planets.
  space(16),

  /// Purple and gold of a royal castle.
  castle(20),

  /// Every colour of the rainbow.
  rainbow(30);

  /// Ties one theme to the finished stories that open it.
  const KingdomBackdrop(this.requiredStories);

  /// Distinct finished stories this theme takes; zero when it is free.
  final int requiredStories;

  /// Whether [finishedStories] is already enough to choose this theme.
  bool isUnlockedWith(int finishedStories) =>
      finishedStories >= requiredStories;

  /// Stories still to finish before this theme opens; zero once it is won.
  int storiesLeft(int finishedStories) {
    return isUnlockedWith(finishedStories)
        ? 0
        : requiredStories - finishedStories;
  }

  /// Theme won exactly at [finishedStories], if any.
  static KingdomBackdrop? wonAt(int finishedStories) {
    for (final theme in values) {
      if (theme.requiredStories > 0 &&
          theme.requiredStories == finishedStories) {
        return theme;
      }
    }
    return null;
  }
}

/// Small kid-friendly badge shown beside a child's hero name.
enum KingdomSymbol {
  /// A bright star.
  star,

  /// A launching rocket.
  rocket,

  /// A royal crown.
  crown,

  /// A butterfly.
  butterfly,

  /// A friendly dragon-sized creature.
  dragon,

  /// A flower in bloom.
  flower,

  /// A football.
  football,

  /// A music note.
  music,

  /// An open book.
  book,

  /// An animal paw.
  paw,

  /// A rainbow arc.
  rainbow,

  /// Sparkles of magic.
  sparkles,
}

/// One child's personalized kingdom decoration, drawn entirely in Flutter.
///
/// Every field is optional: the defaults reproduce the appearance the app had
/// before personalization existed as closely as a bounded choice set allows,
/// so a profile stored without a `kingdomTheme` never looks broken.
class KingdomTheme {
  /// Creates a decoration set, defaulting to the first choice of each group.
  const KingdomTheme({
    this.castle = CastleStyle.classicTowers,
    this.frame = AvatarFrameStyle.none,
    this.backdrop = KingdomBackdrop.nightSky,
    this.symbol = KingdomSymbol.star,
    this.scenery = KingdomScenery.none,
  });

  /// Castle silhouette painted at the top of My Kingdom.
  final CastleStyle castle;

  /// Decoration drawn around the child's reference photo.
  final AvatarFrameStyle frame;

  /// Theme every screen of the app is painted in for this child.
  final KingdomBackdrop backdrop;

  /// Badge shown beside the hero name on My Kingdom and the library tab.
  final KingdomSymbol symbol;

  /// Won scenery painted along the Kingdom banner; none until chosen.
  final KingdomScenery scenery;

  /// Converts the decoration into a JSON-compatible profile field.
  Map<String, Object> toJson() {
    return <String, Object>{
      'castle': castle.name,
      'frame': frame.name,
      'backdrop': backdrop.name,
      'symbol': symbol.name,
      if (scenery != KingdomScenery.none) 'scenery': scenery.name,
    };
  }

  /// Restores a decoration, defaulting each choice the payload omits.
  ///
  /// A stored name this build does not know is refused with a
  /// [FormatException] instead of silently falling back, because that value
  /// belongs to a newer schema and would be lost on the next save.
  factory KingdomTheme.fromJson(Map<String, Object?> json) {
    return KingdomTheme(
      castle: _decodeChoice(
        json['castle'],
        CastleStyle.values,
        CastleStyle.classicTowers,
        'castle style',
      ),
      frame: _decodeChoice(
        json['frame'],
        AvatarFrameStyle.values,
        AvatarFrameStyle.none,
        'avatar frame',
      ),
      backdrop: _decodeChoice(
        json['backdrop'],
        KingdomBackdrop.values,
        KingdomBackdrop.nightSky,
        'kingdom backdrop',
      ),
      symbol: _decodeChoice(
        json['symbol'],
        KingdomSymbol.values,
        KingdomSymbol.star,
        'kingdom symbol',
      ),
      scenery: _decodeChoice(
        json['scenery'],
        KingdomScenery.values,
        KingdomScenery.none,
        'kingdom scenery',
      ),
    );
  }

  /// Returns the same decoration with one newly chosen castle.
  KingdomTheme withCastle(CastleStyle selected) {
    return KingdomTheme(
      castle: selected,
      frame: frame,
      backdrop: backdrop,
      symbol: symbol,
      scenery: scenery,
    );
  }

  /// Returns the same decoration with one newly chosen photo frame.
  KingdomTheme withFrame(AvatarFrameStyle selected) {
    return KingdomTheme(
      castle: castle,
      frame: selected,
      backdrop: backdrop,
      symbol: symbol,
      scenery: scenery,
    );
  }

  /// Returns the same decoration with one newly chosen backdrop.
  KingdomTheme withBackdrop(KingdomBackdrop selected) {
    return KingdomTheme(
      castle: castle,
      frame: frame,
      backdrop: selected,
      symbol: symbol,
      scenery: scenery,
    );
  }

  /// Returns the same decoration with one newly chosen favourite symbol.
  KingdomTheme withSymbol(KingdomSymbol selected) {
    return KingdomTheme(
      castle: castle,
      frame: frame,
      backdrop: backdrop,
      symbol: selected,
      scenery: scenery,
    );
  }

  /// Returns the same decoration with one newly chosen piece of scenery.
  KingdomTheme withScenery(KingdomScenery selected) {
    return KingdomTheme(
      castle: castle,
      frame: frame,
      backdrop: backdrop,
      symbol: symbol,
      scenery: selected,
    );
  }
}

/// Resolves one stored enum name, defaulting only when the field is absent.
T _decodeChoice<T extends Enum>(
  Object? encodedChoice,
  List<T> choices,
  T missingChoice,
  String label,
) {
  if (encodedChoice == null) return missingChoice;
  if (encodedChoice is! String) {
    throw FormatException('Malformed $label.');
  }
  for (final choice in choices) {
    if (choice.name == encodedChoice) return choice;
  }
  throw FormatException('Unsupported $label.');
}
