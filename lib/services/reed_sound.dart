import 'dart:math' as math;
import 'dart:typed_data';

import '../data/harp/harp_config.dart';
import 'pitch/pitch_analyzer.dart';

const _plainSeconds = 0.9;
const _moveSeconds = 0.7;
const _targetSeconds = 1.5;
const _totalSeconds = _plainSeconds + _moveSeconds + _targetSeconds;

/// How long [demonstrationWav] plays.
const demonstrationLength = Duration(milliseconds: (_totalSeconds * 1000) ~/ 1);

/// Loudness of each overtone; a reed's are strong, which gives the harp its
/// bite.
const _overtones = [0.6, 1.0, 0.8, 0.6, 0.4, 0.3, 0.2, 0.12];

/// A computer-made reed sound for "Hear it": the plain note, then the move
/// to [target]. A bend slides down; an overbend jumps up, as on a real harp.
Uint8List demonstrationWav(HarpNote target) {
  final length = (_totalSeconds * pitchSampleRateHz).round();
  final samples = Int16List(length);
  final loudest = _overtones.reduce((a, b) => a + b);
  var phase = 0.0;
  for (var i = 0; i < length; i++) {
    final time = i / pitchSampleRateHz;
    final moved = target.isOverbend
        ? (time < _plainSeconds + _moveSeconds / 2 ? 0.0 : 1.0)
        : _ease((time - _plainSeconds) / _moveSeconds);
    final hz =
        target.tone.frequencyHz *
        math.pow(2, -target.bendSemitones * moved / 12);
    phase += 2 * math.pi * hz / pitchSampleRateHz;

    var value = 0.0;
    for (var n = 0; n < _overtones.length; n++) {
      value += _overtones[n] * math.sin(phase * (n + 1));
    }
    // Fade in and out so it doesn't click.
    final fade = math.min(
      1.0,
      math.min(time / 0.03, (_totalSeconds - time) / 0.08),
    );
    samples[i] = (value / loudest * fade * 0.8 * 32767).round();
  }
  return _wav(samples);
}

double _ease(double x) {
  final t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

Uint8List _wav(Int16List samples) {
  final bytes = ByteData(44 + samples.length * 2);
  void text(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      bytes.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  bytes.setUint32(4, 36 + samples.length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little); // plain PCM
  bytes.setUint16(22, 1, Endian.little); // one channel
  bytes.setUint32(24, pitchSampleRateHz, Endian.little);
  bytes.setUint32(28, pitchSampleRateHz * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  text(36, 'data');
  bytes.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    bytes.setInt16(44 + i * 2, samples[i], Endian.little);
  }
  return bytes.buffer.asUint8List();
}
