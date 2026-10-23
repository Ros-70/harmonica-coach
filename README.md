# Harmonica Coach

An offline-first Android app that teaches 10-hole diatonic harmonica
step by step — and, from Practice mode onward, actually listens to you
play and tells you how close you are.

**Status:** v0.1 through v0.3 built as one development. The release is
`releases/HarmonicaCoach-v0.3.apk` — see `releases/RELEASE_NOTES.md` for
what's in it and a checklist for trying it on your phone.

## What this app does
- A guided skill tree: Orientation & Anatomy → Clean Single Notes →
  Simple Melodies → Tongue-Blocking → Bending → Positions &
  Improvisation, each with an original plain-language lesson.
- A progress timeline and freeform practice notes with a quick
  self-rating.
- A "what to practise next" suggestion, plus an optional daily
  reminder.
- A glossary — every technical term gets a plain-language definition,
  linked the first time it appears in a lesson.
- A video library you build yourself by pasting YouTube links — the app
  never adds one on its own.
- **Practice mode:** pick a note, play it on a real harmonica, and get
  live feedback in plain language (with an optional technical cents
  reading).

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
flutter test test/harp_config_test.dart test/scheduling_service_test.dart \
  test/ingestion_service_test.dart test/yin_pitch_detector_test.dart
bash scripts/run_flutter_tests.sh test/widget_smoke_test.dart
flutter build apk --release
```

(The widget tests run through that wrapper script rather than plain
`flutter test` because of a container-specific shutdown hang — see
`BUILD_LOG.md` for why; it doesn't affect the app itself.)
