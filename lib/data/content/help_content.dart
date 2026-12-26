/// One Help screen topic: a question-style heading and a plain-language
/// answer. Original content written for this app — about *using the
/// app itself* (screens, modes, settings, permissions, troubleshooting),
/// as distinct from the skill tree (how to play) and the care guide
/// (how to look after the instrument).
class HelpTopic {
  const HelpTopic({required this.title, required this.body});

  final String title;
  final String body;
}

const List<HelpTopic> helpTopics = [
  HelpTopic(
    title: 'What are the main screens?',
    body:
        'The row of icons at the bottom is always there: Home (a welcome '
        'screen plus "what to practise next"), Skill tree (the 6 topics, '
        'in order), Timeline (your progress across all 6), Practice (the '
        'microphone icon — try any note any time), and Notes (everything '
        "you've jotted down). The icons along the top of Home open a few "
        'more: Glossary, Video library, Harmonica care guide, Settings, '
        'and this Help screen.',
  ),
  HelpTopic(
    title: 'How does the skill tree work?',
    body:
        'The 6 topics unlock in order, starting with Orientation & '
        'Anatomy, which has no requirements — start there. Open a topic '
        'to read its lesson, try what it describes on your harmonica, '
        'and tap "Mark complete" when you feel ready to move on; that '
        "unlocks the next topic. There's no rush and no score attached "
        'to marking something complete — it only exists to unlock the '
        "next step, so mark it whenever you feel ready, not when you're "
        '"perfect."',
  ),
  HelpTopic(
    title: "What's the difference between Practice mode and Test mode?",
    body:
        'Practice mode (the microphone tab) is for trying things out: '
        'pick any note, listen to feedback, repeat as many times as you '
        "like, with nothing saved. It's always available for every note "
        "on the harmonica, any time. Test mode is different: it's a "
        'short, scored check for one topic at a time (up to 5 notes in a row), '
        "and every attempt is saved so you can see how you're doing over "
        "time. Think of Practice mode as rehearsal and Test mode as a "
        'quick check-in — neither is required to use the other.',
  ),
  HelpTopic(
    title: 'How do I use Practice mode?',
    body:
        'Open the Practice tab, use the arrows to pick a note (e.g. '
        '"Hole 4 blow"), and tap "Start listening." A short countdown '
        'appears — play that note on your real harmonica while it '
        "counts down, and watch the dial: the needle centers when you're "
        'right on pitch, and leans toward "flat" or "sharp" otherwise. '
        'Once the countdown ends, one verdict appears (like "Right in '
        'the pocket!") and stays on screen until you tap "Start '
        'listening" again — it never disappears on its own.',
  ),
  HelpTopic(
    title: 'How do I use Test mode, and what does the score mean?',
    body:
        'Open any topic other than Orientation & Anatomy (Test mode '
        'unlocks once Orientation is marked complete), scroll down to '
        '"Test mode," and tap "Take a test." You\'ll be asked to play up '
        'to 5 notes in a row, each with its own short countdown — just like '
        'Practice mode, one note at a time. At the end you get a score '
        'out of 100: a blend of how many notes you got right and how '
        'steady (close to dead-on-pitch) the ones you did hit were. That '
        "score is saved, and a short history of your past attempts "
        "builds up on that topic's page so you can see whether you're "
        'improving.',
  ),
  HelpTopic(
    title: 'How is testing a bend different?',
    body:
        "Once you reach the Bending topic, its test asks you to bend a "
        'note to a specific depth (shown on screen, like "bent a half '
        'step") rather than just play it plainly. The dial and verdict '
        'work the same way, just measuring distance from the bend target '
        'instead of the plain note — center the needle by bending '
        'further or easing back. You get 5 seconds: slide into the bend, '
        'then hold it steady for about half a second. Only the part you '
        'held best is scored, so the slide down never counts against '
        'you. Practice mode doesn\'t measure bends. Bending takes '
        "real practice, so don't read a low score here as something "
        "being wrong with the app — it can take weeks even for players "
        "doing everything right.",
  ),
  HelpTopic(
    title: 'How does "what to practise next" decide what to suggest?',
    body:
        'Before you\'ve taken any test, it simply points at the next '
        "topic in order. Once you've taken at least one test anywhere, "
        "it gets smarter: it leans toward whichever topic you've done "
        "worst on recently, or haven't tested in a while — so something "
        "you aced once but haven't touched in weeks can become "
        "due again, the same idea as flashcards reminding you of "
        'something you half-forgot. If your last test on that topic had '
        "a specific note you missed, the suggestion names it directly.",
  ),
  HelpTopic(
    title: 'How do practice notes work?',
    body:
        'On any topic\'s page, tap "Add note" to jot down freeform text '
        'plus a quick 1-5 rating for how that session went — there\'s no '
        'right way to use this, it\'s just for you. Every note you\'ve '
        'written shows up both on that topic\'s own page and on the '
        'overall Notes tab. Tap the three dots beside a note (on either '
        'screen) to edit or delete it.',
  ),
  HelpTopic(
    title: 'How do I add and manage videos?',
    body:
        'Open any topic and tap "Add a video," or paste a link there. '
        'For a YouTube link, tap "fetch" to automatically pull in its '
        'title and thumbnail; for any other link, you type a title '
        "yourself (the app can't fetch details from arbitrary "
        'websites). You can add a short personal note to any video, '
        'shown in italics wherever it\'s listed. The Video library icon '
        "on Home lists every video you've filed across every topic in "
        "one place; tap a video's menu (the three dots) there or on a "
        "topic's page to edit its note or remove it.",
  ),
  HelpTopic(
    title: 'What does each Settings option do?',
    body:
        'Harp key: which harmonica this app is tuned for — only "C" '
        'exists today. Appearance: light, dark, or match your phone\'s '
        'system setting, plus a color palette (a warm "Brass" default '
        'and five pastel options) and a text-size slider for the whole '
        'app. Reminders: an optional daily notification nudging you to '
        'practise — off by default, and separate from the "what to '
        'practise next" card on Home, which is always shown either way. '
        'Show technical reading (cents): off by default; turning it on '
        'adds the precise pitch number alongside the plain-language '
        'feedback in both Practice and Test mode, for anyone who wants '
        'the exact number instead of just "a little low."',
  ),
  HelpTopic(
    title: 'Why does the app ask for microphone or notification permission?',
    body:
        'The app only asks for the microphone the first time you tap '
        '"Start listening" in Practice mode or Test mode — never before, '
        'and never anywhere else. Audio is analysed in the moment and is '
        'never saved to a file or sent anywhere; see "Your data and '
        'privacy" below. It only asks for notification permission if '
        "you turn on the daily reminder in Settings — if you never turn "
        'that on, it never asks.',
  ),
  HelpTopic(
    title: 'Practice or Test mode isn\'t hearing me properly — what do I check?',
    body:
        'Play in a reasonably quiet room, with the phone within a '
        'couple of feet of the harmonica, and give the note a clear, '
        'steady breath rather than a short tap. If the dial stays '
        'centered on nothing or the verdict says it didn\'t hear a clear '
        'note, you may be too quiet, too far from the phone, or between '
        'breaths when the countdown ends — just try again. If it keeps '
        'naming the wrong hole, double check you\'re covering just one '
        'hole with a clean embouchure (see the Clean Single Notes topic) '
        'and that you picked the harp key that matches your actual '
        'harmonica (only "C" is supported right now, in Settings).',
  ),
  HelpTopic(
    title: 'A video won\'t fetch its title or won\'t play — what do I check?',
    body:
        '"Fetch" only works for a real YouTube link, and needs an '
        'internet connection at that moment — everything else about the '
        'app works fully offline. If a YouTube video won\'t play '
        'embedded, use the "open in YouTube app" option instead. A '
        'non-YouTube link never auto-fetches a title (you type one '
        'yourself when filing it) and always opens externally in your '
        "browser or whichever app handles that link, rather than "
        'playing inside Harmonica Coach.',
  ),
  HelpTopic(
    title: 'Will I lose my progress if I install an update?',
    body:
        "No — installing a newer version of this app over the current "
        "one keeps everything (progress, notes, videos, test history, "
        "settings), as long as it's installed the normal way (over the "
        'top, not uninstalled first) and signed with the same key the '
        'developer has been using. Uninstalling the app completely, '
        'before installing a new version, does erase everything, since '
        "all your data lives only on this phone — there's no account or "
        'cloud backup to restore from (see the next topic).',
  ),
  HelpTopic(
    title: 'Your data and privacy',
    body:
        'Everything you do in this app — progress, notes, settings, '
        'filed videos, test scores — is stored only on this phone, in a '
        'local database the app manages itself. There are no accounts, '
        'no sign-in, no analytics, no crash reporting, and no ads '
        'anywhere in this app. The only two things that ever use the '
        'internet are fetching a pasted YouTube video\'s title/thumbnail '
        '(only when you tap "fetch"), and opening a video you chose to '
        'play (embedded for YouTube, or in another app for anything '
        'else). Nothing is ever uploaded, including audio from Practice '
        'or Test mode, which is analysed in the moment and never saved '
        'or transmitted.',
  ),
];
