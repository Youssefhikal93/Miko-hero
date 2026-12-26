import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:miko_hero/core/narration/clips/clip_audio.dart';
import 'package:miko_hero/core/narration/clips/narration_clip.dart';
import 'package:web/web.dart' as web;

/// Creates the browser recorder.
ClipRecorder createClipRecorder() => WebClipRecorder();

/// Creates the browser player.
ClipPlayer createClipPlayer() => WebClipPlayer();

/// Formats the browser may record, best first.
///
/// Chrome and Firefox take WebM or Ogg. iPhone Safari takes none of those and
/// records MP4 (AAC), so the list ends with it; the empty string lets the
/// browser choose when it names none of them.
const clipRecordingFormats = <String>[
  'audio/webm;codecs=opus',
  'audio/webm',
  'audio/ogg;codecs=opus',
  'audio/mp4',
  'audio/aac',
];

/// Records one take with MediaRecorder and always stops the microphone.
class WebClipRecorder implements ClipRecorder {
  web.MediaStream? _stream;
  web.MediaRecorder? _recorder;
  final List<web.Blob> _chunks = <web.Blob>[];
  Completer<RecordedAudio>? _stopped;
  int _epoch = 0;

  @override
  /// Whether this browser exposes a microphone API in a secure page.
  bool get isSupported {
    try {
      return web.window.isSecureContext &&
          web.window.navigator.hasProperty('mediaDevices'.toJS).toDart &&
          web.window.hasProperty('MediaRecorder'.toJS).toDart;
    } on Object {
      return false;
    }
  }

  @override
  /// Asks for the microphone and starts recording the parent's voice.
  Future<void> start() async {
    if (!isSupported) {
      throw const ClipRecordingException(ClipRecordingFailure.unsupported);
    }
    cancel();
    final epoch = ++_epoch;
    web.MediaStream stream;
    try {
      stream = await web.window.navigator.mediaDevices
          .getUserMedia(web.MediaStreamConstraints(audio: true.toJS))
          .toDart;
    } on Object catch (error) {
      if (epoch != _epoch) throw const ClipRecordingCancelled();
      throw ClipRecordingException(_classify(error));
    }
    if (epoch != _epoch) {
      // The parent left while the prompt was open: let go of the microphone.
      _stopTracks(stream);
      throw const ClipRecordingCancelled();
    }
    try {
      _stream = stream;
      final format = clipRecordingFormats.firstWhere(
        (candidate) => web.MediaRecorder.isTypeSupported(candidate),
        orElse: () => '',
      );
      final recorder = format.isEmpty
          ? web.MediaRecorder(stream)
          : web.MediaRecorder(
              stream,
              web.MediaRecorderOptions(mimeType: format),
            );
      _recorder = recorder;
      _chunks.clear();
      recorder.ondataavailable = ((web.BlobEvent event) {
        if (event.data.size > 0) _chunks.add(event.data);
      }).toJS;
      recorder.start();
    } on Object {
      cancel();
      throw const ClipRecordingException(ClipRecordingFailure.failed);
    }
  }

