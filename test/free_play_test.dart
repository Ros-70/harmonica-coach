import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/data/harp/c_key_harp.dart';
import 'package:harmonica_coach/data/harp/harp_config.dart';
import 'package:harmonica_coach/features/free_play/free_play_session.dart';
import 'package:harmonica_coach/features/free_play/heard_sound.dart';
import 'package:harmonica_coach/services/pitch/chord_detector.dart';
import 'package:harmonica_coach/services/pitch/pitch_analyzer.dart';

List<HarpNote> _notes(String tab) => [
  for (final t in tab.split(' '))
    HarpNote(
      cKeyHarp.tones.firstWhere(
        (n) =>
            n.hole == int.parse(t.substring(0, t.length - 1)) &&
            n.breath == (t.endsWith('B') ? Breath.blow : Breath.draw),
      ),
    ),
];

void main() {
  group('names', () {
    test('techniques the way a player would', () {
      const expected = {
        '4B': ('4 blow', 'Single note'),
        '4D 5D': ('Double stop 4D 5D', 'Two holes side by side'),
        '1B 2B 3B': ('Chord 1B 2B 3B', 'Three holes side by side'),
        '1B 4B': ('Octave 1B 4B', 'Tongue block, covering holes 2 and 3'),
        '3D 7D': ('Octave 3D 7D', 'Tongue block, covering holes 4, 5 and 6'),
        '2D 5D': ('Split 2D 5D', 'Tongue block, covering holes 3 and 4'),
      };
      expected.forEach((tab, names) {
        final sound = HeardSound(_notes(tab));
        expect((sound.title, sound.technique), names);
      });
    });

    test('bends, overbends and the pitch two holes share', () {
      final three = _notes('3D').single.tone;
      expect(HeardSound([HarpNote(three, 2)]).title, '3 draw, 1 step');
      expect(HeardSound([HarpNote(three, 2)]).technique, 'Draw bend');
      final six = _notes('6B').single.tone;
      expect(HeardSound([HarpNote.overbend(six)]).title, '6 overblow');
      final shared = HeardSound(_notes('2D 3B'));
      expect(shared.title, '2 draw or 3 blow');
      expect(shared.isSingle, isTrue);
    });
  });

  group('session', () {
    late FreePlaySession session;
    var time = 0.0;

    setUp(() {
      session = FreePlaySession(cKeyHarp);
      time = 0;
    });

    void play(double? hz, double seconds, {String? chord}) {
      for (var t = 0.0; t < seconds; t += 0.25) {
        session.addFrames([
          for (var i = 0; i < 0.25 * pitchFramesPerSecond; i++)
            PitchFrame(
              timeSeconds: time += 1 / pitchFramesPerSecond,
              frequencyHz: hz,
            ),
        ]);
        session.addChord(
          ChordReading(
            timeSeconds: time,
            notes: chord == null ? const [] : _notes(chord),
          ),
        );
      }
    }

    test('names a note, then lists it once it stops', () {
      play(523.25, 0.5);
      expect(session.current!.title, '4 blow');
      expect(session.history, isEmpty);
      play(null, 0.75);
      expect(session.current, isNull);
      expect(session.history.single.sound.title, '4 blow');
    });

    test(
      'an octave first heard as its low note is corrected, not listed twice',
      () {
        play(261.63, 0.5);
        expect(session.current!.title, '1 blow');
        play(261.63, 0.75, chord: '1B 4B');
        expect(session.current!.title, 'Octave 1B 4B');
        play(null, 0.75);
        expect(session.history.map((h) => h.sound.title), ['Octave 1B 4B']);
      },
    );

    test('a note held properly before a chord keeps its place in the list', () {
      play(261.63, 1.5);
      play(261.63, 0.5, chord: '1B 2B');
      expect(session.history.single.sound.title, '1 blow');
    });

    test('one hole ringing on after a chord is not listed as a note', () {
      play(587.33, 1, chord: '4D 5D');
      play(587.33, 0.25);
      play(null, 0.75);
      expect(session.history.map((h) => h.sound.title), ['Double stop 4D 5D']);

      play(587.33, 1, chord: '4D 5D');
      play(587.33, 1.25);
      play(null, 0.75);
      expect(session.history.first.sound.title, '4 draw');
    });

    test('names an overblow that no plain note could be', () {
      play(932.33, 0.5);
      expect(session.current!.title, '6 overblow');
    });

    test('keeps only the latest six', () {
      for (final hz in [
        261.63,
        293.66,
        329.63,
        493.88,
        523.25,
        587.33,
        659.26,
        698.46,
      ]) {
        play(hz, 0.5);
      }
      play(null, 0.75);
      expect(session.history, hasLength(6));
      expect(session.history.first.sound.title, '5 draw');
    });
  });
}
