import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show VoidCallback;

import 'package:miko_hero/core/narration/ambience/ambience.dart';
import 'package:web/web.dart' as web;

/// Creates the browser's background-sound player.
AmbiencePlayer createAmbiencePlayer() => WebAmbiencePlayer();

/// Builds quiet rain, waves and a soft hum with the Web Audio API.
///
/// Every level here is deliberately small: the sound sits under a voice and
/// never competes with it, and drops further while a voice speaks.
class WebAmbiencePlayer implements AmbiencePlayer {
  static const _duckedLevel = 0.3;
  static const _fade = 0.4;

  web.AudioContext? _context;
  web.GainNode? _master;
  final List<web.AudioScheduledSourceNode> _sources =
      <web.AudioScheduledSourceNode>[];
  JSFunction? _visibility;
  bool _ducked = false;
  VoidCallback? _interrupted;

  @override
  /// Whether this browser has the Web Audio API.
  bool get isSupported {
    try {
      return web.window.hasProperty('AudioContext'.toJS).toDart;
    } on Object {
      return false;
    }
  }

  @override
  set onInterrupted(VoidCallback? callback) => _interrupted = callback;

  @override
  /// Creates and unlocks the audio context inside the tap that asked for it.
  void prime() {
    if (!isSupported) return;
    try {
      _resume(_context ??= web.AudioContext());
    } on Object {
      // Sound is a comfort; a browser that refuses it just stays quiet.
    }
  }

  @override
  /// Starts [sound] from filtered noise or soft tones, replacing the last one.
  void play(AmbienceSound sound) {
    stop();
    if (!sound.isSound || !isSupported) return;
    try {
      final context = _context ??= web.AudioContext();
      _resume(context);
      final master = context.createGain()
        ..gain.value = _ducked ? _duckedLevel : 1;
      master.connect(context.destination);
      _master = master;
      switch (sound) {
        case AmbienceSound.rain:
          _rain(context, master);
        case AmbienceSound.waves:
          _waves(context, master);
        case AmbienceSound.soft:
          _hum(context, master);
        case AmbienceSound.off:
          break;
      }
      _watchVisibility();
    } on Object {
      stop();
    }
  }

  @override
  /// Eases the level down under a voice and back up afterwards.
  void setDucked({required bool ducked}) {
    _ducked = ducked;
    final context = _context;
    final master = _master;
    if (context == null || master == null) return;
    master.gain.setTargetAtTime(
      ducked ? _duckedLevel : 1,
      context.currentTime,
      _fade,
    );
  }

  @override
  /// Stops every source and forgets the graph.
  void stop() {
    _unwatchVisibility();
    for (final source in _sources) {
      try {
        source.stop();
      } on Object {
        // Already stopped.
      }
    }
    _sources.clear();
    try {
      _master?.disconnect();
    } on Object {
      // Already disconnected.
    }
    _master = null;
  }

  @override
  /// Stops the sound and closes the audio context.
  void dispose() {
    stop();
    final context = _context;
    _context = null;
    _interrupted = null;
    if (context != null) {
      try {
        context.close().toDart.then((_) {}, onError: (Object _) {});
      } on Object {
        // Already closed.
      }
    }
  }

  void _resume(web.AudioContext context) {
    if (context.state == 'running') return;
    context.resume().toDart.then((_) {}, onError: (Object _) {});
  }

  /// Stops the sound, and says so, whenever the tab goes out of sight.
  void _watchVisibility() {
    _unwatchVisibility();
    final listener = ((web.Event event) {
      if (!web.document.hidden) return;
      stop();
      _interrupted?.call();
    }).toJS;
    _visibility = listener;
    web.document.addEventListener('visibilitychange', listener);
  }

  void _unwatchVisibility() {
    final listener = _visibility;
    _visibility = null;
    if (listener != null) {
      web.document.removeEventListener('visibilitychange', listener);
    }
  }

  /// Soft, bright noise: rain on a window.
  void _rain(web.AudioContext context, web.GainNode master) {
    final source = _noise(context, brown: false);
    final high = context.createBiquadFilter()
      ..type = 'highpass'
      ..frequency.value = 900;
    final low = context.createBiquadFilter()
      ..type = 'lowpass'
      ..frequency.value = 6500;
    final level = context.createGain()..gain.value = 0.03;
    source.connect(high);
    high.connect(low);
    low.connect(level);
    level.connect(master);
    source.start();
  }

  /// Deep noise that swells and fades about every eleven seconds.
  void _waves(web.AudioContext context, web.GainNode master) {
    final source = _noise(context, brown: true);
    final low = context.createBiquadFilter()
      ..type = 'lowpass'
      ..frequency.value = 650;
    final level = context.createGain()..gain.value = 0.045;
    final swell = context.createOscillator()..frequency.value = 0.09;
    final depth = context.createGain()..gain.value = 0.035;
    swell.connect(depth);
    depth.connect(level.gain);
    source.connect(low);
    low.connect(level);
    level.connect(master);
    source.start();
    swell.start();
    _sources.add(swell);
  }

  /// Three held notes of a calm chord with a very slow breathing swell.
  void _hum(web.AudioContext context, web.GainNode master) {
    final level = context.createGain()..gain.value = 0.02;
    final breath = context.createOscillator()..frequency.value = 0.12;
    final depth = context.createGain()..gain.value = 0.007;
    breath.connect(depth);
    depth.connect(level.gain);
    level.connect(master);
    for (final frequency in const <double>[130.81, 196.0, 261.63]) {
      final tone = context.createOscillator()..frequency.value = frequency;
      final share = context.createGain()..gain.value = 0.33;
      tone.connect(share);
      share.connect(level);
      tone.start();
      _sources.add(tone);
    }
    breath.start();
    _sources.add(breath);
  }

  /// A looping buffer of white or brown noise, tracked so it can be stopped.
  web.AudioBufferSourceNode _noise(
    web.AudioContext context, {
    required bool brown,
  }) {
    final rate = context.sampleRate.toInt();
    final samples = Float32List(rate * 4);
    final random = math.Random(7);
    var last = 0.0;
    for (var i = 0; i < samples.length; i++) {
      final white = random.nextDouble() * 2 - 1;
      if (brown) {
        last = (last + 0.02 * white) / 1.02;
        samples[i] = last * 3.5;
      } else {
        samples[i] = white;
      }
    }
    final buffer = context.createBuffer(1, samples.length, rate.toDouble())
      ..copyToChannel(samples.toJS, 0);
    final source = context.createBufferSource()
      ..buffer = buffer
      ..loop = true;
    _sources.add(source);
    return source;
  }
}
