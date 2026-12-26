/// One glossary entry: a term and its plain-language definition.
class GlossaryEntry {
  const GlossaryEntry({
    required this.key,
    required this.term,
    required this.definition,
  });

  /// Stable lookup id, lowercase, used by lesson markup (see
  /// `lesson_text.dart`) to link to this entry. Not shown to the user.
  final String key;

  final String term;
  final String definition;
}

/// Every technical term used anywhere in a lesson, in plain language, per
/// the build brief ("a plain-language entry for every technical term").
/// Shown as a searchable list in the Glossary screen, and linked from the
/// first mention of each term in a lesson.
const List<GlossaryEntry> glossaryEntries = [
  GlossaryEntry(
    key: 'harmonica',
    term: 'Harmonica (harp)',
    definition:
        'A small handheld wind instrument with metal reeds inside, played by '
        'blowing and drawing (breathing in) air through a row of numbered '
        'holes. "Harp" is just the common nickname players use for it.',
  ),
  GlossaryEntry(
    key: 'hole',
    term: 'Hole',
    definition:
        'One of the 10 numbered openings on a diatonic harmonica, numbered 1 '
        '(lowest pitch, left side as you hold it to play) to 10 (highest '
        'pitch, right side).',
  ),
  GlossaryEntry(
    key: 'blow',
    term: 'Blow',
    definition: 'Breathing out into a hole, rather than in.',
  ),
  GlossaryEntry(
    key: 'draw',
    term: 'Draw',
    definition:
        'Breathing in through a hole (players also call this "drawing" or '
        '"pulling"), rather than out.',
  ),
  GlossaryEntry(
    key: 'reed',
    term: 'Reed',
    definition:
        'A thin strip of metal inside the harmonica that vibrates to make '
        'sound when air passes over it. Each hole has two reeds — one that '
        'sounds on blow, one on draw.',
  ),
  GlossaryEntry(
    key: 'diatonic',
    term: 'Diatonic',
    definition:
        'A harmonica tuned to just the notes of one musical scale, rather '
        'than every note (that kind is called "chromatic"). The 10-hole '
        'diatonic is the kind this app teaches.',
  ),
  GlossaryEntry(
    key: 'embouchure',
    term: 'Embouchure',
    definition:
        'The shape and position of your lips, tongue and jaw used to play a '
        'wind instrument. On harmonica, this mainly means how you shape your '
        'mouth to isolate one hole.',
  ),
  GlossaryEntry(
    key: 'pucker',
    term: 'Pucker (lip pucker)',
    definition:
        'An embouchure that isolates a single hole by pursing your lips into '
        'a small, round opening — similar to whistling.',
  ),
  GlossaryEntry(
    key: 'single-note',
    term: 'Single note',
    definition:
        "Playing exactly one hole's note cleanly, with no neighbouring holes "
        'sounding at the same time (as opposed to accidentally playing a '
        'two- or three-note chord).',
  ),
  GlossaryEntry(
    key: 'tongue-blocking',
    term: 'Tongue-blocking',
    definition:
        'An embouchure where your tongue rests against the harmonica to '
        'block some holes while air passes through an open hole elsewhere. '
        'Used for clean octaves and rhythmic "tongue slap" effects.',
  ),
  GlossaryEntry(
    key: 'bend',
    term: 'Bend',
    definition:
        'Changing your mouth and throat shape — not the air pressure — to '
        "lower a note's pitch below its normal, unbent value, without "
        'switching to a different hole.',
  ),
  GlossaryEntry(
    key: 'overblow',
    term: 'Overblow and overdraw',
    definition:
        'Advanced notes that jump up in pitch instead of bending down: an '
        'overblow while blowing (holes 1, 4, 5 and 6), an overdraw while '
        'drawing (holes 7, 9 and 10). They fill the last gaps, so every '
        'note can be played. Many harps need adjusting before they work.',
  ),
  GlossaryEntry(
    key: 'double-stop',
    term: 'Double stop',
    definition: 'Two holes side by side, played at the same time.',
  ),
  GlossaryEntry(
    key: 'chord',
    term: 'Chord',
    definition: 'Three or more holes played at the same time.',
  ),
  GlossaryEntry(
    key: 'octave',
    term: 'Octave',
    definition:
        'The same note low and high together, such as blowing holes 1 and '
        '4. You cover the holes in between with your tongue.',
  ),
  GlossaryEntry(
    key: 'split',
    term: 'Split',
    definition:
        'Any two holes played together with the ones between covered by '
        'your tongue. An octave is the most common kind.',
  ),
  GlossaryEntry(
    key: 'cents',
    term: 'Cents',
    definition:
        'A precise way to measure pitch: 100 cents equal one semitone (the '
        'smallest step on a piano). This app only shows cents as an '
        'optional "technical reading" you can turn on — the default feedback '
        'is always plain language, like "a little low."',
  ),
  GlossaryEntry(
    key: 'position',
    term: 'Position',
    definition:
        'Which harp key is paired with which song key when improvising — '
        'e.g. playing a blues song in the key of G on a C-key harp is called '
        '"second position" or "cross harp." Changes which notes feel like '
        '"home" in a tune.',
  ),
  GlossaryEntry(
    key: 'tab',
    term: 'Tab (harmonica tablature)',
    definition:
        'A simple way to write harmonica music using hole numbers and '
        'breath direction instead of standard musical notation — e.g. '
        '"4 draw, 4 blow, 5 blow" for a short phrase.',
  ),
  GlossaryEntry(
    key: 'test-mode',
    term: 'Test mode',
    definition:
        'A short, scored version of Practice mode: you play a handful of '
        'target notes in a row and get a score, which '
        'is saved so you can see your progress over time. Practice mode '
        'itself stays ungraded and unsaved — test mode is the separate, '
        "graded option when you want one.",
  ),
  GlossaryEntry(
    key: 'spaced-repetition',
    term: 'Spaced repetition',
    definition:
        "A simple idea for deciding what's worth practising next: "
        "something you haven't tried in a while, or didn't do well on "
        'last time, is more "due" than something you just tested and '
        'aced. The "what to practise next" suggestion on the home screen '
        'uses a plain version of this once you have taken at least one '
        'test.',
  ),
];
