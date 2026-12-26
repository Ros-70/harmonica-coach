import 'dart:typed_data';

import '../../data/models/app_settings.dart';
import 'pitch_tracker.dart';

/// What was sounding at one moment. [frequencyHz] is null for silence.
class PitchFrame {
  const PitchFrame({required this.timeSeconds, required this.frequencyHz});

  /// Counted in recorded sound since listening began, not by the clock, so
  /// it stays right even when sound arrives in uneven bursts.
  final double timeSeconds;
  final double? frequencyHz;
}

const pitchSampleRateHz = 44100;
const _windowSamples = 2048;
const _hopSamples = 1024;

/// About 43. Windows overlap by half, so each is long enough for the lowest
/// note but a new reading still arrives every 23 thousandths of a second.
const pitchFramesPerSecond = pitchSampleRateHz / _hopSamples;

/// Turns raw 16-bit microphone bytes into [PitchFrame]s. Bytes may arrive in
/// pieces of any size.
class PitchAnalyzer {
  PitchAnalyzer(PitchAlgorithm algorithm) : _tracker = PitchTracker(algorithm);

  final PitchTracker _tracker;
  final Float64List _window = Float64List(_windowSamples);
  int _filled = 0;
  int _samplesSeen = 0;
  int? _lowByte;

  List<PitchFrame> add(Uint8List bytes) {
    final frames = <PitchFrame>[];
    for (final byte in bytes) {
      final low = _lowByte;
      if (low == null) {
        _lowByte = byte;
        continue;
      }
      _lowByte = null;
      final value = (byte << 8) | low;
      _window[_filled++] = (value >= 0x8000 ? value - 0x10000 : value) / 32768;
      _samplesSeen++;

      if (_filled == _windowSamples) {
        frames.add(
          PitchFrame(
            timeSeconds: _samplesSeen / pitchSampleRateHz,
            frequencyHz: _tracker.next(_window, pitchSampleRateHz.toDouble()),
          ),
        );
        _window.setRange(0, _windowSamples - _hopSamples, _window, _hopSamples);
        _filled = _windowSamples - _hopSamples;
      }
    }
    return frames;
  }
}
