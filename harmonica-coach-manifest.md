# App Technical Manifest — Harmonica Coach

> Filled-in copy of APP_MANIFEST_TEMPLATE.md, seeded from Entry 003 in
> app-ideas-technical-manifest.md and the scoping discussion that followed it.
> This file — not chat history — is the source of truth for this app going
> forward. Update at the end of every session.

---

## 1. App identity
- **App name:** Harmonica Coach
- **One-line purpose:** Coaches a complete beginner from zero to intermediate
  on a 10-hole diatonic harmonica, using a guided skill tree, hand-curated
  content, and a listening engine that hears what you play and gives objective
  feedback.
- **Status:** v1.2 released (`releases/HarmonicaCoach-v1.2.apk`): "Hear
  it", overblows and overdraws, and Free play with chords and octaves. v1.3
  is next in the approved expansion — see BUILD_LOG.md, "Next".
- **Date started:** 23 October 2026
- **Last updated:** 26 December 2026

## 2. What the app does
- **Problem it solves:** A true beginner with no musical background and no
  training has no way to know if they're actually playing a note correctly —
  video tutorials can't listen. This app hears you play and tells you.
- **Core features (v1):**
  - Skill tree: Orientation & Anatomy → clean single notes → simple melodies →
    tongue-blocking → bending → positions/improv (coarse-grained, ~5–7 nodes;
    split later if a node proves too broad)
  - Practice mode (ungraded, "just try it") — available from Orientation onward
  - Test mode (scored, feeds the scheduler) — unlocked once past Orientation
  - Real-time single-note detection (foundational listening capability — the
    thing that lets the app teach at all, not deferred)
  - Bend-accuracy detection, built as an extension of the same detection
    engine, sequenced later in the curriculum (after breath control is solid)
  - Guided content curation: slots not blank page, beginner-answerable vetting
    checklist, paste-a-link → guided filing (skill / level / harp key), small
    shipped starter set for the earliest rungs, JIT gap-driven prompts
  - Progress timeline: horizontal roadmap, one stop per skill node, filled in
    as completed, date/time-taken shown per node on tap
  - Progress notes: freeform text + a quick per-session self-rating
  - Scheduling: both content-only suggestion *and* optional calendar
    slot/reminder, user's choice which they use
  - Glossary/Concepts: plain-language entry for every technical term,
    contextually linked the first time it appears; feedback defaults to plain
    language ("a little low — relax your mouth slightly"), technical reading
    (cents) available on request, not default
  - Passive onboarding: no forced walkthrough, but Orientation is visually
    first/unmissable, and ambient contextual tips appear on first landing on
    any node (not a gated modal)
- **Nice-to-have features (later):**
  - Piece/sequence recognition (full tune, timing-tolerant matching — DTW)
  - Optional web-refresh that suggests new candidate content into the same
    vetting screen for one-tap approval (never auto-publishes)
  - Graphic/tree-style progress visualization, if the timeline view feels flat
    once in daily use
  - Additional harp keys (see tech setup — currently hardcoded to one)

## 3. Tech setup
- **Platform:** Android
- **Language / framework:** Flutter 3.47.7 (stable) / Dart 3.13.5
- **Editor:** VS Code (Windows 11)
- **Min Android version target:** Android 8.0 (minSdk 26); targetSdk/compileSdk
  36 (whatever this Flutter stable ships)
- **State management:** Riverpod (`flutter_riverpod` 3.x), plain
  `Notifier`/`NotifierProvider` — no code generation, to keep the pattern
  readable for a beginner maintaining this later.
