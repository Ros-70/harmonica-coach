import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/services/pitch/chord_detector.dart';

import 'support/reed_chord.dart';
import 'support/synthetic_signal.dart';

/// Published pitches of a C harp, holes 1 to 10, written out by hand.
const _blow = [
  261.63, 329.63, 392.00, 523.25, 659.26, //
  783.99, 1046.50, 1318.51, 1567.98, 2093.00,
];
const _draw = [
  293.66, 392.00, 493.88, 587.33, 698.46, //
  880.00, 987.77, 1174.66, 1396.91, 1760.00,
];

void main() {
  late ChordDetector detector;
  late Random random;

  setUp(() {
    final model = File('assets/models/basic_pitch.tflite').readAsBytesSync();
    detector = ChordDetector(model: model, harp: cKeyHarp);
    random = Random(5);
  });
  tearDown(() => detector.dispose());

  String hear(List<double> hz, {double seconds = 0.8}) {
    final readings = detector.add(
      toPcm16([...generateReedChord(hz, seconds: seconds, random: random)]),
    );
    final heard = readings.last.notes.map((n) => n.shortLabel).join(' ');
    detector.add(toPcm16(generateSilence(22050)));
    return heard;
  }

  /// Plays every shape given by [offsets] from its lowest hole, on both
  /// breaths, and returns the ones misheard.
  List<String> misheard(List<List<int>> offsets) {
    final wrong = <String>[];
    for (final (letter, pitches) in [('B', _blow), ('D', _draw)]) {
      for (final shape in offsets) {
        for (var first = 1; first + shape.last <= 10; first++) {
          final holes = [for (final o in shape) first + o];
          final expected = holes.map((h) => '$h$letter').join(' ');
          final heard = hear([for (final h in holes) pitches[h - 1]]);
          final samePitch = {'2D', '3B'}.containsAll([expected, heard]);
          if (heard != expected && !samePitch) wrong.add('$expected→$heard');
        }
      }
    }
    return wrong;
  }

  test('single notes are never taken for chords', () {
    expect(
      misheard([
        [0],
      ]),
      isEmpty,
    );
  });

  test('names double stops', () {
    expect(
      misheard([
        [0, 1],
      ]),
      isEmpty,
    );
  });

  test('names three-hole chords', () {
    expect(
      misheard([
        [0, 1, 2],
      ]).length,
      lessThanOrEqualTo(1),
    );
  });

  test('names four-hole chords', () {
    expect(
      misheard([
        [0, 1, 2, 3],
      ]).length,
      lessThanOrEqualTo(1),
    );
  });

  test('names octaves and splits', () {
    expect(
      misheard([
        [0, 3],
        [0, 4],
      ]).length,
      lessThanOrEqualTo(2),
    );
  });

  test('hears nothing in silence or breath noise', () {
    final readings = [
      ...detector.add(toPcm16(generateSilence(44100))),
      ...detector.add(
        toPcm16(generateWhiteNoise(sampleCount: 44100, amplitude: 0.1)),
      ),
    ];
    expect(readings, hasLength(8));
    expect(readings.every((r) => r.notes.isEmpty), isTrue);
  });

  test('a bend is not mistaken for a chord', () {
    // 3 draw bent a half step and a whole step.
    for (final hz in [466.16, 440.00]) {
      expect(hear([hz]).split(' ').length, 1);
    }
  });
}
