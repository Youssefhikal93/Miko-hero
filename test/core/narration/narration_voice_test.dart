import 'package:flutter_test/flutter_test.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/narration/narration_voice.dart';

/// Verifies which of a device's voices may read a story, and which one does.
void main() {
  test('any region of the language is accepted however it is written', () {
    for (final locale in <String>['ar-EG', 'ar_SA', 'AR-ae', 'ar', 'ara-EGY']) {
      expect(
        _best(AppLanguage.arabic, <Map<String, String>>[_voice('A', locale)]),
        'A',
        reason: locale,
      );
    }
  });

  test('no language is ever read by the voice of another', () {
    final voices = <Map<String, String>>[
      _voice('English', 'en-US'),
      _voice('Swahili', 'sw-KE'),
      _voice('Southern Sotho', 'sot-ZA'),
      _voice('Unknown', ''),
    ];

    expect(_best(AppLanguage.arabic, voices), isNull);
    expect(_best(AppLanguage.swedish, voices), isNull);
    expect(_best(AppLanguage.somali, voices), isNull);
    expect(_best(AppLanguage.english, voices), 'English');
  });

  test('the exact locale beats a natural voice from another region', () {
    expect(
      _best(AppLanguage.arabic, <Map<String, String>>[
        _voice('Salma (Natural)', 'ar-EG'),
        _voice('Naayf', 'ar_SA'),
      ]),
      'Naayf',
    );
  });

  test('a voice on the device beats every online one', () {
    final aria = _voice('Aria Online (Natural)', 'en-US');
    final albert = _voice('Albert', 'en-GB');
    expect(
      _best(AppLanguage.english, <Map<String, String>>[aria, albert]),
      'Albert',
    );
    expect(
      _best(AppLanguage.english, <Map<String, String>>[aria]),
      'Aria Online (Natural)',
    );

    // Chrome's own online voices say nothing about it in their name.
    final google = _voice('Google US English', 'en-US');
    final susan = _voice('Susan', 'en-GB');
    expect(
      _best(
        AppLanguage.english,
        <Map<String, String>>[google, susan],
        online: <VoiceKey>{(name: 'Google US English', locale: 'en-US')},
      ),
      'Susan',
    );
  });

  test('a natural voice beats a plain one, and a local one a remote one', () {
    expect(
      _best(AppLanguage.english, <Map<String, String>>[
        _voice('David', 'en-US'),
        _voice('Aria (Natural)', 'en-US'),
      ]),
      'Aria (Natural)',
    );
    expect(
      _best(AppLanguage.english, <Map<String, String>>[
        _voice('remote', 'en-US', <String, String>{'network_required': '1'}),
        _voice('local', 'en-US', <String, String>{'network_required': '0'}),
      ]),
      'local',
    );
    expect(
      _best(AppLanguage.english, <Map<String, String>>[
        _voice('Samantha', 'en-US', <String, String>{'quality': 'default'}),
        _voice('Ava', 'en-US', <String, String>{'quality': 'premium'}),
      ]),
      'Ava',
    );
  });

  test('joke voices are only a last resort', () {
    final joke = _voice('Bad News', 'en-US');
    expect(
      _best(AppLanguage.english, <Map<String, String>>[
        joke,
        _voice('Eddy (English (US))', 'en-US'),
        _voice('Daniel', 'en-GB'),
      ]),
      'Daniel',
    );
    expect(_best(AppLanguage.english, <Map<String, String>>[joke]), 'Bad News');
  });

  test('a voice that was never downloaded does not count', () {
    expect(
      _best(AppLanguage.arabic, <Map<String, String>>[
        _voice('ar-xa', 'ar-XA', <String, String>{
          'features': 'networkTimeoutMs\tnotInstalled',
        }),
      ]),
      isNull,
    );
  });

  test('a malformed voice list is read as far as it makes sense', () {
    expect(NarrationVoice.readAll(null), isEmpty);
    expect(
      NarrationVoice.readAll(<Object?>[
        'en-US',
        <Object?, Object?>{'name': 'Nameless place'},
        <Object?, Object?>{'name': 'Zira', 'locale': 'en-US', 'extra': 1},
      ]).single.description,
      <String, String>{'name': 'Zira', 'locale': 'en-US'},
    );
  });
}

/// Name of the voice chosen for [language], or null when none may read it.
String? _best(
  AppLanguage language,
  List<Map<String, String>> voices, {
  Set<VoiceKey> online = const <VoiceKey>{},
}) {
  return NarrationVoice.bestFor(
    language,
    NarrationVoice.readAll(voices, online: online),
  )?.description['name'];
}

/// One voice the way an engine describes it.
Map<String, String> _voice(
  String name,
  String locale, [
  Map<String, String> extra = const <String, String>{},
]) {
  return <String, String>{'name': name, 'locale': locale, ...extra};
}
