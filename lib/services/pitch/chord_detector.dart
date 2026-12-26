import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_litert/flutter_litert.dart';

import '../../data/harp/harp_config.dart';
import 'pitch_analyzer.dart';

/// Which plain notes were sounding together at one moment. Empty for
/// silence, or for sound that isn't plain notes (a bend, say).
class ChordReading {
  const ChordReading({required this.timeSeconds, required this.notes});

  /// On the same clock as [PitchFrame.timeSeconds].
  final double timeSeconds;
  final List<HarpNote> notes;
}

/// Hears several notes at once, using Spotify's Basic Pitch model and what a
/// harmonica can physically do.
///
/// The model gives a likelihood for every piano key. A harp can only sound
/// holes side by side, or two holes with the tongue covering those between,
/// all on one breath, so the best-scoring *playable* shape is chosen rather
/// than trusting each key by itself.
class ChordDetector {
  ChordDetector({required Uint8List model, required this.harp})
    : _model = Interpreter.fromBuffer(model) {
    _model.allocateTensors();
    _shapes = _playableShapes();
  }

  final HarpConfig harp;
  final Interpreter _model;
  late final List<List<HarpNote>> _shapes;

  /// Fixed by the model: two seconds, less a little, at half our rate.
  static const _modelSamples = 43844;
  static const _modelRateHz = pitchSampleRateHz / 2;
  static const _modelFrames = 172;
  static const _modelKeys = 88;
  static const _framesPerSecond = _modelRateHz / 256;
  static const _lowestKeyMidi = 21;

  /// Index of the "is this key sounding" output; the other outputs are note
  /// starts and fine pitch.
  static const _sustainedOutput = 1;

  static const _readingEverySamples = 5512; // a quarter of a second
  static const _soundingLikelihood = 0.3;
  static const _silenceRms = 0.01;

  final Float32List _sound = Float32List(_modelSamples);
  int _sinceReading = 0;
  int _samplesSeen = 0;

  /// Halves the sample rate, filtering first so that sounds too high for the
  /// lower rate don't fold back as false notes.
  static final Float64List _filter = _halfRateFilter();
  final Float64List _filterHistory = Float64List(_filter.length);
  int _filterAt = 0;

  int? _lowByte;

  List<ChordReading> add(Uint8List bytes) {
    final readings = <ChordReading>[];
    for (final byte in bytes) {
      final low = _lowByte;
      if (low == null) {
        _lowByte = byte;
        continue;
      }
      _lowByte = null;
      final value = (byte << 8) | low;
      _filterHistory[_filterAt] =
          (value >= 0x8000 ? value - 0x10000 : value) / 32768;
      _filterAt = (_filterAt + 1) % _filter.length;
      _samplesSeen++;
      if (_samplesSeen.isOdd) continue;

      // Collected at the end of the buffer's last quarter-second and shifted
      // down just before each reading.
      if (_sinceReading == 0) {
        _sound.setRange(
          0,
          _modelSamples - _readingEverySamples,
          _sound,
          _readingEverySamples,
        );
      }
      _sound[_modelSamples - _readingEverySamples + _sinceReading] =
          _filtered();
      if (++_sinceReading < _readingEverySamples) continue;

      _sinceReading = 0;
      readings.add(
        ChordReading(
          timeSeconds: _samplesSeen / pitchSampleRateHz,
          notes: _read(),
        ),
      );
    }
    return readings;
  }

  void dispose() => _model.close();

  double _filtered() {
    var sum = 0.0;
    for (var i = 0; i < _filter.length; i++) {
      sum += _filter[i] * _filterHistory[(_filterAt + i) % _filter.length];
    }
    return sum;
  }

  static Float64List _halfRateFilter() {
    const length = 31;
    final taps = Float64List(length);
    for (var i = 0; i < length; i++) {
      final x = i - (length - 1) / 2;
      final sinc = x == 0 ? 0.5 : math.sin(math.pi * x / 2) / (math.pi * x);
      final window = 0.5 - 0.5 * math.cos(2 * math.pi * (i + 1) / (length + 1));
      taps[i] = sinc * window;
    }
    return taps;
  }

  List<HarpNote> _read() {
    var energy = 0.0;
    for (var i = _modelSamples - _readingEverySamples; i < _modelSamples; i++) {
      energy += _sound[i] * _sound[i];
    }
    if (math.sqrt(energy / _readingEverySamples) < _silenceRms) return const [];

    _model.getInputTensor(0).data = _sound.buffer.asUint8List();
    _model.invoke();
    final raw = _model.getOutputTensor(_sustainedOutput).data;
    final likelihood = Float32List.fromList(
      raw.buffer.asFloat32List(raw.offsetInBytes, _modelFrames * _modelKeys),
    );

    final shape = _bestShape(likelihood);
    return shape == null ? const [] : _settleOctave(shape, likelihood);
  }

  /// Runs of one to four holes, and two holes with two or three covered
  /// between them.
  List<List<HarpNote>> _playableShapes() {
    final shapes = <List<HarpNote>>[];
    for (final breath in Breath.values) {
      final notes = [
        for (final tone in harp.tones)
          if (tone.breath == breath) HarpNote(tone),
      ]..sort((a, b) => a.tone.hole.compareTo(b.tone.hole));
      for (var first = 0; first < notes.length; first++) {
        for (var count = 1; count <= 4; count++) {
          if (first + count <= notes.length) {
            shapes.add(notes.sublist(first, first + count));
          }
        }
        for (final apart in [3, 4]) {
          if (first + apart < notes.length) {
            shapes.add([notes[first], notes[first + apart]]);
          }
        }
      }
    }
    return shapes;
  }

