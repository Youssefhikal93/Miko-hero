import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/story_generator.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/illustrations/person_reference.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Only the authenticated same-origin web build enables cloud generation.
const cloudBooks = bool.fromEnvironment('CLOUD_BOOKS');

/// Safe failures shown without disclosing prompts or provider internals.
enum CloudFailure implements Exception {
  /// A short AI rate limit was reached; trying again soon can work.
  quota,

  /// The free AI allowance for the day is used up until 00:00 UTC.
  dailyQuota,

  /// A request could not be completed.
  unavailable,

  /// The parent stopped generation.
  cancelled,

  /// This device has no room to keep the work.
  storage,
}

/// Re-encode pixels so camera metadata stays on the device.
Future<String> resizedPortrait(String source) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(base64Decode(source));
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (w, h) {
      return w >= h
          ? const ui.TargetImageSize(width: 448)
          : const ui.TargetImageSize(height: 448);
    },
  );
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw CloudFailure.unavailable;
      return base64Encode(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

/// Which pictures go along with every page.
enum PageReferenceMode {
  /// Only the drawn hero, as before face framing existed.
  drawnOnly,

  /// The real face close-up and the drawn hero.
  ///
  /// The default: the face is the part the drawn hero loses most, and one more
  /// small input costs 5.37 Neurons against about 64 to 110 for the picture.
  faceAndDrawn,
}

/// What every page of one book is drawn from, resolved once per book.
class _Look {
  const _Look({
    required this.gender,
    required this.drawn,
    required this.face,
    required this.appearance,
  });

  final String gender;
  final String drawn;
  final String? face;
  final String appearance;
}

/// Times one picture is asked for before the book is left for the parent.
const cloudPictureAttempts = 3;

/// The controller requires a fresh parent confirmation for each attempt.
/// The browser supplies the site's HTTP authentication on same-origin requests.
class CloudStoryGenerator implements ResumableStoryGenerator {
  /// Creates a generator for this browser session.
  CloudStoryGenerator({
    required this.client,
    required this.store,
    required this.profileFor,
    required this.origin,
    required this.onPicture,
    this.retryDelay = const Duration(seconds: 2),
    this.referenceMode = PageReferenceMode.faceAndDrawn,
  });

  /// Which reference pictures accompany every page.
  final PageReferenceMode referenceMode;

  /// Authenticated same-origin transport.
  final http.Client client;

  /// Device-local reader and PDF image cache.
  final IllustrationStore store;

  /// Resolves the confirmed hero on demand.
  final ChildProfile Function(String) profileFor;

  /// Origin serving the Flutter bundle.
  final Uri origin;

  /// Reports the one-based page number and total.
  final void Function(int, int) onPicture;

  /// Pause before the second attempt at a picture; doubled for the third.
  final Duration retryDelay;
  int _run = 0;

  @override
  Future<void> cancelActiveGeneration() async {
    _run++;
  }

  Future<Map<String, dynamic>> _post(
    String route,
    Map<String, Object> input,
    int run,
  ) async {
    if (run != _run) throw CloudFailure.cancelled;
    if (origin.scheme != 'https') throw CloudFailure.unavailable;
    final response = await client
        .post(
          origin.resolve('/api/$route'),
          headers: {
            'Content-Type': 'application/json',
            'X-Hero-Consent': 'portrait-v1',
          },
          body: jsonEncode(input),
        )
        .timeout(const Duration(minutes: 3));
    if (run != _run) throw CloudFailure.cancelled;
    if (response.statusCode == 429) {
      throw _isDaily(response.bodyBytes)
          ? CloudFailure.dailyQuota
          : CloudFailure.quota;
    }
    if (response.statusCode != 200) throw CloudFailure.unavailable;
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  /// Whether a 429 body says the day's allowance, not a short rate limit.
  bool _isDaily(List<int> body) {
    try {
      final data = jsonDecode(utf8.decode(body));
      return data is Map && data['error'] == 'daily';
    } on Object {
      return false;
    }
  }

  /// Keeps bytes on this device, or says there is no room for them.
  Future<void> _save(String key, List<int> bytes, {String? eTag}) async {
    try {
      await store.write(key, Uint8List.fromList(bytes), eTag: eTag);
    } on Object {
      throw CloudFailure.storage;
    }
  }

  PersonReference _person(ChildProfile profile, String gender) {
    return PersonReference(
      id: profile.id,
      photoBase64: profile.photoBase64,
      gender: gender,
      faceFrame: profile.faceFrame,
      appearance: profile.appearance,
    );
  }

  /// The hero request: the framed face large, plus the whole photo for the
  /// outfit. Photo pixels leave the device only here, after consent.
  Future<Map<String, Object>> _heroInput(PersonReference person) async {
    final face = ReferenceImage(
      role: ReferenceRole.face,
      base64: await faceCropPng(person.photoBase64, person.faceFrame),
    );
    final whole = ReferenceImage(
      role: ReferenceRole.photo,
      base64: await resizedPortrait(person.photoBase64),
    );
    return <String, Object>{
      'gender': person.gender,
      if (person.appearance.isNotEmpty) 'appearance': person.appearance,
      'references': <Object>[face.toJson(), whole.toJson()],
    };
  }

  /// Draws the hero once, without storing it.
  Future<Uint8List> _drawHero(PersonReference person, int run) async {
    final image = await _post('hero', await _heroInput(person), run);
    final png = await resizedPortrait(image['image'] as String);
    if (run != _run) throw CloudFailure.cancelled;
    return base64Decode(png);
  }

  /// A stable slot per person. A changed photo, frame, gender or wording
  /// replaces only this slot, and an older hero is replaced once.
  Future<String> _illustratedHero(PersonReference person, int run) async {
    final key = await person.heroKey();
    final version = await person.heroVersion();
    final cached = await store.read(key);
    if (cached != null && cached.eTag == version) {
      return base64Encode(cached.bytes);
    }
    final bytes = await _drawHero(person, run);
    await _save(key, bytes, eTag: version);
    return base64Encode(bytes);
  }

  /// The hero the parent kept, or the one made automatically for the current
  /// photo, words and frame; null when none matches them.
  Future<Uint8List?> keptHero(ChildProfile profile) async {
    final person = _person(profile, profile.gender.name);
    final cached = await store.read(await person.heroKey());
    if (cached == null || cached.eTag != await person.heroVersion()) {
      return null;
    }
    return cached.bytes;
  }

  /// Draws another version of [profile]'s hero and keeps nothing.
  ///
  /// The candidate lives only in memory until [keepHero] is called.
  Future<Uint8List> drawHeroCandidate(ChildProfile profile) async {
    if (!profile.gender.isSpecified) throw CloudFailure.unavailable;
    return _drawHero(_person(profile, profile.gender.name), _run);
  }

  /// Makes [bytes] the hero every book of [profile] is drawn from, until the
  /// photo, the frame or the words change.
  Future<void> keepHero(ChildProfile profile, Uint8List bytes) async {
    final person = _person(profile, profile.gender.name);
    await _save(
      await person.heroKey(),
      bytes,
      eTag: await person.heroVersion(),
    );
  }

  /// Asks the vision model for the visible features in the framed face.
  ///
  /// Returns plain words for the parent to correct before they are saved.
  Future<String> describeAppearance(ChildProfile profile) async {
    if (!profile.gender.isSpecified) throw CloudFailure.unavailable;
    final result = await _post('appearance', <String, Object>{
      'photo': await faceCropPng(profile.photoBase64, profile.faceFrame),
      'gender': profile.gender.name,
    }, _run);
    final words = result['appearance'];
    if (words is! String || words.trim().isEmpty) {
      throw CloudFailure.unavailable;
    }
    return validChildAppearance(
      words.length > maximumChildAppearanceLength
          ? words.substring(0, maximumChildAppearanceLength)
          : words,
    );
  }

  /// The pictures every page of this child's books is drawn from.
  Future<_Look> _reference(StoryRequest request, int run) async {
    final profile = profileFor(request.profileId);
    final person = _person(profile, request.gender.name);
    final drawn = await _illustratedHero(person, run);
    final face = referenceMode == PageReferenceMode.faceAndDrawn
        ? await faceCropPng(person.photoBase64, person.faceFrame)
        : null;
    return _Look(
      gender: person.gender,
      drawn: drawn,
      face: face,
      appearance: person.appearance,
    );
  }

  /// Draws the picture for [key] from [scene] and keeps it on this device.
  ///
  /// This is the one place a single page picture is asked for, so drawing the
  /// pages of a new book, finishing a stopped one, or drawing one page again
  /// all share its limits: a failed attempt is tried at most
  /// [cloudPictureAttempts] times in all, and a used-up allowance stops it
  /// at once. A picture that arrives after the run was cancelled is not kept.
  Future<void> drawPage(
    StoryRequest request, {
    required String key,
    required String scene,
  }) async {
    final run = _run;
    await _drawPage(request, await _reference(request, run), key, scene, run);
  }

  /// Draws one picture from [scene] and hands the bytes back, keeping nothing.
  ///
  /// Used to offer a parent another version of a page: the current picture is
  /// untouched and the candidate lives only in memory, so closing the screen
  /// leaves nothing behind in storage. Shares [drawPage]'s retry, allowance
  /// and cancellation limits.
  Future<Uint8List> drawCandidate(
    StoryRequest request, {
    required String scene,
  }) async {
    final run = _run;
    final reference = await _reference(request, run);
    return _drawBytes(request, reference, scene, run);
  }

  Future<void> _drawPage(
    StoryRequest request,
    _Look reference,
    String key,
    String scene,
    int run,
  ) async {
    final bytes = await _drawBytes(request, reference, scene, run);
    await _save(key, bytes);
    if (run != _run) {
      await store.removeForStory([key]);
      throw CloudFailure.cancelled;
    }
  }

  Future<Uint8List> _drawBytes(
    StoryRequest request,
    _Look reference,
    String scene,
    int run,
  ) async {
    final references = allocateReferences(<List<ReferenceImage>>[
      <ReferenceImage>[
        if (reference.face != null)
          ReferenceImage(role: ReferenceRole.face, base64: reference.face!),
        ReferenceImage(role: ReferenceRole.drawn, base64: reference.drawn),
      ],
    ]);
    final input = <String, Object>{
      'references': <Object>[for (final image in references) image.toJson()],
      if (reference.appearance.isNotEmpty) 'appearance': reference.appearance,
      'gender': request.gender.name,
      'theme': request.theme,
      'filters': request.prompt.filters.map((f) => f.name).toList(),
      'style': request.presentation.style.name,
      'scene': scene,
    };
    for (var attempt = 1; ; attempt++) {
      try {
        final picture = await _post('picture', input, run);
        final bytes = base64Decode(picture['image'] as String);
        if (run != _run) throw CloudFailure.cancelled;
        return bytes;
      } on CloudFailure catch (failure) {
        if (failure != CloudFailure.unavailable ||
            attempt >= cloudPictureAttempts) {
          rethrow;
        }
      } on Exception {
        if (attempt >= cloudPictureAttempts) throw CloudFailure.unavailable;
      }
      await Future<void>.delayed(retryDelay * (1 << (attempt - 1)));
      if (run != _run) throw CloudFailure.cancelled;
    }
  }

  @override
  Future<StoryBook> generate(StoryRequest request) {
    return resume(request, onDraft: (_) async {});
  }

  @override
  Future<StoryBook> resume(
    StoryRequest request, {
    CloudBookDraft? draft,
    required CloudDraftSaver onDraft,
  }) async {
    final run = ++_run;
    final profile = profileFor(request.profileId);
    final language = request.presentation.language;
    final count = request.presentation.length.pageCount;
    try {
      var book = draft;
      if (book != null && book.pages.length != count) {
        throw CloudFailure.unavailable;
      }
      book ??= await _write(request, profile, run, onDraft);
      final reference = await _reference(request, run);
      for (final (index, page) in book.pages.indexed) {
        final key = book.pictureKey(index);
        if (await _hasPicture(key)) continue;
        onPicture(index + 1, count);
        await _drawPage(request, reference, key, page.scene, run);
      }
      return book.toBook(request, profile.nameIn(language));
    } catch (error) {
      if (error is CloudFailure) rethrow;
      throw CloudFailure.unavailable;
    }
  }

  /// Whether this device already holds the picture for [key].
  Future<bool> _hasPicture(String key) async {
    try {
      return await store.read(key) != null;
    } on Object {
      return false;
    }
  }

  /// Asks for the story text and saves it before any picture is drawn.
  Future<CloudBookDraft> _write(
    StoryRequest request,
    ChildProfile profile,
    int run,
    CloudDraftSaver onDraft,
  ) async {
    final preferences = request.prompt.preferences;
    final count = request.presentation.length.pageCount;
    final result = await _post('story', {
      'filters': request.prompt.filters.map((f) => f.name).toList(),
      'photo': await resizedPortrait(profile.photoBase64),
      'gender': request.gender.name,
      'age': profile.age,
      'language': request.presentation.language.code,
      'count': count,
      'textAmount': request.presentation.textAmount.name,
      if (request.presentation.mood != null)
        'mood': request.presentation.mood!.name,
      'theme': request.theme,
      'moral': request.moral,
      'favorites': preferences.favoriteThings,
      'world': preferences.recurringWorld,
      'exclude': preferences.excludedTopics.map((topic) => topic.name).toList(),
    }, run);
    final raw = (result['pages'] as List).cast<Map<String, Object?>>();
    if (raw.length != count) throw CloudFailure.unavailable;
    final now = DateTime.now().toUtc();
    final draft = CloudBookDraft(
      id: 'cloud-${now.microsecondsSinceEpoch}',
      createdAt: now,
      title: result['title'] as String,
      pages: [
        for (final page in raw)
          CloudDraftPage(
            text: page['text'] as String,
            scene: page['scene'] as String,
          ),
      ],
    );
    if (run != _run) throw CloudFailure.cancelled;
    try {
      await onDraft(draft);
    } on Object {
      throw CloudFailure.storage;
    }
    return draft;
  }
}
