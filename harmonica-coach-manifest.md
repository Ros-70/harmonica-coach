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
- **Status:** Ready for autonomous build (no code yet) — see HARMONICA_BUILD_BRIEF_v1.1.md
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
- **Language / framework:** Flutter / Dart
- **Editor:** VS Code (Windows 11)
- **Min Android version target:** Android 8.0 (minSdk 26); target latest SDK
- **Key libraries / packages used:**
  - Real-time pitch detection package (TarsosDSP-based option confirmed viable
    on Android via web search — **verify current maintenance/version at build
    time**, package landscape shifts)
  - `youtube_player_flutter` (embed only — never download/re-host content)
  - `flutter_local_notifications` (practice reminders, for the scheduled-slot
    option)
  - **Hive** (all local storage — metadata, progress, content library, scores)
  - Simple HTTP client for pulling video title/channel/thumbnail on paste
    (no-API-key route for v1; YouTube Data API is a later option if needed)

## 4. Project structure
- **Repo folder name:** harmonica-coach
- **Main files and what they do:**
  - `` —
  - `` —

## 5. GitHub
- **Repo URL:** github.com/<your-username>/harmonica-coach (private)
- **Branch in use:** main
- **Last commit summary:**
- **Last commit date:**

## 6. Testing
- **Method:** Automated tests in the cloud build (incl. synthetic-tone tests for
  pitch detection) → emulator → physical device with a real harmonica
- **Emulator/device used:** Pixel 4a emulator (Android 15, API 35); OnePlus 12
- **What has been tested and works:**
  -
- **Known bugs / open issues:**
  -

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

## 8. Next session — start here
- **Where we left off:** Scope locked; switched to an autonomous cloud build.
  Build brief written (HARMONICA_BUILD_BRIEF_v1.1.md). No code yet.
- **Next 1–3 tasks:**
  1. Owner: create private GitHub repo `harmonica-coach`, upload this manifest
     and the build brief, connect GitHub at claude.ai/code, set up the cloud
     environment.
  2. Start the cloud session with the one-line kickoff message.
  3. Claude Code builds v0.1 → v0.3 in one development (one APK, v0.3),
     logging progress in BUILD_LOG.md. v0.4 + v1.0 come next.
- **Anything I (the developer) need to do manually first:**
  - Review CONTENT_CHECKLIST_DRAFT.md once v0.2 is built
  - Test each APK on the emulator/phone; test v0.3+ with the real harmonica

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
