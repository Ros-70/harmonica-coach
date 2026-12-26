import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/models/app_settings.dart';
import 'package:harmonica_coach/services/listening_service.dart';
import 'package:harmonica_coach/services/pitch/pitch_analyzer.dart';
import 'package:record/record.dart';

import 'support/reed_chord.dart';
import 'support/synthetic_signal.dart';

/// Stands in for the microphone and remembers whether it was switched off.
class _FakeMicrophone {
  final controllers = <StreamController<Uint8List>>[];

  Future<Stream<Uint8List>?> open() async {
    final controller = StreamController<Uint8List>();
    controllers.add(controller);
    return controller.stream;
  }

  bool isOn(int session) => controllers[session].hasListener;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sound goes in and the right pitch comes out of the isolate', () async {
    final microphone = _FakeMicrophone();
    final service = ListeningService(openMicrophone: microphone.open);
    final stream = await service.start(PitchAlgorithm.hybrid);

    final heard = <PitchFrame>[];
    final done = Completer<void>();
    final subscription = stream!.listen((frames) {
      heard.addAll(frames);
      if (heard.length >= 15 && !done.isCompleted) done.complete();
    });
    microphone.controllers.single.add(
      toPcm16(generateGlide(frequencyAt: (_) => 392, seconds: 0.5)),
    );
    await done.future.timeout(const Duration(seconds: 10));

    expect(heard.last.frequencyHz, closeTo(392, 1));
    await subscription.cancel();
  });

  test('a chord comes out of the second isolate', () async {
    final microphone = _FakeMicrophone();
    final service = ListeningService(openMicrophone: microphone.open);
    final done = Completer<List<String>>();
    final stream = await service.start(
      PitchAlgorithm.hybrid,
      onChord: (reading) {
        if (reading.notes.length > 1 && !done.isCompleted) {
          done.complete([for (final n in reading.notes) n.shortLabel]);
        }
      },
    );
    final subscription = stream!.listen((_) {});
    // Holes 4 and 5 draw: D5 and F5.
    microphone.controllers.single.add(
      toPcm16(
        generateReedChord([587.33, 698.46], seconds: 1, random: Random(1)),
      ),
    );
    expect(await done.future.timeout(const Duration(seconds: 20)), [
      '4D',
      '5D',
    ]);
    await subscription.cancel();
    expect(microphone.isOn(0), isFalse);
  });

  test('if the chord part cannot run, single notes still work', () async {
    final microphone = _FakeMicrophone();
    final service = ListeningService(
      openMicrophone: microphone.open,
      loadChordModel: () async => Uint8List.fromList([1, 2, 3]),
    );
    final stream = await service
        .start(PitchAlgorithm.yin, onChord: (_) {})
        .timeout(const Duration(seconds: 10));
    expect(service.canHearChords, isFalse);

    final heard = stream!.first;
    microphone.controllers.single.add(
      toPcm16(generateGlide(frequencyAt: (_) => 392, seconds: 0.2)),
    );
    expect((await heard).first.frequencyHz, closeTo(392, 2));
    await service.stop();
  });

  test('cancelling the subscription switches the microphone off', () async {
    final microphone = _FakeMicrophone();
    final service = ListeningService(openMicrophone: microphone.open);
    final stream = await service.start(PitchAlgorithm.yin);
    final subscription = stream!.listen((_) {});
    expect(microphone.isOn(0), isTrue);

    await subscription.cancel();
    expect(microphone.isOn(0), isFalse);
  });

  test('starting again ends the earlier listening first', () async {
    final microphone = _FakeMicrophone();
    final service = ListeningService(openMicrophone: microphone.open);
    var firstEnded = false;
    (await service.start(PitchAlgorithm.yin))!
        .listen((_) {}, onDone: () => firstEnded = true);
    await service.start(PitchAlgorithm.mpm);
    await Future<void>.delayed(Duration.zero);

    expect(firstEnded, isTrue);
    expect(microphone.isOn(0), isFalse);
    expect(microphone.isOn(1), isTrue);
    await service.stop();
    expect(microphone.isOn(1), isFalse);
  });

  test('stopping while still starting up leaves the microphone off', () async {
    final microphone = _FakeMicrophone();
    final service = ListeningService(openMicrophone: microphone.open);
    final starting = service.start(PitchAlgorithm.yin);
    await Future<void>.delayed(Duration.zero);
    await service.stop();
    await starting;

    expect(microphone.isOn(0), isFalse);
  });

  test('other apps playing sound never pause the listening', () {
    expect(microphoneConfig().audioInterruption, AudioInterruptionMode.none);
  });

  test('a refused permission gives null', () async {
    final service = ListeningService(openMicrophone: () async => null);
    expect(await service.start(PitchAlgorithm.yin), isNull);
  });
}