- **Key libraries / packages used (verified on pub.dev as actively
  maintained at build time):**
  - **`hive_ce` + `hive_ce_flutter`** for local storage (metadata, progress,
    content library, scores) — switched from plain `hive`, which hasn't
    been published since mid-2022; `hive_ce` is the maintained community
    continuation and was published within the last two weeks at build time.
  - `hive_ce_generator` + `build_runner` (dev-only) to generate the
    `TypeAdapter`s.
  - `flutter_local_notifications` + `timezone` + `flutter_timezone`
    (daily practice reminder, inexact scheduling — no "exact alarm"
    permission needed).
  - `uuid`, `intl`, `path_provider` (support packages).
  - v0.2: `http`, `youtube_player_flutter` 10.x (a 10.0 rewrite — its
    `YoutubePlayerController` is now re-exported from
    `youtube_player_iframe`; use `.fromVideoId(videoId:, autoPlay:)` and
    `.close()`, not the old `initialVideoId`/`flags`/`.dispose()` API
    that its own README quick-start still shows at the time of writing),
    `url_launcher`.
  - v0.3: `record` 7.x for raw PCM microphone capture. Pitch detection
    itself (`lib/services/pitch/yin_pitch_detector.dart`) is pure Dart —
    a YIN implementation written and tested for this app, per the build
    brief, not a third-party pitch-detection package.
  - v0.3.1 (owner feedback round): `url_launcher` (already a transitive
    dependency via `youtube_player_flutter`, now used directly to open
    non-YouTube video links and to open a chosen video in the YouTube
    app) — no new package added.
  - v0.4 + v1.0: no new packages — test mode and bend-accuracy detection
    both reuse the existing Hive storage, `record`/`YinPitchDetector`
    audio pipeline, and `uuid` (already a dependency, now also used for
    `TestAttempt` ids the same way `ProgressNote`/`ContentItem` ids are
    built).
  - Polish round: `flutter_launcher_icons` (dev-only; actively
    maintained on pub.dev, resolved cleanly against current Flutter
    stable) generates the Android adaptive + legacy launcher icon from
    `assets/icon/` at build time — nothing added to the shipped app
    itself.
- **Signing:** one dedicated sideload keystore, committed (repo is
  private) at `android/app/sideload-keystore.jks`, wired via
  `android/key.properties`. Must be reused for every future build —
  never regenerated — so updates install over old versions without the
  owner losing progress data.

