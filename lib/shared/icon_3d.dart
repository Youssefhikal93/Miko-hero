import 'package:flutter/material.dart';

/// The bundled 3D pictures the child-facing interface draws with.
///
/// Each value names a concept and resolves to one PNG under `assets/icons3d/`,
/// taken from Microsoft's Fluent Emoji 3D set (MIT licence, kept beside the
/// files). They ship inside the app, so drawing one never touches the network.
/// These are the pictures a child picks from or earns: Kingdom choices, reading
/// badges, story steps, lessons, and the reader's tools. Navigation uses the
/// two-tone shapes of `duo_icon.dart`, and parent-facing chrome keeps the
/// Material glyphs of `AppIcons`.
enum AppIcon3D {
  /// The star symbol.
  star('star'),

  /// The rocket symbol.
  rocket('rocket'),

  /// The crown symbol.
  crown('crown'),

  /// The butterfly symbol.
  butterfly('butterfly'),

  /// The dragon symbol.
  dragon('dragon'),

  /// The flower symbol.
  flower('flower'),

  /// The football symbol.
  football('football'),

  /// The music symbol.
  music('music', lifted: true),

  /// The open-book symbol, and the first-story badge.
  book('book'),

  /// The paw symbol.
  paw('paw', lifted: true),

  /// The rainbow symbol.
  rainbow('rainbow'),

  /// The sparkles symbol.
  sparkles('sparkles'),

  /// Reading rewards as a whole, and the last badge.
  trophy('trophy'),

  /// A ribbon medal.
  medal('medal'),

  /// A gold medal.
  medalGold('medal_gold'),

  /// A glowing star.
  glowingStar('glowing_star'),

  /// The night-sky theme.
  themeNight('theme_night'),

  /// The meadow theme.
  themeMeadow('theme_meadow'),

  /// The ocean theme.
  themeOcean('theme_ocean'),

  /// The sunset theme.
  themeSunset('theme_sunset'),

  /// The candy theme: a lollipop.
  themeCandy('theme_candy'),

  /// The desert theme: a cactus in the sun.
  themeDesert('theme_desert'),

  /// The snow theme: a snowman.
  themeSnow('theme_snow'),

  /// The jungle theme: a long-necked dinosaur.
  themeJungle('theme_jungle'),

  /// The volcano theme.
  themeVolcano('theme_volcano'),

  /// The outer-space theme: a ringed planet.
  themeSpace('theme_space'),

  /// The royal castle theme.
  themeCastle('theme_castle'),

  /// Choosing a colour.
  palette('palette'),

  /// A celebration.
  party('party'),

  /// The kindness lesson: a heart.
  lessonKind('lesson_kind'),

  /// The sharing lesson: a gift.
  lessonShare('lesson_share'),

  /// The courage lesson: a lion.
  lessonBrave('lesson_brave'),

  /// The patience lesson: a turtle.
  lessonPatient('lesson_patient'),

  /// The gratitude lesson: a bouquet.
  lessonGrateful('lesson_grateful'),

  /// The Islamic story flavor: a mosque.
  flavorIslamic('flavor_islamic'),

  /// The funny story flavor: a laughing face.
  flavorFunny('flavor_funny'),

  /// The learning story flavor: a light bulb.
  flavorLearning('flavor_learning'),

  /// The bedtime story flavor: a sleeping face.
  flavorBedtime('flavor_bedtime'),

  /// Reading speed: a rabbit.
  speed('speed'),

  /// The sleep timer: an alarm clock.
  timer('timer'),

  /// Prose size: a magnifying glass.
  textSize('text_size'),

  /// Saving a book as a PDF: a printer.
  printer('printer');

  /// Associates one concept with its bundled file name.
  const AppIcon3D(this._file, {this.lifted = false});

  final String _file;

  /// Whether the picture is near-black and is brightened to read on the app's
  /// dark surfaces.
  final bool lifted;

  /// Asset path of the picture inside the application bundle.
  String get asset => 'assets/icons3d/$_file.png';
}

/// One bundled 3D picture at a requested size.
class Icon3D extends StatelessWidget {
  /// Creates a square 3D icon.
  const Icon3D(
    this.icon, {
    this.size = 32,
    this.dimmed = false,
    this.semanticLabel,
    super.key,
  });

  /// Concept to draw.
  final AppIcon3D icon;

  /// Width and height in logical pixels.
  final double size;

  /// Draws the picture grey and faint, for something not yet earned.
  final bool dimmed;

  /// Name read by a screen reader; absent for a purely decorative picture.
  final String? semanticLabel;

  /// Matrix that removes colour while keeping the picture's own alpha.
  static const _greyscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  /// Matrix that brightens a near-black picture while keeping its shading.
  static const _lift = ColorFilter.matrix(<double>[
    1.5, 0, 0, 0, 70, //
    0, 1.5, 0, 0, 70, //
    0, 0, 1.6, 0, 95, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  /// Draws the bundled picture scaled to [size].
  Widget build(BuildContext context) {
    final picture = Image.asset(
      icon.asset,
      width: size,
      height: size,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    final image = icon.lifted
        ? ColorFiltered(colorFilter: _lift, child: picture)
        : picture;
    if (!dimmed) return image;
    return Opacity(
      opacity: 0.4,
      child: ColorFiltered(colorFilter: _greyscale, child: image),
    );
  }
}
