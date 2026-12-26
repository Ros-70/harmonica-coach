import '../../data/harp/harp_config.dart';
import '../../services/pitch/chord_detector.dart';
import '../../services/pitch/pitch_analyzer.dart';
import 'heard_sound.dart';

/// Works out what the player is doing from two listeners: the quick one,
/// which follows a single pitch including bends, and the slower one, which
/// hears chords. Pure logic, so it can be tested without sound.
class FreePlaySession {
  FreePlaySession(this.harp);

  final HarpConfig harp;

  /// A pitch must last this long before it is named.
  static const _settleSeconds = 0.12;

  /// A sound must last this long to be listed under "Just played".
  static const _listedSeconds = 0.3;

  /// The chord listener needs a moment, so a chord or octave is first taken
  /// for a single note. If it follows this soon, it replaces that note.
  static const _correctionSeconds = 1.0;

  static const _silenceSeconds = 0.3;

  /// As a chord fades, one of its holes often rings on. Only a note that
  /// lasts this long after a chord was really played.
  static const _afterChordSeconds = 0.4;
  static const _historyLength = 6;

  HeardSound? current;

  /// Finished sounds, newest first, with when each ended.
  final List<({HeardSound sound, double endedAt})> history = [];

  double now = 0;
  double _currentSince = 0;
  double _lastPitchAt = 0;

  HeardSound? _pitch;
  double _pitchSince = 0;
  double _chordEndedAt = double.negativeInfinity;
  HeardSound? _chord;

  void addFrames(List<PitchFrame> frames) {
    for (final frame in frames) {
      now = frame.timeSeconds;
      final hz = frame.frequencyHz;
      if (hz == null) {
        if (now - _lastPitchAt > _silenceSeconds) _pitch = null;
      } else {
        _lastPitchAt = now;
        final heard = _nameSingle(hz);
        if (heard != _pitch) {
          _pitch = heard;
          _pitchSince = now;
        }
      }
      _decide();
    }
  }

  void addChord(ChordReading reading) {
    final chord = reading.notes.length > 1 ? HeardSound(reading.notes) : null;
    if (_chord != null && chord == null) _chordEndedAt = now;
    _chord = chord;
    _decide();
  }

  HeardSound _nameSingle(double hz) => HeardSound({
    for (final breath in Breath.values)
      harp.nearestNote(hz, preferBreath: breath, includeOverbends: true),
  });

  void _decide() {
    if (_chord != null) return _show(_chord);
    if (_pitch == null || now - _chordEndedAt < _afterChordSeconds) {
      return _show(null);
    }
    if (now - _pitchSince >= _settleSeconds) _show(_pitch);
  }

  void _show(HeardSound? next) {
    if (next == current) return;
    final previous = current;
    if (previous != null) {
      final lasted = now - _currentSince;
      final wasEarlyGuess =
          next != null &&
          !next.isSingle &&
          previous.isSingle &&
          lasted < _correctionSeconds;
      if (lasted >= _listedSeconds && !wasEarlyGuess) {
        history.insert(0, (sound: previous, endedAt: now));
        if (history.length > _historyLength) history.removeLast();
      }
    }
    current = next;
    _currentSince = now;
  }
}