## 4. Project structure
- **Repo folder name:** harmonica-coach
- **Main files and what they do:**
  - `lib/main.dart` — entry point: sets up Hive, then runs the app.
  - `lib/app/` — `app.dart` (root `MaterialApp`), `theme.dart`,
    `providers.dart` (all Riverpod providers/notifiers in one place).
  - `lib/data/harp/` — `harp_config.dart` (the `HarpConfig`/`HoleTone`
    data model + cents math), `c_key_harp.dart` (the actual C-key data
    from the build brief, Section 3).
  - `lib/data/models/` — Hive models: `SkillNodeProgress`, `ProgressNote`,
    `AppSettings` (+ generated `.g.dart` adapters).
  - `lib/data/content/` — static authored content: `skill_nodes_content.dart`
    (the 6 lessons), `glossary_content.dart`, `onboarding_tips.dart`.
  - `lib/data/hive_setup.dart` — registers adapters, opens boxes.
  - `lib/services/` — `progress_repository.dart` (the one place that
    touches Hive boxes), `notification_service.dart`,
    `scheduling_service.dart` (the "what to practise next" rule).
  - `lib/features/<name>/` — one folder per screen area: `skill_tree`,
    `timeline`, `notes`, `glossary`, `settings`, `home`, `onboarding`,
    `content` (v0.2: guided filing + video playback screens).
  - `lib/data/models/content_item.dart`, `lib/data/content/vetting_checklist.dart`
    — v0.2's filed-video model and the beginner checklist questions.
  - `lib/services/ingestion_service.dart` — the "paste → check" half of
    the content pipeline (URL parsing + oEmbed fetch); "file" is
    `ProgressRepository.addContentItem`.
  - `lib/services/pitch/yin_pitch_detector.dart` — the pure-Dart YIN
    pitch detector (v0.3), with a noise gate and a narrowed frequency
    search range as its main octave-error defence.
  - `lib/services/pitch/practice_engine.dart` — ties the detector,
    `HarpConfig.nearestTone`, and `feedback_tiers.dart`'s plain-language
    text together into one `PracticeReading` the UI can show.
  - *(Replaced in v1.1 by `lib/services/listening_service.dart`, below.)*
    `lib/services/audio_capture_service.dart` — wrapped the `record`
    package into a stream of normalised sample windows.
  - `lib/features/practice/practice_mode_screen.dart` — the Practice
    tab; ungraded, available any time, no lock.
  - `test/support/synthetic_signal.dart` — generates the sine/
    harmonic-rich/noisy test signals `test/yin_pitch_detector_test.dart`
    uses for its 280+ cases (no real microphone needed/available here).
  - `scripts/setup_toolchain.sh` — idempotent Flutter + Android SDK
    installer for a fresh cloud session.
  - `scripts/run_flutter_tests.sh` — test runner wrapper that works
    around this container's widget-test shutdown hang (see BUILD_LOG.md).
  - v0.3.1 (owner feedback round) additions: `lib/app/color_palettes.dart`
    (the Settings palette options); `lib/data/content/care_guide_content.dart`
    + `lib/features/care_guide/care_guide_screen.dart` (harmonica care
    guide); `lib/features/content/video_library_screen.dart` +
    `lib/features/content/widgets/video_item_tile.dart` (all-videos
    screen + shared tile with edit/delete); `lib/features/notes/widgets/note_list_tile.dart`
    (shared note tile with edit/delete); `lib/features/practice/widgets/cents_gauge.dart`
    (the live tuning-dial `CustomPainter` used in the redesigned Practice
    mode).
  - v0.4 + v1.0 additions: `lib/data/models/test_attempt.dart`
    (`TestAttempt`/`TestNoteResult` Hive models, plus the
    accuracy/steadiness/scorePercent getters); `lib/data/content/node_test_notes.dart`
    (`TestTarget`, and which notes/bends each node's test draws from);
    `lib/services/pitch/test_scoring.dart` (the pure, unit-testable
    pass/fail rule — `scoreTarget`); `lib/features/test_mode/test_mode_screen.dart`
    + `lib/features/test_mode/widgets/test_history_tile.dart` (the test
    flow and its history list). `PracticeEngine.analyzeBend` and
    `BendReading` (in `practice_engine.dart`) and
    `plainLanguageBendFeedback` (in `feedback_tiers.dart`) extend the
    existing listening engine for bends — no new file for the engine
    itself, by design (see Decisions log).
  - Polish round additions: `assets/icon/` (the original hand-drawn
    harmonica artwork + the Python script that generated it, not part
    of the shipped app — read at build time by `flutter_launcher_icons`
    only); `lib/data/content/help_content.dart` +
    `lib/features/help/help_screen.dart` (the Help screen's 15 topics).
  - v1.1 additions: `lib/services/listening_service.dart` (microphone and
    background analysis); `lib/services/pitch/` gains `pitch_detector`,
    `mpm_pitch_detector`, `pitch_tracker` and `pitch_analyzer`;
    `lib/features/bend_trainer/`, `train/` and `more/`;
    `lib/features/home/home_tab.dart`; `lib/widgets/` (`HarpMap`,
    `LevelSelector`, `ActionRow`); `assets/fonts/` (Barlow, SIL Open Font
    License). No new packages.
  - v1.2 additions: `lib/services/pitch/chord_detector.dart`,
    `lib/services/reed_sound.dart`, `lib/services/sound_player.dart`,
    `lib/features/free_play/`, `lib/widgets/listening_method_picker.dart`,
    `assets/models/` (Basic Pitch, Apache 2.0). New packages:
    `flutter_litert` 4.5.0 and `audioplayers` 6.8.1, both actively
    maintained.

## 5. GitHub
- **Repo URL:** github.com/Ros-70/harmonica-coach (private)
- **Branch in use:** `ccr-ca9d52a3-qdqb6h` (this cloud session's working
  branch — the session environment requires developing/pushing here
  rather than directly to `main`). **`main` was fast-forward merged to
  match it on 24 October 2026**, at the owner's request, after they
  noticed the APK wasn't visible browsing the repo in GitHub's mobile
  app (it was only ever on the feature branch until then). A future
  session should keep developing on its own `ccr-*` working branch as
  usual, and merge to `main` again only if asked.
- **Last commit summary:** v1.2 — Hear it, overbends, Free play
- **Last commit date:** 26 December 2026

## 6. Testing
- **Method:** Automated tests in the cloud build (incl. synthetic-tone tests for
  pitch detection) → emulator → physical device with a real harmonica
- **Emulator/device used:** Pixel 4a emulator (Android 15, API 35); OnePlus 12
- **What has been tested and works:**
  - `flutter analyze`: clean, no issues (through the v0.4+v1.0 update).
  - Unit tests (407 as of v1.2, plus 12 widget tests): harp frequency→cents math and
    nearest-tone lookup; the "what to practise next" suggestion rule,
    including its new adaptive cases; YouTube link/id parsing; 280+
    synthetic-signal single-note pitch-detection tests (all 20 notes,
    offsets of exactly on pitch and ±10/±25/±45 cents, with and without
    noise, ±5 cents clean/±12 noisy tolerance); 24 synthetic-signal
    bend-detection tests covering all 12 standard bend targets the same
    way, plus 3 bend-direction sanity checks; and 9 tests of the
    test-mode scoring rule and `TestAttempt`'s score getters.
  - Widget tests (5 as of the polish round): home suggestion card;
    skill-tree list; a node's empty-videos gap prompt; Practice tab
    renders unlocked with a target note and "Start listening"; the Help
    icon on Home opens the Help screen with its topics.
  - `flutter build apk --release`: succeeds every time, output verified
    signed with the sideload keystore (not debug).
  - **Not tested:** real microphone input (no mic in this cloud
    container) — synthetic signals are the proof per the build brief.
    The owner must test Practice mode with a real harmonica; see
    `releases/RELEASE_NOTES.md`'s checklist.
- **Known bugs / open issues:** none currently open. (Fixed: the v0.3
  APK crashed immediately on launch due to a package-mismatch build
  defect — see the 2026-10-24 decisions log entry below and
  BUILD_LOG.md. This cloud session has no real device or emulator to
  install-test on, so the owner's report was the only way this surfaced
  — re-confirm the fix on a real device.)
  - Not yet tested on an actual emulator/device — this cloud session has
    no display; the owner should sideload the v0.3 APK (at the end of
    this development) onto the Pixel 4a emulator and the OnePlus 12.
- **Known bugs / open issues:**
  - Container-only quirk (not an app bug): the headless widget-test
    engine hangs on its own process shutdown after finishing every test
    in this cloud container. Worked around with
    `scripts/run_flutter_tests.sh`. See BUILD_LOG.md for detail.

## 7. Decisions log
| Date | Decision | Reason |
|------|----------|--------|
| 2026-07-14 | Curated-first content, not autonomous web curation | A beginner can't judge harmonica content — judging it is the skill they lack. Autonomous quality-ranking (views/likes) is a known failure mode of this class of app. |
| 2026-07-14 | Relative pitch (hole number / scale degree), not absolute | Harmonica is a transposing instrument — same hole+breath gives different concert pitch on different key harps. Prevents constant false "wrong note" errors. |
| 2026-07-14 | Feedback-loop (listening + adaptive scheduling) is the core value, content curation is supporting | A thousand free tutorials exist; almost none can hear you play. This is the actual differentiator. |
| 2026-07-20 | One harp only (C-key, 10-hole, 20-tone diatonic), config-with-one-option not hardcoded constant | Matches current reality (one harp owned); config field costs almost nothing extra and future-proofs a second harp later without a rewrite. |
| 2026-07-20 | Bending is in v1 curriculum, but sequenced after clean single notes; detection engine supports both from the start | Bending is only teachable once breath control is solid — this is a curriculum-order decision, not a v1/v2 feature split. Building bend-detection as an extension of single-note detection avoids a second, separate audio subsystem later. |
| 2026-07-20 | Single-note detection is v1, not deferred | Without it the app can't tell if you played anything correctly — it would just be a video library with a calendar. This is foundational, not a stretch feature. |
| 2026-07-20 | Practice mode (ungraded) ships before test mode (scored); test unlocks after Orientation | A true beginner needs a low-stakes way to try without every attempt feeling graded. Conflating practice and test risks discouraging a brand-new player. |
| 2026-07-20 | Progress shown as a horizontal timeline/roadmap, not a graphic tree | Simpler to build (ordered list, no custom graph layout), reads clearly as linear progress to a true beginner. Graphic tree kept as a later nice-to-have if timeline feels flat. |
| 2026-07-20 | Orientation & Anatomy added as a new zero-prerequisite front node; glossary threaded throughout | Developer/user has no musical background — hole numbers, blow/draw, and terms like "bending" or "tongue-blocking" can't be assumed knowledge. |
| 2026-07-20 | Onboarding is passive with ambient guidance, not a forced walkthrough | Orientation is unmissable by position in the timeline; contextual tips appear on first landing on a node rather than gating access behind a tutorial. |
| 2026-07-20 | Scheduling supports both content-only suggestion and calendar-slot/reminder, user's choice | Ad-hoc practice doesn't materially affect notes/schedule design, so supporting both costs little and matches how the user actually intends to practice. |
| 2026-10-23 | Build autonomously in a Claude Code cloud session from a single build brief, not step-by-step local sessions | Owner wants minimal interaction; cloud session runs without the PC on and has no access to the owner's PC files at all. |
| 2026-10-23 | Versioning: v0.1 (Phase 1) → v0.2 → v0.3 → v0.4 → v1.0 (Phase 5, core complete); v2.x for nice-to-haves | Each phase ships a named APK (HarmonicaCoach-vX.Y.apk) so progress is testable step by step. |
| 2026-10-23 | No video URLs shipped; starter set = original text lessons | Video links can't be verified from the build environment; invented links would mislead a beginner. |
| 2026-10-23 | One dedicated sideload signing key committed to the private repo | Lets each new APK install over the old one without losing progress data. Replace before any Play Store release. |
| 2026-10-23 | Pitch detection verified by synthetic-tone automated tests; real-harp testing by owner | The cloud build has no microphone, so generated test tones are the automated proof. |
| 2026-10-23 | First development builds v0.1–v0.3 in one go, one release APK (v0.3); v0.4 + v1.0 are the next development | Owner wants one delivery; v0.1/v0.2 kept as tested, committed checkpoints; fallback is a v0.2 APK if the listening engine fails. |
| 2026-10-23 | State management: Riverpod, plain `Notifier`/`NotifierProvider`, no code generation | Simpler mental model than `riverpod_generator` for a beginner maintaining this later; still the modern, recommended Riverpod pattern. |
| 2026-10-23 | Storage: `hive_ce` (+ `hive_ce_flutter`, `hive_ce_generator`) instead of plain `hive` | Plain `hive` hasn't published a release since mid-2022 (checked against pub.dev at build time); `hive_ce` is the actively maintained community continuation, API-compatible. |
| 2026-10-23 | Session develops and pushes on branch `ccr-ca9d52a3-qdqb6h`, not directly on `main` | This cloud session's environment requires it (hard constraint from the session setup); supersedes the build brief's generic "push to origin main" for this development. Merge to `main` separately if wanted. |
| 2026-10-23 | `android/gradle.properties`: `org.gradle.workers.max=2`, `org.gradle.parallel=false` | This container's shared network egress got rate-limited (HTTP 429) by Maven Central during a release build with full parallelism; lower concurrency avoided it. |
| 2026-10-23 | Widget tests verified via `scripts/run_flutter_tests.sh` (watches test output) rather than plain `flutter test` | In this container, the headless `flutter_tester` engine hangs during its own process shutdown after every widget test finishes and passes — confirmed harmless (produces a zombie, not ongoing work) but would otherwise look like a stuck build. |
| 2026-10-23 | Content levels (v0.2) are a simple two-value enum: beginner / intermediate | Matches how a beginner actually describes a video ("this one's for beginners") rather than a formal curriculum grade; easy to extend later if it proves too coarse. |
| 2026-10-23 | Vetting checklist answers are stored but never block saving a video | The checklist is the beginner's own judgement call, not a gate the app enforces — matches the "curated-first, not autonomous" philosophy from the very first decisions log entry. |
| 2026-10-23 | Pitch detection: hand-written pure-Dart YIN, not McLeod (MPM) or a package | YIN is well documented and reliable for one monophonic note at a time (exactly what harmonica practice needs); writing it directly (per the build brief) avoids pulling in a DSP package of uncertain Flutter-compatibility. |
| 2026-10-23 | Octave-error defence is a narrowed frequency search range (180 Hz-2300 Hz), not extra harmonic analysis | Simpler and sufficient: nearly every octave-error candidate for a harmonica note falls outside the instrument's actual playable range, so restricting the search range rules them out structurally. |
| 2026-10-23 | `HarpConfig.nearestTone` takes an optional `preferWhenTied` tie-breaker | Hole 2 draw and hole 3 blow are tuned to the exact same pitch (G4) on a real Richter-tuned harmonica — pitch alone can never tell them apart. Practice mode always knows which hole it's listening for, so it passes that as the tie-break rather than guessing. |
| 2026-10-23 | Practice mode is ungraded with no history/storage yet | Matches the build brief exactly: test mode (scored, with history) is v0.4, not v0.3. Keeps the feature set honest about what's actually been built. |
| 2026-10-24 | Fixed: v0.3 APK crashed immediately on launch (owner-reported, Android 16) | `MainActivity.kt`'s package/folder was never updated when `namespace`/`applicationId` changed to `com.harmonicacoach.app` during Section 2's setup — the manifest's launcher activity didn't match the actual compiled class. Fixed, verified via `aapt`/`dexdump`, rebuilt, re-signed with the same key. See BUILD_LOG.md for full detail and the new standing rule added to CLAUDE.md. |
| 2026-10-24 | Fixed: settings toggles had no visible effect (owner-reported) | `SettingsNotifier` mutated the same `AppSettings` object and reassigned it to itself (`state = state`), which Riverpod treats as "nothing changed" (identical reference) — so no toggle on that screen ever visibly updated. Added `AppSettings.copyWith` and rewrote every setter to build a fresh instance. See BUILD_LOG.md. |
| 2026-10-24 | Discovered: `await box.put(...)` on a Hive native-VM box hangs forever inside a `testWidgets()` body in this environment | Confirmed with a minimal reproduction (bare Hive init + put, no app code). Unrelated to the already-known widget-test shutdown hang. Going forward, Notifier/Hive logic is tested with a plain `test()` + bare `ProviderContainer()` (see `test/settings_notifier_test.dart`), not `testWidgets()`. Documented as a standing rule in CLAUDE.md. |
| 2026-10-24 | Added consistent Material 3 component theming + per-topic icons (`lib/app/theme.dart`, `lib/data/content/skill_node_icons.dart`) | Owner asked for visual polish ("plain-jane" look). Purely cosmetic — cards, buttons, nav bar, inputs get rounded corners and warmer surface colors; no behavioural change. |
| 2026-10-24 | Fast-forward merged `ccr-ca9d52a3-qdqb6h` into `main` | Owner noticed the APK wasn't visible on GitHub's mobile app — it only existed on the feature branch. `main` was a direct ancestor so this was a clean fast-forward, no conflicts. Done once, at explicit request; future sessions keep developing on their own working branch. |
| 2026-10-24 | `TestAttempt`/`TestNoteResult` use typeIds 8/9, the next free ones after the existing 1-7 | Hive typeIds must be globally unique and never reused for a different shape once data exists on a device; picking the next free numbers (rather than reusing or renumbering anything) keeps every existing box's stored data readable after the update. |
| 2026-10-24 | `TestNoteResult.breath` is a plain `String` ('blow'/'draw'), not the existing `Breath` enum | `Breath` (in `harp_config.dart`) is pure domain logic with no Hive annotations; turning an already-stable, widely-used file into a Hive type just for this one new model was more change than the benefit of avoiding a tiny string duplication. |
| 2026-10-24 | Test mode scores a note correct within ±25 cents (±35 for a bend), looser than Practice mode's own ±10 "right in the pocket" tier | Test mode is pass/fail for a real human player, not a vibe check on a synthetic signal — a strict threshold borrowed from the pitch-detector's own precision tests would mark almost every real attempt "wrong" even when it sounded fine to the ear. Bending gets extra leeway because the Bending lesson itself says reliable bending can take weeks. |
| 2026-10-24 | Adaptive scheduling's "due score" = (100 - latest test score) + 2 points per day since that test, capped at 100; untested nodes score 100 | A simple, explainable combination of the two real spaced-repetition ingredients (how well you did, how long it's been) rather than a more "correct" but opaque formula — the owner (and a future session) should be able to read the rule and predict what it'll suggest. |
| 2026-10-24 | `PracticeEngine.analyzeBend` measures cents directly against the known bend target rather than through `HarpConfig.nearestTone` | A bend target is always known in advance (the player picked which hole/bend to attempt, the same way Practice mode already knows its target) — searching the whole harp config for the "nearest" tone adds nothing and risks a bend landing closer to a neighbouring hole's pitch than its own target. |
| 2026-10-24 | Tongue-Blocking and Positions & Improvisation's tests re-use plain single-note ranges rather than inventing a new "technique" check | Pitch detection can only tell *which note* sounded, never *which embouchure or playing style* produced it (pucker vs. tongue-blocking are pitch-identical; "good phrasing" isn't a pitch at all) — testing something listening genuinely can't verify would be dishonest about what the app can actually judge. |
| 2026-10-24 | App icon is original artwork (hand-drawn via a Python/Pillow script, `assets/icon/make_icon.py`), not a downloaded image, despite the owner suggesting "maybe by downloading license-free resources" | Tried the download route first — this cloud session's network policy blocks most image/icon sites outright (Wikimedia Commons, OpenClipart, SVG Repo all refused by the egress proxy); the two reachable, genuinely permissive icon sets I could check directly on GitHub (Lucide/ISC, Tabler/MIT) confirmed they simply don't have a harmonica-specific icon, only generic music glyphs. Shipping something I couldn't verify the license of, or that wasn't actually "more representative," seemed worse than drawing one with zero licensing risk. |
| 2026-10-24 | Launcher-icon foreground artwork is drawn larger than its own safe zone (fills ~86% of its canvas width) | Android's adaptive-icon XML (`mipmap-anydpi-v26/ic_launcher.xml`) adds its own ~16% inset around the foreground drawable. A first pass that already padded the harmonica down to a conservative size came out too small once that second, automatic inset was layered on top — sizing the source artwork larger compensates for the inset `flutter_launcher_icons` and Android apply afterward. |
| 2026-10-24 | Help screen content is new/original, not copied from the README or release notes | The audiences differ: the README and release notes are written for the owner/a future Claude Code session reading the repo, while the Help screen is read by whoever is using the phone in the moment, mid-task — e.g. explicitly addressing "Practice mode vs. Test mode," which the owner's own README doesn't need to dwell on but a confused in-app reader does. |
| 2026-10-24 | `ContentItem.videoId` made nullable, `externalUrl` added as the alternative (constructor-asserted exactly-one-of) rather than a separate model | Keeps one model/box for "a filed video" regardless of source, so every existing screen that lists `ContentItem`s (node detail, the new video library) works for both kinds with one shared tile widget, rather than branching per-screen. |
| 2026-10-24 | Non-YouTube links get no automatic title/thumbnail fetch, open externally via `url_launcher` instead of an embedded player | oEmbed is YouTube-specific; fetching metadata from an arbitrary URL would mean a new, unvetted network call to an owner-chosen host, which the privacy rule in CLAUDE.md doesn't allow. A manually-typed title keeps filing a one-step action instead of a blocked one. |
| 2026-10-24 | Settings gets a 6-swatch palette (one warm default + five pastel options) feeding `ColorScheme.fromSeed`, not a full custom-theme builder | Owner asked for "mostly pastel" options specifically; a fixed small set stays easy for a beginner to pick from and keeps every screen's contrast/accessibility already validated by Material 3's seed-color algorithm, rather than letting arbitrary color combinations break readability. |
| 2026-10-24 | Font size is a single slider (0.85x-1.3x) applied globally via `MediaQuery`/`TextScaler`, not a per-screen setting | One simple control matches how the owner described the request; scoping it per-screen would add real complexity for a benefit the owner didn't ask for. |
| 2026-10-24 | Practice mode redesign: a short visible countdown + live dial, then one stable averaged verdict, rather than either alone | Owner asked for both a timer-then-single-verdict approach and a real-time dial, and explicitly invited a different implementation if better — combining them (dial live during the countdown, verdict stable after) gives real-time positional feedback without recreating the flickering-text problem the owner reported, since the *text* never changes mid-reading. |
| 2026-10-24 | Bottom-bar overlap fixed with per-screen `SafeArea(top: false)`, not one app-level `SafeArea` | The bottom navigation shell already reserves its own bottom inset; wrapping the whole app in another `SafeArea` would double-pad every screen under it. Applying it individually to pushed routes and bottom sheets (which don't get the shell's handling) fixes exactly the screens the owner reported without affecting the ones that already worked. |
| 2026-12-26 | Bend depths are stored in real semitones (1/2/3); tests compare against hand-written published frequencies | v1.0 stored fractions of a whole step (0.5/1/1.5) but read them as semitones, halving every target. The tests used the same numbers, so they could not notice. |
| 2026-12-26 | A bend is scored on its best-held half second, in a 5-second window | A player always slides into a bend; averaging the slide marked correct bends wrong. |
| 2026-12-26 | v1.0 bending results are kept but marked "Not counted" (`TestAttempt.scoringVersion`) | They were measured against wrong targets, but deleting the owner's history without asking would be worse. |
| 2026-12-26 | Owner approved a staged expansion: Beginner = today's app; Intermediate = bend trainer, follow-a-tune, progress tree; Advanced = overblows/overdraws, chords, technique names, name-that-tune, algorithm choice. C harp only | Staged so the owner can try each part on a real harp, which cannot be tested in the cloud. |
| 2026-12-26 | Flutter pinned to 3.47.7 in `scripts/setup_toolchain.sh` | A bug-fix release should not also change the framework underneath it. |
| 2026-12-26 | The new look applies at every level, in light and dark; the default stays "match system" | One app should look like one app. The owner was asked and went ahead without objecting; their light/dark setting and palettes still decide. |
| 2026-12-26 | Train opens Practice mode directly for Beginner, and a short menu from Intermediate up | A menu with one entry would only slow a beginner down. |
| 2026-12-26 | The YIN/MPM/Hybrid choice is shown only at Advanced; everyone else gets Hybrid | A beginner can't judge the difference and shouldn't have to. |
| 2026-12-26 | Bend trainer attempts are not saved or scored | Same split as Practice and Test mode: the trainer is rehearsal, the Bending test is the check. |
| 2026-12-26 | Cents stay hidden in the trainer unless "Show technical reading" is on, though the sample screen showed them | Standing rule: technical readings are opt-in. |
| 2026-12-26 | Live pitch and target use different colours, swapped for the Sky and Mint palettes | "What you play" must never look like "what you aim for", whichever accent is chosen. |
| 2026-12-26 | The microphone never takes "audio focus" (`AudioInterruptionMode.none`) | The default stopped other apps' music and let a message ping freeze the trainer. |
| 2026-12-26 | v1.2 started on the owner's "add the Hear it button in v1.2", without waiting for feedback on v1.1 | v1.2 was already an approved stage. Kept on the working branch; `main` untouched until asked. |
| 2026-12-26 | Chords: Basic Pitch scored against playable harp shapes, not used key by key | Knowing the instrument fixes most of the model's mistakes and rules out impossible answers. |
| 2026-12-26 | Octaves are decided with a "wavering overtones" test on top of the model | The model alone misses about three in ten. |
| 2026-12-26 | Free play says "Tongue block" only for holes with silent ones between | It is the only way to play them. Anything else about the tongue can't be heard, so it isn't claimed. |
| 2026-12-26 | `flutter_litert` over `tflite_flutter`; `audioplayers` over hand-written Android code | The first is Google's replacement for the second. Sound playback can't be tested here, so a widely used package is safer than new native code. |

