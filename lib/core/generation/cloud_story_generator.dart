import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:http/http.dart' as http;
import 'package:miko_hero/core/generation/cloud_access.dart';
import 'package:miko_hero/core/generation/cloud_book_draft.dart';
import 'package:miko_hero/core/generation/cloud_people.dart';
import 'package:miko_hero/core/generation/hero_placeholder.dart';
import 'package:miko_hero/core/generation/series_request.dart';
import 'package:miko_hero/core/generation/story_generator.dart';
import 'package:miko_hero/core/illustrations/face_frame.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/illustrations/person_reference.dart';
import 'package:miko_hero/core/models/app_language.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/family_member.dart';
import 'package:miko_hero/core/models/story_lesson.dart';
import 'package:miko_hero/core/models/story_look_book.dart';
import 'package:miko_hero/core/models/story_memory.dart';
import 'package:miko_hero/core/models/story_models.dart';
import 'package:miko_hero/core/models/story_plot.dart';
import 'package:miko_hero/core/models/story_revision.dart';
import 'package:miko_hero/core/models/story_translation.dart';

/// Whether this build asks the family's Worker for its books.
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

  /// The app has no family password, or the Worker refused the one it has.
  signedOut,

  /// The app was built without a Worker address.
  noAddress,
}

/// The ways a parent can ask for one page to be written again.
enum CloudRewriteKind {
  /// Fewer words, same events.
  shorter,

  /// Easier words and sentences.
  simpler,

  /// Lighter and more playful.
  funnier,

  /// Whatever the parent typed, within the story's safety rules.
  custom,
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

/// Most earlier books summarised for the writer.
const maximumHistoryBooks = 5;

/// Most characters of the favourites and of the recurring world the Worker takes.
const _maximumPreferenceLength = 240;

List<StoryBook> _noBooks(String _) => const <StoryBook>[];

StoryCompanion? _noCompanion(String childId, String companionId) => null;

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

/// Times one page rewrite is asked for before the parent is told it failed.
const cloudRewriteAttempts = 2;

/// Times a whole-book translation is asked for before the parent is told it failed.
const cloudTranslateAttempts = 2;

/// The controller requires a fresh parent confirmation for each attempt.
/// The browser supplies the site's HTTP authentication on same-origin requests;
/// an app outside the browser is given a [CloudLogin] instead.
class CloudStoryGenerator implements ResumableStoryGenerator {
  /// Creates a generator for this session.
  CloudStoryGenerator({
    required this.client,
    required this.store,
    required this.profileFor,
    required this.origin,
    required this.onPicture,
    this.recentBooks = _noBooks,
    this.plotSeed,
    this.retryDelay = const Duration(seconds: 2),
    this.referenceMode = PageReferenceMode.faceAndDrawn,
    this.companionOf = _noCompanion,
    this.login,
  });

  /// How an app outside the browser signs in; null leaves it to the browser.
  final CloudLogin? login;

  /// Finds the saved person a story person stands for, on this device only.
  ///
  /// An id that finds nobody (deleted, or from another device) is not an
  /// error: that person is drawn from words.
  final CompanionLookup companionOf;

  /// Saved people whose photos the parent allowed for the run in progress.
  Set<String> _photoConsent = const <String>{};

  /// Runs [work] with the photos of [people] allowed, and only for as long as
  /// it runs. Without it no saved person's photo ever leaves the device.
  Future<T> withPhotoConsent<T>(
    Set<String> people,
    Future<T> Function() work,
  ) async {
    _photoConsent = Set<String>.of(people);
    try {
      return await work();
    } finally {
      _photoConsent = const <String>{};
    }
  }

  /// Which reference pictures accompany every page.
  final PageReferenceMode referenceMode;

  /// Transport of every request.
  final http.Client client;

  /// Device-local reader and PDF image cache.
  final IllustrationStore store;

  /// Resolves the confirmed hero on demand.
  final ChildProfile Function(String) profileFor;

  /// Origin of the Worker; in a browser, the one serving the Flutter bundle.
  final Uri origin;

  /// Reports the one-based page number and total.
  final void Function(int, int) onPicture;

  /// This child's books, newest first, for avoiding repeated plots.
  ///
  /// Only books of the given profile are ever used.
  final List<StoryBook> Function(String profileId) recentBooks;

