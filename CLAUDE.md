# Harmonica Coach — standing rules for Claude Code sessions

This file is read automatically by future Claude Code sessions working in
this repo. It carries rules that must hold for every version, not just the
one being built right now.

## Who this app is for
The owner is a coding beginner (mostly familiar with Excel, not Flutter) who
is **not** closely supervising builds. Sessions here should work
autonomously, make sensible calls on ambiguous points, record the call and
the reason in the manifest's Decisions log (`harmonica-coach-manifest.md`
Section 7), and keep going rather than stopping to ask.

## Before doing anything else in a new session
1. Read `BUILD_LOG.md` at the repo root. It says the current version, what's
   done, what's next, and any open problems. **Continue from there** — do not
   redo finished work.
2. Read `harmonica-coach-manifest.md` — the long-term product spec and
   decisions log.
3. If a numbered build brief (e.g. `HARMONICA_BUILD_BRIEF_v*.md`) exists for
   the current piece of work, it wins over the manifest where they differ.

## Privacy rules (non-negotiable, every version)
- No accounts, no sign-in, no analytics, no telemetry, no crash-reporting
  services, no ads, no cloud storage. All user data stays on the phone
  (Hive, local files).
- The **only** network use anywhere in the app is: (a) fetching a pasted
  video's title/thumbnail via YouTube's oEmbed endpoint, triggered only when
  the user taps "fetch", and (b) playing an embedded video the user chose.
  Nothing else may touch the internet. Do not add a package or call that
  phones home for any other reason (no update checks, no "send feedback"
  endpoints, no ad SDKs).
- Never invent or ship a YouTube video URL. This build environment cannot
  verify real videos. Video slots start empty for the owner to fill in
  themselves.

## Plain language everywhere the owner reads
UI text, README, release notes, `BUILD_LOG.md`, commit messages the owner
might see, and your own chat messages should explain technical terms the
first time they appear. In-app, this also means: feedback defaults to plain
language (e.g. "a little low — relax your mouth slightly"); technical
readings (cents, Hz) are opt-in via a toggle, never the default. Harmonica
notes are always described as **relative pitch** (hole number + blow/draw),
never as absolute "concert pitch" names like "D4" in anything a beginner
player reads — a C-key harp's hole 2 draw is a different concert note on a
different harp, and "wrong note" errors from that mismatch would mislead a
beginner who doesn't know why.

## Process rules
- Commit after every meaningful milestone. Use `checkpoint vX.Y: <summary>`
  for internal checkpoints and `vX.Y: <summary>` for an actual release.
- Keep `BUILD_LOG.md` current: version, done, next, open problems.
- Keep `harmonica-coach-manifest.md` current at the end of each version
  (Sections 1, 3–8 especially).
- Versioning: `vX.Y` tracks the phase being built (see the build brief for
  the phase list). `pubspec.yaml` version is `X.Y.0+N` where N increments
  per release build.
- Before adding any package: check it's still maintained and works with the
  current Flutter stable on pub.dev. Prefer fewer packages. If an intended
  package (see the manifest, Section 3) is no longer maintained, substitute
  a maintained alternative and record the swap in the Decisions log.
- When writing a Riverpod `Notifier` setter that mutates a Hive object
  and saves it: build a genuinely new instance (a `copyWith`) before
  assigning it to `state`, never mutate-then-reassign the same object
  (`state = state`). Riverpod only notifies watchers when the state
  *reference* changes — reassigning an identical object is a silent
  no-op, and the exact bug that made every Settings toggle do nothing in
  v0.3 (see BUILD_LOG.md). Any `Notifier<SomeHiveObject>` is at risk of
  this; the fix pattern is `AppSettings.copyWith` in
  `lib/data/models/app_settings.dart`.
- Never write a `testWidgets()` test that awaits a real Hive box write
  (directly, or indirectly via a Notifier/repository call) — it hangs
  forever in this project's test environment, confirmed with a minimal
  reproduction with no app code involved at all (see BUILD_LOG.md).
  Test that logic with a plain `test()` and a bare `ProviderContainer()`
  instead (pattern: `test/settings_notifier_test.dart`); keep
  `testWidgets` tests to UI structure/navigation that doesn't need a
  Hive write to actually resolve.
- Tests of musical facts (pitches, bend depths, tunings) must compare
  against hand-written published values, never against numbers derived
  from the app's own data. v1.0 shipped every bend target at half depth
  because app and tests shared one mistake (see BUILD_LOG.md).
- The owner is learning harmonica and cannot bend yet, so never rely on
  them to confirm bends, overblows or octaves by playing. Send test sounds
  whose contents are known, checked through the app's own engine first.
- Never use `ref` inside a widget's `dispose()`: Riverpod 3 throws, and
  whatever came after it never runs. That left the microphone on in v1.0.
  Cancel a stream subscription instead (pattern: `BendTrainerScreen`).
- If you ever change `namespace` or `applicationId` in
  `android/app/build.gradle.kts`: also move every Kotlin/Java source file
  under `android/app/src/main/kotlin/` (or `java/`) to match, and update
  each file's `package` declaration. A mismatch compiles and builds
  completely fine — `flutter analyze`, `flutter test`, and even `flutter
  build apk --release` all succeed — but the app crashes immediately on
  launch on a real device, because the manifest's launcher activity no
  longer resolves to the actual compiled class. (This happened once,
  during v0.3's release; see BUILD_LOG.md.) Verify with `aapt dump badging
  <apk> | grep launchable-activity` and confirm a class with that exact
  descriptor exists via `dexdump` on `classes.dex`, if in doubt.
- Signing: every release must be signed with the same key so the owner can
  install updates without losing their local progress data (Hive is
  per-signing-key sandboxed on Android). If a dedicated sideload keystore
  exists at `android/app/sideload-keystore.jks`, keep using it — do not
  regenerate it. It's only safe to commit because this repo is private.

## Architecture
- State management: **Riverpod**.
- Local storage: **Hive** (`hive_ce` if plain `hive` stops being maintained)
  — one box per data type (progress, notes, settings, content, etc).
- Code is organised by feature under `lib/features/<feature>/`, with
  shared domain data (harp config, Hive models) under `lib/data/` and
  cross-cutting services (notifications, ingestion, pitch detection) under
  `lib/services/`.
- The harmonica's layout (holes, blow/draw notes, bend steps) is **data**,
  not hard-coded logic, in `lib/data/harp/harp_config.dart` — so a future
  second harp key doesn't need a rewrite, only a new config entry.
- The listening engine (pitch detection → hole/breath/cents) is one engine,
  shared by every screen: `ListeningService` → `PitchAnalyzer` →
  `PitchTracker` (YIN, MPM or Hybrid), with `ChordDetector` (Basic Pitch)
  added only where a screen asks for chords. Extend it; never open the
  microphone anywhere else.
- Player levels (`PlayerLevel`) only decide what is shown. Each includes
  everything below it and nothing is ever locked by level. Beginner keeps
  the original features.
