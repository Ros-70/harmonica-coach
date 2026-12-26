import 'harp_config.dart';

/// Standard equal-tempered frequencies (A4 = 440 Hz) for the blow and draw
/// notes of a C-key, 10-hole, Richter-tuned diatonic harmonica, taken from
/// the build brief, Section 3:
///
/// Hole:   1   2   3   4   5   6   7   8   9   10
/// Blow:   C4  E4  G4  C5  E5  G5  C6  E6  G6  C7
/// Draw:   D4  G4  B4  D5  F5  A5  B5  D6  F6  A6
///
/// Overblows on 1, 4, 5 and 6; overdraws on 7, 9 and 10.
///
/// Standard bends, also from Section 3:
/// - Draw bends: 1D (half step), 2D (half, whole), 3D (half, whole, 1½),
///   4D (half), 6D (half).
/// - Blow bends: 8B (half), 9B (half), 10B (half, whole).
///
/// Stored below in semitones: half step = 1, whole step = 2, 1½ steps = 3.
const HarpConfig cKeyHarp = HarpConfig(
  key: 'C',
  displayName: 'C-key, 10-hole diatonic',
  tones: [
    HoleTone(
      hole: 1,
      breath: Breath.blow,
      frequencyHz: 261.6256,
      overbendSemitones: 3,
    ),
    HoleTone(
      hole: 1,
      breath: Breath.draw,
      frequencyHz: 293.6648,
      bendStepsSemitones: [1],
    ),
    HoleTone(hole: 2, breath: Breath.blow, frequencyHz: 329.6276),
    HoleTone(
      hole: 2,
      breath: Breath.draw,
      frequencyHz: 391.9954,
      bendStepsSemitones: [1, 2],
    ),
    HoleTone(hole: 3, breath: Breath.blow, frequencyHz: 391.9954),
    HoleTone(
      hole: 3,
      breath: Breath.draw,
      frequencyHz: 493.8833,
      bendStepsSemitones: [1, 2, 3],
    ),
    HoleTone(
      hole: 4,
      breath: Breath.blow,
      frequencyHz: 523.2511,
      overbendSemitones: 3,
    ),
    HoleTone(
      hole: 4,
      breath: Breath.draw,
      frequencyHz: 587.3295,
      bendStepsSemitones: [1],
    ),
    HoleTone(
      hole: 5,
      breath: Breath.blow,
      frequencyHz: 659.2551,
      overbendSemitones: 2,
    ),
    HoleTone(hole: 5, breath: Breath.draw, frequencyHz: 698.4565),
    HoleTone(
      hole: 6,
      breath: Breath.blow,
      frequencyHz: 783.9909,
      overbendSemitones: 3,
    ),
    HoleTone(
      hole: 6,
      breath: Breath.draw,
      frequencyHz: 880.0000,
      bendStepsSemitones: [1],
    ),
    HoleTone(hole: 7, breath: Breath.blow, frequencyHz: 1046.5023),
    HoleTone(
      hole: 7,
      breath: Breath.draw,
      frequencyHz: 987.7666,
      overbendSemitones: 2,
    ),
    HoleTone(
      hole: 8,
      breath: Breath.blow,
      frequencyHz: 1318.5102,
      bendStepsSemitones: [1],
    ),
    HoleTone(hole: 8, breath: Breath.draw, frequencyHz: 1174.6591),
    HoleTone(
      hole: 9,
      breath: Breath.blow,
      frequencyHz: 1567.9817,
      bendStepsSemitones: [1],
    ),
    HoleTone(
      hole: 9,
      breath: Breath.draw,
      frequencyHz: 1396.9129,
      overbendSemitones: 3,
    ),
    HoleTone(
      hole: 10,
      breath: Breath.blow,
      frequencyHz: 2093.0045,
      bendStepsSemitones: [1, 2],
    ),
    HoleTone(
      hole: 10,
      breath: Breath.draw,
      frequencyHz: 1760.0000,
      overbendSemitones: 4,
    ),
  ],
);

/// All harp configs the app knows about. Only one today; Settings reads
/// this list so a second key can be added later without touching the
/// Settings screen itself.
const List<HarpConfig> availableHarpConfigs = [cKeyHarp];