  /// Seed for choosing the plot kinds; null picks a fresh one each time.
  final int? plotSeed;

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
    if (origin.scheme != 'https') {
      throw login == null ? CloudFailure.unavailable : CloudFailure.noAddress;
    }
    final response = await _send(
      origin.resolve('/api/$route'),
      jsonEncode(input),
    ).timeout(const Duration(minutes: 3));
    if (run != _run) throw CloudFailure.cancelled;
    if (login != null && response.statusCode == 401) {
      login!.onRefused();
      throw CloudFailure.signedOut;
    }
    if (response.statusCode == 429) {
      throw _isDaily(response.bodyBytes)
          ? CloudFailure.dailyQuota
          : CloudFailure.quota;
    }
    if (response.statusCode != 200) throw CloudFailure.unavailable;
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  /// Posts [body], signing in only where no browser does it.
  Future<http.Response> _send(Uri address, String body) async {
    const headers = <String, String>{
      'Content-Type': 'application/json',
      'X-Hero-Consent': 'portrait-v1',
    };
    final login = this.login;
    if (login == null) {
      return client.post(address, headers: headers, body: body);
    }
    final password = await login.password();
    if (password == null) throw CloudFailure.signedOut;
    final authorization = cloudAuthorization(password);
    if (authorization == null) {
      login.onRefused();
      throw CloudFailure.signedOut;
    }
    final request = http.Request('POST', address)
      ..headers.addAll(headers)
      ..body = body;
    return sendWithCloudLogin(client, request, authorization);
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
  ///
  /// [page] (zero-based) and [pages] pick the shot for this page, and
  /// [lookBook] repeats the story's places, props and companions; leave them
  /// out for a book that has none.
  Future<void> drawPage(
    StoryRequest request, {
    required String key,
    required String scene,
    int? page,
    int? pages,
    StoryLookBook? lookBook,
  }) async {
    final run = _run;
    final reference = await _reference(request, run);
    final shot = _Shot(page, pages, lookBook);
    await _drawPage(request, reference, key, scene, run, shot);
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
    int? page,
    int? pages,
    StoryLookBook? lookBook,
  }) async {
    final run = _run;
    final reference = await _reference(request, run);
    final shot = _Shot(page, pages, lookBook);
    return _drawBytes(request, reference, scene, run, shot);
  }

  Future<void> _drawPage(
    StoryRequest request,
    _Look reference,
    String key,
    String scene,
    int run,
    _Shot shot,
  ) async {
    final bytes = await _drawBytes(request, reference, scene, run, shot);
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
    _Shot shot,
  ) async {
    // The hero always comes first and keeps both of their references; the
    // people on this page share what is left.
    final hero = <ReferenceImage>[
      if (reference.face != null)
        ReferenceImage(role: ReferenceRole.face, base64: reference.face!),
      ReferenceImage(role: ReferenceRole.drawn, base64: reference.drawn),
    ];
    final people = await planPageCast(
      childId: request.profileId,
      scene: scene,
      chosen: request.prompt.memory.people,
      lookBook: shot.lookBook,
      companionOf: companionOf,
      photoConsent: _photoConsent,
      slots: maximumReferenceImages - hero.length,
      cropFace: faceCropPng,
    );
    final references = <ReferenceImage>[...hero, ...people.references];
    final input = <String, Object>{
      ..._referenceInput(request, reference, references),
      if (people.cast.isNotEmpty) 'cast': people.cast,
      'theme': _told(request.theme, request, StoryRequest.maximumIdeaLength),
      'filters': request.prompt.filters.map((f) => f.name).toList(),
      'style': request.presentation.style.name,
      'scene': scene,
      ...shot.withLook(people.look).toJson(),
    };
    return _postPicture('picture', input, run);
  }

  /// The references, appearance and gender every picture request starts from.
  Map<String, Object> _referenceInput(
    StoryRequest request,
    _Look reference,
    List<ReferenceImage> references,
  ) {
    return <String, Object>{
      'references': <Object>[for (final image in references) image.toJson()],
      if (reference.appearance.isNotEmpty) 'appearance': reference.appearance,
      'gender': request.gender.name,
    };
  }

