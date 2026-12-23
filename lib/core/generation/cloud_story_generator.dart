import 'dart:convert';
import 'dart:ui' as ui;
import 'package:cryptography/cryptography.dart';
import 'package:http/http.dart' as http;
import 'package:miko_hero/core/ai_connection/bridge_story_provenance.dart';
import 'package:miko_hero/core/generation/story_generator.dart';
import 'package:miko_hero/core/illustrations/illustration_store.dart';
import 'package:miko_hero/core/models/child_profile.dart';
import 'package:miko_hero/core/models/story_models.dart';

/// Only the authenticated same-origin web build enables cloud generation.
const cloudBooks = bool.fromEnvironment('CLOUD_BOOKS');

/// Safe failures shown without disclosing prompts or provider internals.
enum CloudFailure implements Exception {
  /// The AI allowance or rate limit was reached.
  quota,

  /// A request could not be completed.
  unavailable,

  /// The parent stopped generation.
  cancelled,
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

/// The controller requires a fresh parent confirmation for each attempt.
/// The browser supplies the site's HTTP authentication on same-origin requests.
class CloudStoryGenerator implements CancellableStoryGenerator {
  /// Creates a generator for this browser session.
  CloudStoryGenerator({
    required this.client,
    required this.store,
    required this.profileFor,
    required this.origin,
    required this.onPicture,
  });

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
    if (response.statusCode == 429) throw CloudFailure.quota;
    if (response.statusCode != 200) throw CloudFailure.unavailable;
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  /// A stable slot per profile. A new source photo replaces only this slot.
  Future<String> _illustratedHero(
    ChildProfile profile,
    Map<String, String> input,
    int run,
  ) async {
    final digest = Sha256();
    final id = await digest.hash(utf8.encode(profile.id));
    final key =
        'hero-${id.bytes.take(24).map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
    final source = await digest.hash(base64Decode(profile.photoBase64));
    final version = 'v1-${input['gender']}-${base64Url.encode(source.bytes)}';
    final cached = await store.read(key);
    if (cached != null && cached.eTag == version) {
      return base64Encode(cached.bytes);
    }
    final image = await _post('hero', input, run);
    final png = await resizedPortrait(image['image'] as String);
    if (run != _run) throw CloudFailure.cancelled;
    await store.write(key, base64Decode(png), eTag: version);
    return png;
  }

  @override
  Future<StoryBook> generate(StoryRequest request) async {
    final run = ++_run;
    final profile = profileFor(request.profileId);
    final language = request.presentation.language;
    final count = request.presentation.length.pageCount;
    final preferences = request.prompt.preferences;
    final written = <String>[];
    try {
      final common = {
        'photo': await resizedPortrait(profile.photoBase64),
        'gender': request.gender.name,
      };
      final filters = request.prompt.filters.map((f) => f.name).toList();
      final result = await _post('story', {
        'filters': filters,
        ...common,
        'age': profile.age,
        'language': language.code,
        'count': count,
        'textAmount': request.presentation.textAmount.name,
        'theme': request.theme,
        'moral': request.moral,
        'favorites': preferences.favoriteThings,
        'world': preferences.recurringWorld,
        'exclude': preferences.excludedTopics
            .map((topic) => topic.name)
            .toList(),
      }, run);
      final raw = (result['pages'] as List).cast<Map<String, Object?>>();
      if (raw.length != count) throw CloudFailure.unavailable;
      final reference = await _illustratedHero(profile, common, run);
      final now = DateTime.now().toUtc();
      final id = 'cloud-${now.microsecondsSinceEpoch}';
      final pages = <StoryPage>[];
      String personalized(String value) =>
          value.replaceAll('HERO', profile.nameIn(language));
      for (final (index, page) in raw.indexed) {
        final scene = page['scene'] as String;
        onPicture(index + 1, count);
        final picture = await _post('picture', {
          'photo': reference,
          'gender': request.gender.name,
          'theme': request.theme,
          'filters': filters,
          'style': request.presentation.style.name,
          'scene': scene,
        }, run);
        final key = '$id-$index';
        await store.write(key, base64Decode(picture['image'] as String));
        written.add(key);
        if (run != _run) throw CloudFailure.cancelled;
        pages.add(
          StoryPage(
            number: index + 1,
            text: personalized(page['text'] as String),
            sceneDescription: BridgeStoryProvenance(
              scene: scene.replaceAll(bridgeProvenanceSeparator, ' - '),
              storyId: id,
              illustrationId: key,
            ).toSceneDescription(),
          ),
        );
      }
      return StoryBook(
        id: id,
        createdAt: now,
        reviewStatus: StoryReviewStatus.draft,
        content: StoryContent(
          title: personalized(result['title'] as String),
          request: request,
          pages: pages,
        ),
      );
    } catch (error) {
      if (written.isNotEmpty) await store.removeForStory(written);
      if (error is CloudFailure) rethrow;
      throw CloudFailure.unavailable;
    }
  }
}