  List<HarpNote>? _bestShape(Float32List likelihood) {
    const recentFrames = 12;
    double evidence(HarpNote note) =>
        _logit(
          _average(likelihood, note, _modelFrames - recentFrames, _modelFrames),
        ) -
        _logit(_soundingLikelihood);

    List<HarpNote>? best;
    var bestScore = 0.0;
    for (final shape in _shapes) {
      final score = shape.map(evidence).reduce((a, b) => a + b);
      if (score > bestScore) {
        bestScore = score;
        best = shape;
      }
    }
    return best;
  }

  /// A note's overtones include the note an octave above, so the model often
  /// can't tell one note from an octave. Two real reeds, though, are never
  /// perfectly in tune with each other, so where they overlap the sound
  /// wavers; one reed alone doesn't.
  List<HarpNote> _settleOctave(List<HarpNote> shape, Float32List likelihood) {
    final low = shape.first;
    final octave = _octaveAbove(low);
    if (octave == null) return shape;

    final apart = octave.tone.hole - low.tone.hole;
    final isRun = shape.last.tone.hole - low.tone.hole == shape.length - 1;
    final couldBeSplit =
        shape.length == 1 || (shape.length == 2 && shape.last == octave);
    final couldBeFourHoles = isRun && shape.length >= 3 && apart == 3;
    if (!couldBeSplit && !couldBeFourHoles) return shape;

    final sounding = _octaveIsSounding(
      low,
      octave,
      likelihood,
      alone: couldBeSplit,
    );
    final middle = [
      for (final note in shape)
        if (note != octave) note,
    ];
    return sounding ? [...middle, octave] : middle;
  }

  HarpNote? _octaveAbove(HarpNote low) {
    for (final tone in harp.tones) {
      if (tone.breath == low.tone.breath &&
          (centsBetween(tone.frequencyHz, low.frequencyHz) - 1200).abs() < 1) {
        return HarpNote(tone);
      }
    }
    return null;
  }

  bool _octaveIsSounding(
    HarpNote low,
    HarpNote octave,
    Float32List likelihood, {
    required bool alone,
  }) {
    // How long the low note has been sounding, up to 0.8 seconds.
    final longest = (_framesPerSecond * 0.8).round();
    var frames = 0;
    while (frames < longest &&
        likelihood[(_modelFrames - 1 - frames) * _modelKeys + _key(low)] >
            _soundingLikelihood) {
      frames++;
    }
    // Skip the first tenth of a second, while the reeds are still starting.
    frames -= (_framesPerSecond * 0.1).round();
    if (frames < _framesPerSecond * 0.25) {
      return _average(likelihood, octave, _modelFrames - 12, _modelFrames) >
          _soundingLikelihood;
    }

    final wavering = _overtoneWavering(low, (frames * 256).round());
    // Weights fitted to 576 synthetic notes and octaves, with natural breath
    // wobble; see BUILD_LOG.md.
    final score =
        3.1 *
            _logit(
              _average(likelihood, octave, _modelFrames - frames, _modelFrames),
            ) +
        19.2 * (wavering[1] - wavering[0]) +
        // In a chord, other holes share this overtone and waver it too.
        (alone ? 10.6 * (wavering[3] - wavering[2]) : 0) +
        1.3;
    return score > 0;
  }

  /// How much each of the first four overtones of [note] varies in loudness
  /// over the last [samples] samples.
  List<double> _overtoneWavering(HarpNote note, int samples) {
    const window = 2048;
    const hop = 512;
    final levels = List.generate(4, (_) => <double>[]);
    for (
      var start = _modelSamples - samples;
      start + window <= _modelSamples;
      start += hop
    ) {
      for (var overtone = 1; overtone <= 4; overtone++) {
        final hz = note.frequencyHz * overtone;
        levels[overtone - 1].add(
          hz >= _modelRateHz / 2
              ? 0
              : math.log(
                  [0.995, 1.0, 1.005]
                          .map(
                            (detune) => _loudness(start, window, hz * detune),
                          )
                          .reduce(math.max) +
                      1e-6,
                ),
        );
      }
    }
    return [for (final level in levels) _spread(level)];
  }

  /// Loudness of one exact frequency (Goertzel's method, with a Hann window).
  double _loudness(int start, int length, double hz) {
    final step = 2 * math.pi * hz / _modelRateHz;
    final coefficient = 2 * math.cos(step);
    var s1 = 0.0, s2 = 0.0;
    for (var i = 0; i < length; i++) {
      final window = _hann[i];
      final s0 = _sound[start + i] * window + coefficient * s1 - s2;
      s2 = s1;
      s1 = s0;
    }
    return math.sqrt(math.max(0, s1 * s1 + s2 * s2 - coefficient * s1 * s2));
  }

  static final Float64List _hann = Float64List.fromList([
    for (var i = 0; i < 2048; i++) 0.5 - 0.5 * math.cos(2 * math.pi * i / 2047),
  ]);

  static double _spread(List<double> values) {
    if (values.isEmpty) return 0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    var sum = 0.0;
    for (final v in values) {
      sum += (v - mean) * (v - mean);
    }
    return math.sqrt(sum / values.length);
  }

  double _average(Float32List likelihood, HarpNote note, int from, int to) {
    var sum = 0.0;
    for (var frame = from; frame < to; frame++) {
      sum += likelihood[frame * _modelKeys + _key(note)];
    }
    return sum / (to - from);
  }

  static int _key(HarpNote note) =>
      (69 + centsBetween(note.frequencyHz, 440) / 100).round() - _lowestKeyMidi;

  static double _logit(double p) {
    final safe = p.clamp(0.001, 0.999);
    return math.log(safe / (1 - safe));
  }
}