  @override
  /// Ends the take and returns its audio, with the microphone released.
  Future<RecordedAudio> stop() {
    final recorder = _recorder;
    if (recorder == null || recorder.state != 'recording') {
      cancel();
      throw const ClipRecordingException(ClipRecordingFailure.failed);
    }
    final completer = Completer<RecordedAudio>();
    _stopped = completer;
    final type = recorder.mimeType;
    recorder.onstop = ((web.Event event) {
      final chunks = List<web.Blob>.of(_chunks);
      _release();
      _assemble(chunks, type).then(
        completer.complete,
        onError: (Object _) {
          completer.completeError(
            const ClipRecordingException(ClipRecordingFailure.failed),
          );
        },
      );
    }).toJS;
    try {
      recorder.stop();
    } on Object {
      cancel();
      throw const ClipRecordingException(ClipRecordingFailure.failed);
    }
    // The stop event releases the microphone; if the browser never sends it,
    // give up after a moment so the microphone is not held indefinitely.
    return completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        cancel();
        throw const ClipRecordingException(ClipRecordingFailure.failed);
      },
    );
  }

  @override
  /// Stops the microphone and drops the take; harmless when nothing records.
  void cancel() {
    _epoch++;
    final pending = _stopped;
    _stopped = null;
    final recorder = _recorder;
    if (recorder != null) {
      recorder.ondataavailable = null;
      recorder.onstop = null;
      try {
        if (recorder.state != 'inactive') recorder.stop();
      } on Object {
        // Already stopped.
      }
    }
    _chunks.clear();
    _release();
    if (pending != null && !pending.isCompleted) {
      pending.completeError(const ClipRecordingCancelled());
    }
  }

  void _release() {
    _stopTracks(_stream);
    _stream = null;
    _recorder = null;
  }

  void _stopTracks(web.MediaStream? stream) {
    if (stream == null) return;
    for (final track in stream.getTracks().toDart) {
      track.stop();
    }
  }

  Future<RecordedAudio> _assemble(List<web.Blob> chunks, String type) async {
    final blob = web.Blob(chunks.toJS, web.BlobPropertyBag(type: type));
    final buffer = await blob.arrayBuffer().toDart;
    final bytes = buffer.toDart.asUint8List();
    final mime = isUsableClipMimeType(type) ? type : 'audio/mp4';
    if (bytes.isEmpty) {
      throw const ClipRecordingException(ClipRecordingFailure.failed);
    }
    return RecordedAudio(bytes: bytes, mimeType: mime);
  }

  ClipRecordingFailure _classify(Object error) {
    final description = '$error';
    if (description.contains('NotAllowed') ||
        description.contains('Permission') ||
        description.contains('SecurityError')) {
      return ClipRecordingFailure.denied;
    }
    if (description.contains('NotFound') ||
        description.contains('OverconstrainedError')) {
      return ClipRecordingFailure.noMicrophone;
    }
    return ClipRecordingFailure.failed;
  }
}

/// Plays clips through one reused audio element, which Safari keeps unlocked.
class WebClipPlayer implements ClipPlayer {
  web.HTMLAudioElement? _audio;
  String? _url;
  Completer<void>? _playing;

  // A one-sample silent WAV used only to unlock output from a tap.
  static const _silence =
      'data:audio/wav;base64,UklGRiQAAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQAAAAA=';

  @override
  /// Unlocks sound output; must run inside the tap that starts playback.
  void prime() {
    final audio = _audio ??= web.HTMLAudioElement();
    if (_playing != null) return;
    audio.src = _silence;
    audio.play().toDart.then((_) {}, onError: (Object _) {});
  }

  @override
  /// Plays [clip] to its end, a stop, or a playback failure.
  Future<void> play(NarrationClip clip) async {
    await stop();
    final audio = _audio ??= web.HTMLAudioElement();
    final blob = web.Blob(
      <JSAny>[clip.bytes.toJS].toJS,
      web.BlobPropertyBag(type: clip.mimeType),
    );
    final url = web.URL.createObjectURL(blob);
    _url = url;
    final done = Completer<void>();
    _playing = done;
    audio.onended = ((web.Event event) {
      if (!done.isCompleted) done.complete();
    }).toJS;
    audio.onerror = ((web.Event event) {
      if (!done.isCompleted) {
        done.completeError(const ClipPlaybackException());
      }
    }).toJS;
    audio.src = url;
    try {
      await audio.play().toDart;
      await done.future;
    } on Object {
      if (!identical(_playing, done)) return;
      if (!done.isCompleted) done.complete();
      throw const ClipPlaybackException();
    } finally {
      if (identical(_playing, done)) await stop();
    }
  }

  @override
  /// Stops playback and frees the clip's memory.
  Future<void> stop() async {
    final done = _playing;
    _playing = null;
    final audio = _audio;
    if (audio != null) {
      audio.onended = null;
      audio.onerror = null;
      audio.pause();
    }
    final url = _url;
    _url = null;
    if (url != null) web.URL.revokeObjectURL(url);
    if (done != null && !done.isCompleted) done.complete();
  }

  @override
  /// Releases the audio element.
  void dispose() {
    unawaited(stop());
    _audio?.removeAttribute('src');
    _audio = null;
  }
}
