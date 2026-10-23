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
- **Status:** v0.1 and v0.2 built and checked (internal checkpoints); building v0.3 next
- **Date started:** 23 October 2026
- **Last updated:** 23 October 2026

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
  - Reserved for v0.3: an audio-capture package (`record`, most likely) —
    pitch detection itself is planned as pure Dart (YIN/MPM), not a
    package, per the build brief.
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
  - `scripts/setup_toolchain.sh` — idempotent Flutter + Android SDK
    installer for a fresh cloud session.
  - `scripts/run_flutter_tests.sh` — test runner wrapper that works
    around this container's widget-test shutdown hang (see BUILD_LOG.md).

## 5. GitHub
- **Repo URL:** github.com/Ros-70/harmonica-coach (private)
- **Branch in use:** `ccr-ca9d52a3-qdqb6h` (this cloud session's working
  branch — the session environment requires developing/pushing here
  rather than directly to `main`; merge to `main` separately if desired)
- **Last commit summary:** Scaffold Flutter project and build v0.1
  (skill tree, timeline, notes, scheduling)
- **Last commit date:** 23 October 2026

## 6. Testing
- **Method:** Automated tests in the cloud build (incl. synthetic-tone tests for
  pitch detection) → emulator → physical device with a real harmonica
- **Emulator/device used:** Pixel 4a emulator (Android 15, API 35); OnePlus 12
- **What has been tested and works:**
  - `flutter analyze`: clean, no issues (as of v0.2).
  - Unit tests (24 as of v0.2): harp frequency→cents math and
    nearest-tone lookup; the "what to practise next" suggestion rule;
    YouTube link/id parsing (watch URLs, youtu.be, Shorts, embed links,
    bare ids, invalid input).
  - Widget tests (4 as of v0.2): home screen shows the suggestion card;
    skill-tree screen lists all 6 nodes; a node's detail screen shows
    the empty-videos gap prompt.
  - `flutter build apk --release`: succeeds both times, output verified
    signed with the sideload keystore (not debug).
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

## 8. Next session — start here
- **Where we left off:** v0.1 built, checked (`flutter analyze` clean, 13
  tests pass, release APK builds and is correctly signed), and committed
  as a checkpoint. Building v0.2 (curated content library) next, in the
  same session, per the build brief's "build v0.1 through v0.3 as one
  development" instruction.
- **Next 1–3 tasks (this development, continuing now):**
  1. v0.2: ingestion pipeline, YouTube oEmbed fetch, guided filing,
     vetting checklist draft, empty content slots, checkpoint.
  2. v0.3: listening engine (pure-Dart pitch detection) + practice mode,
     synthetic-tone automated tests, release APK + release notes.
  3. (Next *development*, not this one): v0.4 (test mode + adaptive
     scheduling) and v1.0 (bend detection) — see the build brief and
     Section 2 of this manifest's build order.
- **Anything I (the developer) need to do manually:**
  - Review `CONTENT_CHECKLIST_DRAFT.md` once v0.2 is built.
  - Install the v0.3 APK (end of this development) on the Pixel 4a
    emulator and the OnePlus 12; test every feature by hand, especially
    practice mode with a real harmonica.
  - This cloud session developed on branch `ccr-ca9d52a3-qdqb6h` (a
    session-environment requirement) rather than directly on `main` —
    merge it to `main` if you want `main` to have this code.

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

**Handoff note for Claude Code:** Superseded by HARMONICA_BUILD_BRIEF_v1.1.md,
which builds steps 1–3 now as one development (v0.3 release); steps 4–5 (v0.4, v1.0)
are the next development; steps 6–7 remain out of scope.
Original note: Build step 1 only first — a working offline
skill tree + timeline + scheduler is usable on its own and contains zero of the
hard audio work. Treat real-time audio (steps 3+) as the hard, fiddly part and
sequence it deliberately, not first. The paste→vet→file ingestion built in
step 2 is the same pipeline an optional future auto-suggest would plug into —
build it as one reusable pipeline, not a one-off.
