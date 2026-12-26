import '../../data/harp/harp_config.dart';
import '../../services/pitch/pitch_analyzer.dart';
import '../../services/pitch/test_scoring.dart';

/// One point on the pitch line: how far below the plain note the player
/// was, in cents (100 = a half step), or null while nothing was heard.
typedef BendPoint = ({double timeSeconds, double? centsBelowPlain});

enum _Cue { waiting, wrongHole, bendMore, nearly, onTarget, tooFar }

/// [heard] is set only for [_Cue.wrongHole].
typedef _Advice = ({_Cue cue, HarpNote? heard});

/// Follows one attempt at one bend. Pure logic with no sound or screen, so
/// it can be tested on its own.
class BendSession {
  BendSession({required this.harp, required this.target})
    : assert(target.isBend);

  final HarpConfig harp;
  final HarpNote target;

  /// A bend held this long counts as landed.
  static const landedSeconds = 1.0;

  /// How much of the pitch line is kept.
  static const historySeconds = 5.0;

  /// Advice changes only once the new advice has been true for this long;
  /// otherwise the words flicker too fast to read.
  static const _cueSettleSeconds = 0.3;
  static const _silenceSettleSeconds = 0.8;

  /// Brief gaps, such as a wobble in the breath, don't end a hold.
  static const _holdGapSeconds = 0.12;

  final List<BendPoint> points = [];

  /// What is sounding right now, or null for silence.
  HarpNote? playing;

  /// Cents above (positive) or below (negative) the target, or null.
  double? centsFromTarget;

  /// Length of the current hold, or of the last one until a new one starts.
  double heldSeconds = 0;
  int timesLanded = 0;

  double? _holdStart;
  double _lastOnTarget = 0;
  bool _landedThisHold = false;

  _Advice _shown = (cue: _Cue.waiting, heard: null);
  _Advice _wanted = (cue: _Cue.waiting, heard: null);
  double _wantedSince = 0;

  bool get isOnTarget => _shown.cue == _Cue.onTarget;

  String get advice => switch (_shown.cue) {
    _Cue.waiting => 'Play ${target.holeLabel}, then slide down to the line.',
    _Cue.wrongHole =>
      'That sounds like ${_shown.heard!.label}. Aim for ${target.holeLabel}.',
    _Cue.bendMore => 'Keep bending: change your mouth shape, not your breath.',
    _Cue.nearly => 'Nearly there. Bend a little further.',
    _Cue.onTarget =>
      _landedThisHold ? 'Landed it!' : 'Right on it. Hold steady.',
    _Cue.tooFar => 'A bit too far. Ease back up.',
  };

  void add(PitchFrame frame) {
    final now = frame.timeSeconds;
    final hz = frame.frequencyHz;
    final fromTarget = hz == null ? null : centsBetween(hz, target.frequencyHz);

    playing = hz == null
        ? null
        : harp.nearestNote(hz, preferBreath: target.tone.breath);
    centsFromTarget = fromTarget;
    points.add((
      timeSeconds: now,
      centsBelowPlain: fromTarget == null
          ? null
          : target.bendSemitones * 100 - fromTarget,
    ));
    points.removeWhere((p) => p.timeSeconds < now - historySeconds);

    _followHold(now, fromTarget);
    final cue = _cueFor(fromTarget);
    _followCue(now, (cue: cue, heard: cue == _Cue.wrongHole ? playing : null));
  }

  void _followHold(double now, double? fromTarget) {
    if (fromTarget != null && fromTarget.abs() <= bendToleranceCents) {
      if (_holdStart == null) _landedThisHold = false;
      final start = _holdStart ??= now;
      _lastOnTarget = now;
      heldSeconds = now - start;
      if (heldSeconds >= landedSeconds && !_landedThisHold) {
        _landedThisHold = true;
        timesLanded++;
      }
    } else if (_holdStart != null && now - _lastOnTarget > _holdGapSeconds) {
      _holdStart = null;
    }
  }

  _Cue _cueFor(double? fromTarget) {
    if (fromTarget == null) return _Cue.waiting;

    // Outside what this hole can physically reach, it must be another hole.
    final belowPlain = target.bendSemitones * 100 - fromTarget;
    final deepest = target.tone.bendStepsSemitones.last * 100;
    if (belowPlain < -60 || belowPlain > deepest + 60) return _Cue.wrongHole;

    if (fromTarget.abs() <= bendToleranceCents) return _Cue.onTarget;
    if (fromTarget < 0) return _Cue.tooFar;
    return fromTarget <= 70 ? _Cue.nearly : _Cue.bendMore;
  }

  void _followCue(double now, _Advice wanted) {
    if (wanted != _wanted) {
      _wanted = wanted;
      _wantedSince = now;
    }
    final settle = wanted.cue == _Cue.waiting
        ? _silenceSettleSeconds
        : _cueSettleSeconds;
    if (now - _wantedSince >= settle) _shown = wanted;
  }
}
