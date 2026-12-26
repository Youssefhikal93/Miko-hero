import 'package:miko_hero/core/models/app_language.dart';

/// A voice's name and locale, exactly as its engine wrote them.
typedef VoiceKey = ({String name, String locale});

/// One voice the device's speech engine says it can speak with.
///
/// Every platform describes a voice as a loose text map: a browser gives only a
/// name and a locale, Android adds quality, network and install flags, and iOS
/// adds quality and an identifier. This keeps the exact map for handing back to
/// the engine, because each platform finds the voice again by exact text.
class NarrationVoice {
  /// Creates a voice from the engine's own description of it.
  const NarrationVoice(this.description, {this._listedOnline = false});

  /// The engine's description, unchanged.
  final Map<String, String> description;

  final bool _listedOnline;

  /// Locale exactly as the engine wrote it, such as `ar-EG` or `ar_EG`.
  String get locale => description['locale'] ?? '';

  /// Whether speaking with this voice sends the story to an online service.
  ///
  /// Android says so in the description and a browser on its own voice object,
  /// which the caller passes in. Every iOS voice is on the device. A name that
  /// calls itself online is believed whatever else was reported.
  bool get isOnline =>
      _listedOnline ||
      description['network_required'] == '1' ||
      _onlineName.hasMatch(_name);

  /// Reads the engine's voice list, skipping entries that name no voice.
  ///
  /// [online] names the voices a browser runs as an online service, because
  /// the plugin's own list leaves that out.
  static List<NarrationVoice> readAll(
    Object? voices, {
    Set<VoiceKey> online = const <VoiceKey>{},
  }) {
    if (voices is! List) return const <NarrationVoice>[];
    final read = <NarrationVoice>[];
    for (final voice in voices) {
      if (voice is! Map) continue;
      final description = <String, String>{
        for (final MapEntry(:key, :value) in voice.entries)
          if (key is String && value is String) key: value,
      };
      final name = description['name'];
      final locale = description['locale'];
      if (name == null || locale == null) continue;
      read.add(
        NarrationVoice(
          description,
          listedOnline: online.contains((name: name, locale: locale)),
        ),
      );
    }
    return read;
  }

  /// Picks the best voice that really speaks [language], or null without one.
  ///
  /// Any region of the language will do, and no other language ever will. A
  /// story names a child, so any voice on the device beats every online one,
  /// however good that sounds. Then a joke voice loses to an ordinary one, the
  /// exact locale wins, then a natural-sounding voice, and then the engine's
  /// own order.
  static NarrationVoice? bestFor(
    AppLanguage language,
    Iterable<NarrationVoice> voices,
  ) {
    NarrationVoice? best;
    var bestRank = -1;
    for (final voice in voices) {
      if (!voice._speaks(language) || !voice._isInstalled) continue;
      final rank = voice._rankFor(language);
      if (rank > bestRank) {
        best = voice;
        bestRank = rank;
      }
    }
    return best;
  }

  /// Three-letter codes some Android engines report instead of two-letter ones.
  static const _longCodes = <String, String>{
    'eng': 'en',
    'ara': 'ar',
    'swe': 'sv',
    'som': 'so',
  };

  /// Words a platform puts in a voice's name or quality when it sounds human.
  static final _natural = RegExp('natural|neural|premium|enhanced');

  /// How Edge names the voices that Microsoft's service speaks.
  static final _onlineName = RegExp(r'\bonline\b');

  /// Apple's joke and retro voices, listed beside its ordinary ones.
  static final _novelty = RegExp(
    r'^(albert|bad news|bahh|bells|boing|bubbles|cellos|eddy|flo|fred|good news'
    r'|grandma|grandpa|jester|junior|kathy|organ|ralph|reed|rocko|sandy'
    r'|shelley|superstar|trinoids|whisper|wobble|zarvox)( \(|$)',
  );

  String get _name => description['name']!.toLowerCase();

  String get _tag => locale.toLowerCase().replaceAll('_', '-');

  bool get _isInstalled =>
      !(description['features'] ?? '').contains('notInstalled');

  /// Compares whole language codes, so `sv` never matches a longer code.
  bool _speaks(AppLanguage language) {
    final code = _tag.split('-').first;
    return (_longCodes[code] ?? code) == language.code;
  }

  int _rankFor(AppLanguage language) {
    final quality = description['quality'] ?? '';
    return (isOnline ? 0 : 8) +
        (_novelty.hasMatch(_name) ? 0 : 4) +
        (_tag == language.speechLocale.toLowerCase() ? 2 : 0) +
        (_natural.hasMatch(_name) || _natural.hasMatch(quality) ? 1 : 0);
  }
}