## 8. Next session — start here
- **Start with BUILD_LOG.md, "Next"** — it lists the approved stages
  (v1.1 to v1.3) and replaces the "no next phase" note below.
- **Where v1.0 left off:** every phase in `HARMONICA_BUILD_BRIEF_v1.1.md`
  (v0.1 through v1.0) is built, checked, and released —
  `releases/HarmonicaCoach-v1.0.apk` is the current deliverable. This
  development is **done**. There is no next phase queued; v2.x items
  (full tune recognition, extra harp keys, web-refresh suggestions, a
  graphic tree view) are explicitly out of scope per the build brief.
  A future session should treat further work as a new request from the
  owner, not an assumed continuation — read whatever the owner actually
  asks for before building anything.
- **Anything I (the developer) need to do manually:**
  - **Review `CONTENT_CHECKLIST_DRAFT.md`** — it's draft wording, not
    final (its content was also pasted verbatim into chat once already,
    on request).
  - **Install `releases/HarmonicaCoach-v1.0.apk`** on a real device (it
    installs over the earlier v0.3 APK without losing progress — same
    signing key), and go through `releases/RELEASE_NOTES.md`'s
    checklist — especially Practice mode, Test mode, and the Bending
    topic's bend test with a real harmonica, none of which this cloud
    session can test directly (no microphone here; synthetic-signal
    automated tests are the proof instead).
  - This cloud session developed on branch `ccr-ca9d52a3-qdqb6h` (a
    session-environment requirement) and `main` has been fast-forward
    merged to match it twice now, both times at explicit owner request —
    not an ongoing policy; merge again only if asked.

