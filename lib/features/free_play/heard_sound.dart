import '../../data/harp/harp_config.dart';

/// Something the player did, named the way a player would name it.
class HeardSound {
  HeardSound(Iterable<HarpNote> notes)
    : assert(notes.isNotEmpty),
      notes = {...notes};

  /// What to light up. More than one for a chord, and also for the single
  /// pitch that hole 2 draw and hole 3 blow share.
  final Set<HarpNote> notes;

  bool get _isSharedPitch =>
      notes.length == 2 && notes.first.frequencyHz == notes.last.frequencyHz;

  bool get isSingle => notes.length == 1 || _isSharedPitch;

  String get title {
    if (isSingle) return notes.map((n) => n.label).join(' or ');
    final holes = _sorted.map((n) => n.shortLabel).join(' ');
    if (_covered.isNotEmpty) {
      return _isOctave ? 'Octave $holes' : 'Split $holes';
    }
    return notes.length == 2 ? 'Double stop $holes' : 'Chord $holes';
  }

  String get technique {
    if (_isSharedPitch) return 'These two sound exactly the same';
    if (isSingle) {
      final note = notes.single;
      if (note.isPlain) return 'Single note';
      final breath = note.tone.breath == Breath.blow ? 'Blow' : 'Draw';
      return note.isBend ? '$breath bend' : 'Over${breath.toLowerCase()}';
    }
    // Two holes with silent ones between them can only be played by covering
    // the ones between with the tongue.
    if (_covered.isNotEmpty) {
      final covered = _covered;
      final last = covered.removeLast();
      return 'Tongue block, covering holes ${covered.join(', ')} and $last';
    }
    return '${_number(notes.length)} holes side by side';
  }

  List<HarpNote> get _sorted =>
      notes.toList()..sort((a, b) => a.tone.hole.compareTo(b.tone.hole));

  List<int> get _covered {
    final played = {for (final n in notes) n.tone.hole};
    return [
      for (
        var hole = _sorted.first.tone.hole;
        hole < _sorted.last.tone.hole;
        hole++
      )
        if (!played.contains(hole)) hole,
    ];
  }

  bool get _isOctave =>
      (centsBetween(_sorted.last.frequencyHz, _sorted.first.frequencyHz) - 1200)
          .abs() <
      1;

  static String _number(int n) => const {2: 'Two', 3: 'Three', 4: 'Four'}[n]!;

  @override
  bool operator ==(Object other) =>
      other is HeardSound &&
      other.notes.length == notes.length &&
      other.notes.containsAll(notes);

  @override
  int get hashCode => Object.hashAllUnordered(notes);
}
