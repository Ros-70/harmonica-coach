/// The skill tree's 6 coarse nodes, in order, with their original lessons.
///
/// Lesson text uses a tiny markup for glossary links: `[[Display::key]]`
/// renders as tappable text showing "Display" that opens the glossary
/// entry `key` (see `glossary_content.dart`). Each term is only marked up
/// at its *first* mention in a lesson, per the build brief ("the first
/// time it appears... a tap-able link") — later mentions are plain text so
/// the lesson doesn't turn into a wall of links.
library;

class SkillNodeDef {
  const SkillNodeDef({
    required this.id,
    required this.title,
    required this.order,
    required this.prerequisiteId,
    required this.whatItIs,
    required this.whyItMatters,
    required this.howToPractise,
    required this.commonMistakes,
  });

  final String id;
  final String title;

  /// 1-based position in the tree/timeline.
  final int order;

  /// The node id that must be completed before this one unlocks, or null
  /// for the one node with zero prerequisites (Orientation).
  final String? prerequisiteId;

  final String whatItIs;
  final String whyItMatters;
  final String howToPractise;
  final String commonMistakes;
}

const List<SkillNodeDef> skillNodes = [
  SkillNodeDef(
    id: 'orientation',
    title: 'Orientation & Anatomy',
    order: 1,
    prerequisiteId: null,
    whatItIs:
        'Getting to know the instrument before trying to play anything '
        'precise. A 10-[[hole::hole]] [[harmonica::harmonica]] has its holes '
        'numbered 1 to 10, left to right, usually printed right on the '
        'cover plate. Hole 1 is the lowest-pitched; hole 10 is the '
        'highest-pitched. Each hole makes one note when you '
        '[[blow::blow]] (breathe out) and a different note when you '
        '[[draw::draw]] (breathe in) — so 10 holes actually give you 20 '
        'different notes to start with.',
    whyItMatters:
        "Every lesson after this one gives instructions like \"hole 4 "
        "draw.\" None of that means anything until you can reliably find "
        "hole 4 by feel and tell blow from draw without looking. Skipping "
        "this step is the single most common reason beginners get lost "
        "immediately.",
    howToPractise:
        'Hold the harmonica with the numbers facing up where you can read '
        'them, low numbers to your left. Rest your lips gently across the '
        "whole harmonica and blow softly, then draw softly, just noticing "
        'that moving right raises the pitch and moving left lowers it. '
        "You don't need a single clean note yet — just get comfortable "
        "holding it, reading the numbers, and feeling blow vs. draw.",
    commonMistakes:
        'Holding the harmonica upside down (numbers hidden against your '
        'lip) or back-to-front (numbers facing away from you). Blowing '
        'hard — a harmonica responds to gentle breath, not force, and '
        'playing hard for a whole session will tire your mouth fast.',
  ),
  SkillNodeDef(
    id: 'clean-single-notes',
    title: 'Clean Single Notes',
    order: 2,
    prerequisiteId: 'orientation',
    whatItIs:
        'Isolating exactly one hole at a time, so only that '
        'one [[reed::reed]] sounds — a [[single note::single-note]] — '
        'instead of two or three holes at once (which sounds like a thick '
        'chord, not a melody note). This uses an '
        '[[embouchure::embouchure]]: mostly '
        'the [[pucker::pucker]] method, shaping your lips into a small, '
        'round opening like a gentle whistle.',
    whyItMatters:
        'Almost everything later — melodies, tongue-blocking, bending — '
        'depends on being able to land on one hole reliably. Trying to '
        'learn a tune before single notes are solid just means practising '
        "mistakes faster.",
    howToPractise:
        'Relax your jaw, purse your lips into a small "oo" shape, and aim '
        'for the middle of the harmonica (hole 4 or 5 is usually easiest '
        'to start on). Blow gently and listen: does it sound thin and '
        'clear (good — single note) or thick and buzzy (probably two '
        'holes)? Use Practice mode\'s live feedback to confirm you are on '
        'exactly one hole before trying to move between holes, or take '
        'this topic\'s test once you feel ready for a scored check.',
    commonMistakes:
        "Lips too wide, covering 2-3 holes without realising it. Biting "
        "down with the teeth, which muffles the tone and can bend the "
        "pitch sharp by accident. Changing air pressure instead of mouth "
        "shape when trying to \"fix\" a bad note.",
  ),
  SkillNodeDef(
    id: 'simple-melodies',
    title: 'Simple Melodies',
    order: 3,
    prerequisiteId: 'clean-single-notes',
    whatItIs:
        'Playing short, familiar tunes using single notes across several '
        'holes, reading [[tab::tab]] — a simple hole-number notation like '
        '"4 draw, 4 blow, 5 blow" — instead of standard sheet music.',
    whyItMatters:
        'This is where isolated single notes turn into actual music. It '
        'also builds the muscle memory of moving smoothly between holes, '
        'which melodies, and later bending, both depend on.',
    howToPractise:
        'Start with 3-4 note phrases on holes next to each other before '
        'attempting a whole tune. Play slowly and evenly — counting in '
        'your head or with a metronome — and only speed up once every '
        'note in the phrase is clean. "Mary Had a Little Lamb" and "Oh '
        'Susanna" are both well-known starter tunes for 10-hole diatonic.',
    commonMistakes:
        'Rushing to full speed before the notes are clean. Losing track '
        "of which hole you're on partway through a phrase. Stopping "
        'breathing between notes, which creates an unwanted silent gap '
        'instead of a smooth connected phrase.',
  ),
  SkillNodeDef(
    id: 'tongue-blocking',
    title: 'Tongue-Blocking',
    order: 4,
    prerequisiteId: 'simple-melodies',
    whatItIs:
        '[[Tongue-blocking::tongue-blocking]], a second embouchure '
        'alongside pucker. Your mouth covers several holes at once, wider '
        'than a pucker, while your tongue rests against the left side to '
        'block those holes — leaving only the hole(s) on the right open '
        'for air to pass through.',
    whyItMatters:
        "It unlocks techniques pucker alone can't do well — clean octave "
        'playing (two holes, same note letter, sounding together) and '
        'rhythmic "tongue slap" effects — and many players find it gives a '
        'fuller single-note tone once comfortable.',
    howToPractise:
        'Cover the harmonica with a wider, more relaxed mouth shape than '
        "pucker, then press your tongue tip gently against the roof and "
        "left side of your mouth, leaving the rightmost hole you're aiming "
        'for open. Practise holding one note, then lifting the tongue off '
        'and back on rhythmically (the "slap").',
    commonMistakes:
        'Trying to replace pucker entirely and right away — most players '
        'keep both and switch depending on the phrase. Pressing the '
        'tongue too far back, which blocks the open hole too. Too much '
        'tension in the tongue, which tires it out quickly.',
  ),
  SkillNodeDef(
    id: 'bending',
    title: 'Bending',
    order: 5,
    prerequisiteId: 'tongue-blocking',
    whatItIs:
        '[[Bending::bend]] a note: changing the shape of your mouth and '
        'throat (not the air pressure) to lower its pitch below its '
        'normal, unbent value, without switching to a different hole. '
        'Only certain holes bend, and each only goes so far. On draw: '
        'holes 1, 4 and 6 bend a half step, hole 2 up to a whole step, '
        'and hole 3 up to a step and a half. On blow: holes 8 and 9 bend '
        'a half step, and hole 10 up to a whole step.',
    whyItMatters:
        'Bent notes are essential for blues phrasing, and they fill in '
        "melody notes the harmonica doesn't otherwise have sitting at a "
        'fixed hole.',
    howToPractise:
        'Start on hole 2 or hole 3 draw — the most forgiving bends. Keep a '
        'steady draw, then gradually change the back of your tongue and '
        'throat shape (a bit like sliding from an "ee" sound toward an '
        '"oh" sound, or slowly dropping your jaw) until the pitch drops. '
        'Use the test on this page (not Practice mode, which only checks '
        'plain, unbent notes) to see how far you have actually bent '
        'compared to the target, and adjust gradually rather than '
        'guessing by ear alone. The Intermediate level (switch on the '
        'Home screen) adds a live bend trainer that shows your pitch '
        'as you slide.',
    commonMistakes:
        "Forcing it with more air pressure instead of mouth shape — that "
        'just gets louder and more distorted, not lower in pitch. Losing '
        "single-note cleanliness while concentrating on the bend. "
        "Expecting it immediately: reliable bending often takes weeks of "
        "practice, even for players who are otherwise doing well.",
  ),
  SkillNodeDef(
    id: 'positions-improvisation',
    title: 'Positions & Improvisation',
    order: 6,
    prerequisiteId: 'bending',
    whatItIs:
        '[[Position::position]] — most famously "second position" (also '
        'called "cross harp") — means playing a song in a different key '
        'from the harmonica\'s own key by centering your phrasing on draw '
        'notes instead of blow notes. On a C-key harp, second position '
        'plays comfortably in the key of G.',
    whyItMatters:
        'Most blues and rock harmonica is played in cross harp, not '
        '"straight harp" (first position). Learning it is what makes the '
        'harmonica start to sound like the instrument you hear on blues '
        'records, and it opens the door to improvising instead of only '
        'playing pre-written tunes.',
    howToPractise:
        'Once single notes, simple melodies, and some bending feel '
        'comfortable, try centering a short blues-style phrase around '
        'holes 1 through 4 draw instead of blow. Listen to a reference '
        'recording in that position and try to echo short phrases back by '
        'ear, a few notes at a time.',
    commonMistakes:
        'Jumping to positions before single notes and bends are solid — '
        'it compounds every earlier difficulty at once. Trying to learn '
        'every position immediately; second position alone is enough to '
        'start improvising.',
  ),
];

SkillNodeDef skillNodeById(String id) =>
    skillNodes.firstWhere((n) => n.id == id);