  /// Asks [route] for one picture, retrying like every page picture does.
  Future<Uint8List> _postPicture(
    String route,
    Map<String, Object> input,
    int run,
  ) async {
    for (var attempt = 1; ; attempt++) {
      try {
        final picture = await _post(route, input, run);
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

  /// Draws one cover and hands the bytes back, keeping nothing.
  ///
  /// The cover is one portrait picture composed around the story: the hero
  /// large in the theme's main moment, with its place and one object from
  /// [lookBook], room for a title and no lettering. [scene] is the first
  /// page's scene, used when the story has no look book. It shares the page pictures' retry, allowance and
  /// cancellation limits, and leaves the current cover untouched, so a parent
  /// can keep it until the new one is accepted.
  Future<Uint8List> drawCoverCandidate(
    StoryRequest request, {
    required String scene,
    StoryLookBook? lookBook,
  }) async {
    final run = _run;
    final reference = await _reference(request, run);
    return _coverBytes(request, reference, scene, lookBook, run);
  }

  /// Draws the cover for [key] and keeps it on this device.
  Future<void> drawCover(
    StoryRequest request, {
    required String key,
    required String scene,
    StoryLookBook? lookBook,
  }) async {
    final run = _run;
    final reference = await _reference(request, run);
    await _saveCover(request, reference, key, scene, lookBook, run);
  }

  Future<void> _saveCover(
    StoryRequest request,
    _Look reference,
    String key,
    String scene,
    StoryLookBook? lookBook,
    int run,
  ) async {
    final bytes = await _coverBytes(request, reference, scene, lookBook, run);
    await _save(key, bytes);
    if (run != _run) {
      await store.removeForStory([key]);
      throw CloudFailure.cancelled;
    }
  }

  Future<Uint8List> _coverBytes(
    StoryRequest request,
    _Look reference,
    String scene,
    StoryLookBook? lookBook,
    int run,
  ) {
    final references = allocateReferences(<List<ReferenceImage>>[
      <ReferenceImage>[
        if (reference.face != null)
          ReferenceImage(role: ReferenceRole.face, base64: reference.face!),
        ReferenceImage(role: ReferenceRole.drawn, base64: reference.drawn),
      ],
    ]);
    return _postPicture('cover', <String, Object>{
      ..._referenceInput(request, reference, references),
      'theme': _told(request.theme, request, StoryRequest.maximumIdeaLength),
      'filters': request.prompt.filters.map((f) => f.name).toList(),
      'style': request.presentation.style.name,
      'scene': scene,
      if (lookBook != null) 'look': lookBook.toJson(),
    }, run);
  }

  /// Draws the cover of a book whose pages are done, never failing the book.
  ///
  /// A cover that cannot be drawn (allowance used up, refused, offline, no
  /// room) leaves the book as it was: the shelf falls back to the first
  /// picture or the bundled art. Only the parent stopping the run propagates.
  Future<void> _drawBookCover(
    StoryRequest request,
    _Look reference,
    CloudBookDraft book,
    int run,
  ) async {
    if (await _hasPicture(book.coverKey)) return;
    final count = book.pages.length;
    onPicture(count + 1, count + 1);
    try {
      await _saveCover(
        request,
        reference,
        book.coverKey,
        book.pages.first.scene,
        book.lookBook,
        run,
      );
    } on Object catch (error) {
      if (run != _run || error == CloudFailure.cancelled) {
        throw CloudFailure.cancelled;
      }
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
        onPicture(index + 1, count + 1);
        final shot = _Shot(index, count, book.lookBook);
        await _drawPage(request, reference, key, page.scene, run, shot);
      }
      await _drawBookCover(request, reference, book, run);
      return book.toBook(request, profile.nameIn(language));
    } catch (error) {
      if (error is CloudFailure) rethrow;
      throw CloudFailure.unavailable;
    }
  }

  /// Asks for page [index] of [pages] to be written again and returns the
  /// words, keeping nothing.
  ///
  /// Only that page, the pages either side of it, the lesson, the
  /// language and the pacing go to the Worker, with the hero's name replaced by
  /// `HERO`. [instruction] is a parent's
  /// own note when [kind] is [CloudRewriteKind.custom]; the Worker treats it as
  /// untrusted. Shares the picture requests' allowance and cancellation limits:
  /// a used-up allowance stops at once, and an answer that arrives after a
  /// cancel is dropped.
  Future<String> rewritePage(
    StoryRequest request, {
    required List<String> pages,
    required int index,
    required CloudRewriteKind kind,
    String instruction = '',
  }) async {
    final run = _run;
    final names = _childNames(request);
    String nameless(String value) => namelessText(value, names);
    final input = <String, Object>{
      'kind': kind.name,
      if (kind == CloudRewriteKind.custom)
        'instruction': nameless(instruction.trim()),
      'page': nameless(pages[index]),
      'before': index > 0 ? nameless(pages[index - 1]) : '',
      'after': index < pages.length - 1 ? nameless(pages[index + 1]) : '',
      'ending': index == pages.length - 1,
      'number': index + 1,
      'count': pages.length,
      'age': profileFor(request.profileId).age,
      'language': request.presentation.language.code,
      'heroName': heroPlaceholder,
      'moral': _told(request.moral, request, StoryRequest.maximumIdeaLength),
      'exclude': profileFor(
        request.profileId,
      ).storyPreferences.excludedTopics.map((topic) => topic.name).toList(),
      'filters': request.prompt.filters.map((f) => f.name).toList(),
      if (request.presentation.mood != null)
        'mood': request.presentation.mood!.name,
    };
    final spelled = profileFor(
      request.profileId,
    ).nameIn(request.presentation.language);
    for (var attempt = 1; ; attempt++) {
      try {
        final answer = await _post('rewrite', input, run);
        final words = answer['text'];
        if (words is! String || words.trim().isEmpty) {
          throw CloudFailure.unavailable;
        }
        return words.trim().replaceAll(heroPlaceholder, spelled);
      } on CloudFailure catch (failure) {
        if (failure != CloudFailure.unavailable ||
            attempt >= cloudRewriteAttempts) {
          rethrow;
        }
      } on Exception {
        if (attempt >= cloudRewriteAttempts) throw CloudFailure.unavailable;
      }
      await Future<void>.delayed(retryDelay);
      if (run != _run) throw CloudFailure.cancelled;
    }
  }

  /// Asks for the whole of [story] in [to], keeping nothing.
  ///
  /// One request carries the title and every page, with the hero's name
  /// replaced by `HERO` and no photo. The words come back with `HERO` written
  /// in the spelling this child's profile saved for [to] ([ChildProfile.nameIn]).
  /// An answer with the wrong number of pages, a page that lost the placeholder
  /// its source had, or text longer than a book keeps is
  /// [CloudFailure.unavailable]; a gap is never filled in silently. The result
  /// is unreviewed. Shares the other requests' allowance and cancellation.
  Future<StoryTranslation> translateBook(
    StoryBook story,
    AppLanguage to,
  ) async {
    final run = _run;
    final request = story.content.request;
    final from = request.presentation.language;
    if (to == from) throw CloudFailure.unavailable;
    final profile = profileFor(request.profileId);
    // Every spelling leaves as HERO.
    final names = _childNames(request);
    String nameless(String value) => namelessText(value, names);
    final title = nameless(story.content.title);
    final pages = <String>[
      for (final page in story.content.pages) nameless(page.text),
    ];
    final input = <String, Object>{
      'from': from.code,
      'to': to.code,
      'title': title,
      'pages': pages,
      'age': profile.age,
      'exclude': profile.storyPreferences.excludedTopics
          .map((topic) => topic.name)
          .toList(),
      'filters': request.prompt.filters.map((f) => f.name).toList(),
    };
    final spelled = profile.nameIn(to);
    for (var attempt = 1; ; attempt++) {
      try {
        final answer = await _post('translate', input, run);
        final words = answer['pages'];
        final heading = answer['title'];
        bool keeps(String source, String result) =>
            !source.contains(heroPlaceholder) ||
            result.contains(heroPlaceholder);
        if (heading is! String ||
            words is! List ||
            words.length != pages.length ||
            words.any((page) => page is! String || page.trim().isEmpty) ||
            heading.trim().isEmpty ||
            !keeps(title, heading) ||
            [
              for (var i = 0; i < pages.length; i++)
                keeps(pages[i], words[i] as String),
            ].contains(false)) {
          throw CloudFailure.unavailable;
        }
        String personal(String value) =>
            value.trim().replaceAll(heroPlaceholder, spelled);
        final result = StoryTranslation(
          language: to,
          title: personal(heading),
          pages: <String>[for (final page in words) personal(page as String)],
        );
        if (result.title.length > maximumStoryTitleLength ||
            result.pages.any(
              (page) => page.length > maximumStoryPageTextLength,
            )) {
          throw CloudFailure.unavailable;
        }
        return result;
      } on CloudFailure catch (failure) {
        if (failure != CloudFailure.unavailable ||
            attempt >= cloudTranslateAttempts) {
          rethrow;
        }
      } on Exception {
        if (attempt >= cloudTranslateAttempts) throw CloudFailure.unavailable;
      }
      await Future<void>.delayed(retryDelay);
      if (run != _run) throw CloudFailure.cancelled;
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

  /// A short summary of this child's last books, or nothing when there are none.
  ///
  /// At most [maximumHistoryBooks], same child only, with each field cut to the
  /// lengths the Worker accepts. The Worker keeps none of it.
  Map<String, Object> _history(String profileId) {
    final books = <Map<String, Object>>[];
    for (final book in recentBooks(profileId)) {
      if (books.length >= maximumHistoryBooks) break;
      if (book.content.request.profileId != profileId) continue;
      // The writer never learns the child's name, in earlier titles either.
      final request = book.content.request;
      final title = _cut(_nameless(book.content.title, request), 80);
      final theme = _cut(_nameless(request.theme, request), 120);
      if (title.isEmpty || theme.isEmpty) continue;
      final plot = book.content.plot;
      books.add({
        'title': title,
        'theme': theme,
        if (plot != null) ...plot.toJson(),
      });
    }
    return books.isEmpty ? const {} : {'history': books};
  }

  /// Every spelling of the child's name.
  Set<String> _childNames(StoryRequest request) {
    final profile = profileFor(request.profileId);
    return <String>{
      request.heroName,
      profile.name,
      for (final language in AppLanguage.values) profile.nameIn(language),
    };
  }

  /// [value] with every spelling of the child's name replaced.
  String _nameless(String value, StoryRequest request) =>
      namelessText(value, _childNames(request));

  /// What a parent typed, as it may leave the device: without the child's
  /// name and within the [most] characters the Worker accepts.
  String _told(String value, StoryRequest request, int most) =>
      _cut(_nameless(value, request), most);

  static String _cut(String value, int most) {
    final one = value.replaceAll(RegExp(r'\s+'), ' ').trim();
    return one.length <= most ? one : one.substring(0, most).trimRight();
  }

  /// What a parent wrote about each saved person in [request], by their id.
  Map<String, String> _savedLooks(StoryRequest request) {
    final looks = <String, String>{};
    for (final person in request.prompt.memory.people) {
      final id = person.memberId;
      final words = id == null ? null : companionOf(request.profileId, id);
      if (id != null && words != null && words.looks.trim().isNotEmpty) {
        looks[id] = _told(words.looks, request, maximumCastLooksLength);
      }
    }
    return looks;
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
      'polish': true,
      'filters': request.prompt.filters.map((f) => f.name).toList(),
      'photo': await resizedPortrait(profile.photoBase64),
      'gender': request.gender.name,
      'age': profile.age,
      'language': request.presentation.language.code,
      'count': count,
      'textAmount': request.presentation.textAmount.name,
      if (request.presentation.mood != null)
        'mood': request.presentation.mood!.name,
      'theme': _told(request.theme, request, StoryRequest.maximumIdeaLength),
      'moral': _told(request.moral, request, StoryRequest.maximumIdeaLength),
      'favorites': _told(
        preferences.favoriteThings,
        request,
        _maximumPreferenceLength,
      ),
      'world': _told(
        preferences.recurringWorld,
        request,
        _maximumPreferenceLength,
      ),
      'exclude': preferences.excludedTopics.map((topic) => topic.name).toList(),
      if (!request.prompt.memory.isEmpty)
        'memory': StoryMemory.cleaned(
          event: _nameless(request.prompt.memory.event, request),
          object: _nameless(request.prompt.memory.object, request),
          people: request.prompt.memory.people,
        ).toRequestJson(looks: _savedLooks(request)),
      if (request.prompt.birthday != null)
        'birthday': request.prompt.birthday!
            .withHighlights(
              request.prompt.birthday!.highlights.map(
                (highlight) => _nameless(highlight, request),
              ),
            )
            .toWorkerJson(),
      'seed': plotSeed ?? Random().nextInt(1 << 30),
      ..._history(request.profileId),
      ...seriesRequestJson(request.series, _childNames(request)),
    }, run);
    final raw = (result['pages'] as List).cast<Map<String, Object?>>();
    if (raw.length != count) throw CloudFailure.unavailable;
    final now = DateTime.now().toUtc();
    final draft = CloudBookDraft(
      id: 'cloud-${now.microsecondsSinceEpoch}',
      createdAt: now,
      title: result['title'] as String,
      plot: StoryPlot.tryParse(result['plot']),
      pages: [
        for (final page in raw)
          CloudDraftPage(
            text: page['text'] as String,
            scene: page['scene'] as String,
          ),
      ],
      lookBook: StoryLookBook.tryParse(result['look']),
      lesson: StoryLesson.tryParse(result['lesson']),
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

/// Which page of how many is drawn, and the story's look book.
///
/// Sent with every picture request so the Worker can pick the framing and
/// repeat the parts of the look book that belong to the page. Without a page
/// position or a look book it adds nothing.
class _Shot {
  const _Shot(this.page, this.pages, this.lookBook);

  final int? page;
  final int? pages;
  final StoryLookBook? lookBook;

  /// The same shot with [book] as the look book (null leaves nothing to send).
  _Shot withLook(StoryLookBook? book) => _Shot(page, pages, book);

  Map<String, Object> toJson() => <String, Object>{
    if (page != null && pages != null) 'page': page!,
    if (page != null && pages != null) 'pages': pages!,
    if (lookBook != null) 'look': lookBook!.toJson(),
  };
}
