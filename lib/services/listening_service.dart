import 'dart:async';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:record/record.dart';

import '../data/harp/c_key_harp.dart';
import '../data/models/app_settings.dart';
import 'pitch/chord_detector.dart';
import 'pitch/pitch_analyzer.dart';

/// Shown when the player says no to the microphone.
const microphoneRefused =
    'The app needs permission to use the microphone before it can hear you '
    'play.';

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
  /// [openMicrophone] is replaced in tests, which have no microphone, and
  /// [loadChordModel] to test what happens when the model won't run.
  ListeningService({
    Future<Stream<Uint8List>?> Function()? openMicrophone,
    this.loadChordModel = _bundledChordModel,
  }) : _openMicrophoneOverride = openMicrophone;

  final Future<Uint8List> Function() loadChordModel;

  final Future<Stream<Uint8List>?> Function()? _openMicrophoneOverride;
  AudioRecorder? _recorder;
  _Session? _session;

  /// False if chords were asked for but can't be heard on this phone. Single
  /// notes still work.
  bool get canHearChords => _session?.canHearChords ?? true;

  /// Starts listening, or returns null if permission was refused.
  ///
  /// Cancelling the returned stream's subscription switches the microphone
  /// off, so a screen only has to cancel when it closes. The stream also
  /// ends by itself if the app is sent to the background.
  ///
  /// With [onChord], a second listener also reports notes sounding together,
  /// about four times a second. It is slower and works the phone harder, so
  /// only screens that show chords should ask for it.
  Future<Stream<List<PitchFrame>>?> start(
    PitchAlgorithm algorithm, {
    void Function(ChordReading reading)? onChord,
  }) async {
    await stop();
    final microphone = await (_openMicrophoneOverride ?? _openMicrophone)();
    if (microphone == null) return null;

    final session = _Session(onClosed: () async => _recorder?.stop());
    _session = session;
    await session.open(
      microphone,
      algorithm,
      onChord,
      onChord == null ? null : await loadChordModel(),
    );
    return session.frames;
  }

  Future<void> stop() async {
    final session = _session;
    _session = null;
    await session?.close();
  }

  static Future<Uint8List> _bundledChordModel() async {
    final model = await rootBundle.load('assets/models/basic_pitch.tflite');
    return model.buffer.asUint8List(model.offsetInBytes, model.lengthInBytes);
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

/// One stretch of listening. The analysis runs in isolates (separate
/// threads) so it can never make the screen stutter, and so the slower chord
/// listener can never hold up the pitch line.
class _Session {
  _Session({required this.onClosed}) {
    _frames = StreamController<List<PitchFrame>>(onCancel: close);
  }

  final Future<void> Function() onClosed;
  late final StreamController<List<PitchFrame>> _frames;
  StreamSubscription<Uint8List>? _microphone;
  final List<_Worker> _workers = [];
  AppLifecycleListener? _lifecycle;
  bool _opening = false;
  bool _closed = false;
  bool canHearChords = true;

  Stream<List<PitchFrame>> get frames => _frames.stream;

  Future<void> open(
    Stream<Uint8List> microphone,
    PitchAlgorithm algorithm,
    void Function(ChordReading)? onChord,
    Uint8List? chordModel,
  ) async {
    _opening = true;
    final pitch = await _Worker.start(_followPitch, algorithm, (message) {
      if (!_closed) _frames.add(message as List<PitchFrame>);
    });
    _workers.add(pitch!);
    if (onChord != null) {
      final chords = await _Worker.start(_listenForChords, chordModel!, (
        message,
      ) {
        if (!_closed) onChord(message as ChordReading);
      });
      canHearChords = chords != null;
      if (chords != null) _workers.add(chords);
    }
    _microphone = microphone.listen((bytes) {
      for (final worker in _workers) {
        worker.send(bytes);
      }
    }, onDone: close);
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
    for (final worker in _workers) {
      worker.stop();
    }
    // Not awaited: it only completes once someone has listened.
    unawaited(_frames.close());
  }
}

/// An isolate that is sent sound and sends back what it hears.
class _Worker {
  _Worker(this._results, this._toWorker);

  final ReceivePort _results;
  final SendPort _toWorker;

  /// Null if the worker failed before it was ready.
  static Future<_Worker?> start<T>(
    void Function((SendPort, T)) body,
    T setup,
    void Function(Object message) onResult,
  ) async {
    final results = ReceivePort();
    final errors = ReceivePort();
    final ready = Completer<SendPort?>();
    results.listen((message) {
      message is SendPort
          ? ready.complete(message)
          : onResult(message as Object);
    });
    errors.listen((_) {
      if (!ready.isCompleted) ready.complete(null);
    });
    await Isolate.spawn(
      body,
      (results.sendPort, setup),
      onError: errors.sendPort,
      onExit: errors.sendPort,
    );
    final toWorker = await ready.future;
    errors.close();
    if (toWorker != null) return _Worker(results, toWorker);
    results.close();
    return null;
  }

  void send(Uint8List sound) => _toWorker.send(sound);

  /// Lets the worker free the model's memory before it ends.
  void stop() {
    _toWorker.send(null);
    _results.close();
  }
}

void _followPitch((SendPort, PitchAlgorithm) setup) {
  final (toApp, algorithm) = setup;
  final analyzer = PitchAnalyzer(algorithm);
  _serve(toApp, (sound) {
    final frames = analyzer.add(sound);
    if (frames.isNotEmpty) toApp.send(frames);
  });
}

void _listenForChords((SendPort, Uint8List) setup) {
  final (toApp, model) = setup;
  final detector = ChordDetector(model: model, harp: cKeyHarp);
  _serve(
    toApp,
    (sound) => detector.add(sound).forEach(toApp.send),
    onStop: detector.dispose,
  );
}

void _serve(
  SendPort toApp,
  void Function(Uint8List sound) onSound, {
  void Function()? onStop,
}) {
  final fromApp = ReceivePort();
  toApp.send(fromApp.sendPort);
  fromApp.listen((message) {
    if (message == null) {
      onStop?.call();
      Isolate.exit();
    }
    onSound(message as Uint8List);
  });
}
