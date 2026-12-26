import 'dart:async';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:record/record.dart';

import '../data/models/app_settings.dart';
import 'pitch/pitch_analyzer.dart';

/// How the microphone is opened.
///
/// `AudioInterruptionMode.none` matters: with the plugin's default, starting
/// to listen stops other apps' music, and any later sound (even a message
/// ping) silently freezes the recording.
RecordConfig microphoneConfig({int? bufferBytes}) => RecordConfig(
  encoder: AudioEncoder.pcm16bits,
  sampleRate: pitchSampleRateHz,
  numChannels: 1,
  streamBufferSize: bufferBytes,
  audioInterruption: AudioInterruptionMode.none,
);

/// Listens through the microphone and reports the pitch being played.
///
/// Permission is requested only when [start] is called, which only happens
/// when the player taps a button to listen. Sound is analysed in memory and
/// never written to a file or sent anywhere (see CLAUDE.md's privacy rules).
class ListeningService {
  /// [openMicrophone] is replaced in tests, which have no microphone.
  ListeningService({Future<Stream<Uint8List>?> Function()? openMicrophone})
    : _openMicrophoneOverride = openMicrophone;

  final Future<Stream<Uint8List>?> Function()? _openMicrophoneOverride;
  AudioRecorder? _recorder;
  _Session? _session;

  /// Starts listening, or returns null if permission was refused.
  ///
  /// Cancelling the returned stream's subscription switches the microphone
  /// off, so a screen only has to cancel when it closes. The stream also
  /// ends by itself if the app is sent to the background.
  Future<Stream<List<PitchFrame>>?> start(PitchAlgorithm algorithm) async {
    await stop();
    final microphone = await (_openMicrophoneOverride ?? _openMicrophone)();
    if (microphone == null) return null;

    final session = _Session(onClosed: () async => _recorder?.stop());
    _session = session;
    await session.open(microphone, algorithm);
    return session.frames;
  }

  Future<void> stop() async {
    final session = _session;
    _session = null;
    await session?.close();
  }

  Future<void> dispose() async {
    await stop();
    await _recorder?.dispose();
  }

  Future<Stream<Uint8List>?> _openMicrophone() async {
    final recorder = _recorder ??= AudioRecorder();
    if (!await recorder.hasPermission()) return null;

    // Small buffers make the display feel live, but each phone has its own
    // minimum and refuses anything smaller; null lets the plugin choose.
    for (final bufferBytes in [4096, 8192, null]) {
      try {
        return await recorder.startStream(
          microphoneConfig(bufferBytes: bufferBytes),
        );
      } on PlatformException {
        if (bufferBytes == null) rethrow;
      }
    }
    return null;
  }
}

/// One stretch of listening. The analysis runs in an isolate (a separate
/// thread) so it can never make the screen stutter.
class _Session {
  _Session({required this.onClosed}) {
    _frames = StreamController<List<PitchFrame>>(onCancel: close);
  }

  final Future<void> Function() onClosed;
  late final StreamController<List<PitchFrame>> _frames;
  StreamSubscription<Uint8List>? _microphone;
  Isolate? _worker;
  ReceivePort? _fromWorker;
  AppLifecycleListener? _lifecycle;
  bool _opening = false;
  bool _closed = false;

  Stream<List<PitchFrame>> get frames => _frames.stream;

  Future<void> open(
    Stream<Uint8List> microphone,
    PitchAlgorithm algorithm,
  ) async {
    _opening = true;
    final fromWorker = _fromWorker = ReceivePort();
    final ready = Completer<SendPort>();
    fromWorker.listen((message) {
      if (message is SendPort) {
        ready.complete(message);
      } else if (!_closed) {
        _frames.add(message as List<PitchFrame>);
      }
    });
    _worker = await Isolate.spawn(_analyse, (fromWorker.sendPort, algorithm));
    final toWorker = await ready.future;
    _microphone = microphone.listen(toWorker.send, onDone: close);
    _opening = false;
    if (_closed) return _tearDown();
    _lifecycle = AppLifecycleListener(onPause: close);
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    // Closed while still starting up: open() finishes the job.
    if (!_opening) await _tearDown();
  }

  Future<void> _tearDown() async {
    _lifecycle?.dispose();
    await _microphone?.cancel();
    await onClosed();
    _worker?.kill(priority: Isolate.immediate);
    _fromWorker?.close();
    // Not awaited: it only completes once someone has listened.
    unawaited(_frames.close());
  }
}

void _analyse((SendPort, PitchAlgorithm) setup) {
  final (toApp, algorithm) = setup;
  final analyzer = PitchAnalyzer(algorithm);
  final fromApp = ReceivePort();
  toApp.send(fromApp.sendPort);
  fromApp.listen((bytes) {
    final frames = analyzer.add(bytes as Uint8List);
    if (frames.isNotEmpty) toApp.send(frames);
  });
}
