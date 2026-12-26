# Harmonica Coach

An offline-first Android app that teaches 10-hole diatonic harmonica
step by step — and, from Practice mode onward, actually listens to you
play and tells you how close you are. Three levels, from complete
beginner to a live trainer for bending notes.

**Status:** v1.2. The release is `releases/HarmonicaCoach-v1.2.apk` — see
`releases/RELEASE_NOTES.md` for what's in it and a checklist for trying
it on your phone.

## What this app does
- A guided skill tree: Orientation & Anatomy → Clean Single Notes →
  Simple Melodies → Tongue-Blocking → Bending → Positions &
  Improvisation, each with an original plain-language lesson.
- A progress timeline and freeform practice notes with a quick
  self-rating (editable and deletable).
- A "what to practise next" suggestion, plus an optional daily
  reminder — see "The adaptive suggestion rule" below for how it
  decides.
- A glossary — every technical term gets a plain-language definition,
  linked the first time it appears in a lesson.
- A video library you build yourself by pasting a link (YouTube or
  otherwise) — the app never adds one on its own.
- **Practice mode:** pick a note, play it on a real harmonica, and get
  live feedback in plain language (with an optional technical cents
  reading) — ungraded, try it as often as you like.
- **Test mode:** a short, scored sequence of 5 notes per topic, saved so
  you can see your progress over time — unlocked once Orientation &
  Anatomy is complete.
- **Bend trainer** (Intermediate and up): draws your pitch as a line
  sliding towards any draw or blow bend, live. The Bending topic's test
  gives a score. "Hear it" plays what you are aiming for.
- **Overblows, overdraws and Free play** (Advanced): Free play names
  whatever you play, including double stops, chords and octaves.
- Settings: harp key, light/dark/system theme, a pastel color palette,
  a text-size slider, and an optional daily reminder.
- A detailed in-app Help screen (under More) covering every screen,
  permissions, and troubleshooting.

## The adaptive suggestion rule
Before you've taken any test, the home screen's "what to practise next"
card just points at the next topic in order. Once you've taken at least
one test anywhere, it switches to a simple rule: for every topic you
could currently work on, it asks "how due is this?" —
- A topic you've never tested is always maximally due.
- A topic you have tested gets more due the weaker your last score was,
  *and* more due the longer it's been since you last tested it — so
  letting something slide eventually outweighs even a good old score.

Whichever topic is most due gets suggested, and if your last attempt on
it had a specific note you missed, the suggestion names it directly
(e.g. "hole 3 draw needed the most work") instead of a generic nudge.

## Privacy
Everything stays on your phone. No accounts, no analytics, no ads, no
cloud storage. The only two things that ever touch the internet are
both things you choose to do: fetching a pasted video's title/thumbnail,
and playing an embedded video.

## For developers (or a future Claude Code session)
Read `BUILD_LOG.md` first — it says exactly where things stand and what
comes next. `CLAUDE.md` has the standing rules (privacy, versioning,
process). `harmonica-coach-manifest.md` is the long-term product spec
and decisions log.

Quick start, once the toolchain is installed (`scripts/setup_toolchain.sh`):

```sh
flutter analyze
flutter test $(ls test/*_test.dart | grep -v widget_smoke)
bash scripts/run_flutter_tests.sh test/widget_smoke_test.dart
flutter build apk --release
```

(The widget tests run through that wrapper script rather than plain
`flutter test` because of a container-specific shutdown hang — see
`BUILD_LOG.md` for why; it doesn't affect the app itself.)
