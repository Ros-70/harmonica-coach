import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Captures microphone audio and exposes it as normalised sample windows
/// ready for [YinPitchDetector], using the `record` package for the raw
/// PCM stream.
///
/// RECORD_AUDIO permission is requested only when [start] is called —
/// i.e. only when the user actually opens practice mode and taps "start
/// listening" — never at app launch (see CLAUDE.md's privacy rules).
/// Audio is processed in memory and never written to a file or sent
/// anywhere.
class AudioCaptureService {
  AudioCaptureService({this.sampleRateHz = 44100});

  final int sampleRateHz;

  final AudioRecorder _recorder = AudioRecorder();

  /// True once the microphone is actually capturing.
  bool get isRecording => _recordingStream != null;

  Stream<Uint8List>? _recordingStream;

  /// Starts capturing and returns a stream of mono, 16-bit PCM samples
  /// normalised to roughly -1.0..1.0, in fixed-size windows of
  /// [windowSampleCount] samples (default ~93ms at 44.1kHz — matched to
  /// what [YinPitchDetector] expects). Returns null if the microphone
  /// permission was refused.
  Future<Stream<List<double>>?> start({int windowSampleCount = 4096}) async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return null;

    final rawStream = await _recorder.startStream(
      RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRateHz,
        numChannels: 1,
      ),
    );
    _recordingStream = rawStream;

    final buffer = <int>[];
    return rawStream.transform<List<double>>(
      StreamTransformer.fromHandlers(
        handleData: (Uint8List chunk, EventSink<List<double>> sink) {
          buffer.addAll(chunk);
          // Each sample is 2 bytes (16-bit PCM), little-endian.
          final bytesPerWindow = windowSampleCount * 2;
          while (buffer.length >= bytesPerWindow) {
            final windowBytes = buffer.sublist(0, bytesPerWindow);
            buffer.removeRange(0, bytesPerWindow);
            sink.add(_toNormalisedSamples(windowBytes));
          }
        },
      ),
    );
  }

  List<double> _toNormalisedSamples(List<int> bytes) {
    final byteData = Uint8List.fromList(bytes).buffer.asUint8List();
    final sampleCount = byteData.length ~/ 2;
    final samples = List<double>.filled(sampleCount, 0);
    for (var i = 0; i < sampleCount; i++) {
      final low = byteData[i * 2];
      final high = byteData[i * 2 + 1];
      var value = (high << 8) | low;
      if (value >= 0x8000) value -= 0x10000; // sign-extend to 16-bit signed
      samples[i] = value / 32768.0;
    }
    return samples;
  }

  Future<void> stop() async {
    await _recorder.stop();
    _recordingStream = null;
  }

  Future<void> dispose() async {
    await _recorder.dispose();
  }
}