---

### End-of-session checklist
- [ ] Manifest updated (sections 1, 5, 6, 8 especially)
- [ ] Code committed and pushed to GitHub
- [ ] "Next session — start here" filled in for future me

---

## Build order (full reference, carried from Entry 003)
1. **Skill tree + progress notes + scheduling** — offline, no audio. *Start here.*
2. **Curated content library**, seeded by difficulty (paste→vet→file; link/embed).
3. **Single-note detection + practice mode** (first taste of the feedback loop).
4. **Test mode + adaptive scheduling driven by test scores.**
5. **Bend-accuracy detection** (extension of step 3's engine; curriculum
   introduces it after clean single notes are solid).
6. **Piece / sequence recognition.** *(nice-to-have, later)*
7. *Optional, last:* **web-refresh that suggests** candidates for approval.

**Handoff note for Claude Code:** Superseded by HARMONICA_BUILD_BRIEF_v1.1.md.
Steps 1–3 were built as the v0.3 release; steps 4–5 (v0.4, v1.0) were built
together in a second development and released as v1.0 — see BUILD_LOG.md's
"Built: v0.4 + v1.0" section. Steps 6–7 remain out of scope (v2.x).
Original note: Build step 1 only first — a working offline
skill tree + timeline + scheduler is usable on its own and contains zero of the
hard audio work. Treat real-time audio (steps 3+) as the hard, fiddly part and
sequence it deliberately, not first. The paste→vet→file ingestion built in
step 2 is the same pipeline an optional future auto-suggest would plug into —
build it as one reusable pipeline, not a one-off.
