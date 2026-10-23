# Harmonica Coach — Autonomous Build Brief (v1.1)

You are building **Harmonica Coach**, an offline-first Android app (Flutter/Dart),
**autonomously**, in a Claude Code cloud session. The owner is a coding beginner
who will not be supervising closely. Read this whole brief, then read
`harmonica-coach-manifest.md` (the product spec and decisions log) before
writing any code. Where this brief and the manifest differ, **this brief wins**.

**This development's scope: v0.1 + v0.2 + v0.3, built as ONE continuous
development, delivered as ONE release (`HarmonicaCoach-v0.3.apk`). Stop after
v0.3.** v0.4 and v1.0 are described below for context only, so that the design
leaves room for them — do not build them now.

---

## 0. Operating rules (read first, follow throughout)

1. **Work autonomously.** Do not stop to ask questions. When a choice is
   needed, pick the sensible option, record it in the manifest's Decisions log
   (date, decision, reason), and carry on.
2. **Stop only for a genuine blocker** you cannot work around (e.g. a required
   download domain is blocked). In that case: write the exact problem and the
   exact fix the owner must make into `BUILD_LOG.md`, commit, push, and end with
   a plain-language message explaining it.
3. **Branch:** work directly on `main`. Commit after every meaningful milestone
   and **push to `origin main`** after each version below. If pushing to `main`
   is refused, push to a branch and say so clearly at the end.
4. **Checkpointing:** keep `BUILD_LOG.md` at the repo root up to date — current
   version, what is done, what is next, any open problems. If this session is
   resumed (or a new session starts), **read `BUILD_LOG.md` first** and continue
   from where it says, without redoing finished work.
5. **Scope discipline:** build only what is listed in Section 4. Do not add
   features that are not listed. Items marked "out of scope" must not be built.
6. **Privacy rules (non-negotiable):** no accounts, no sign-in, no analytics,
   no telemetry, no crash reporting services, no ads, no cloud storage. All
   data stays on the phone. The only network use allowed in the app is the two
   user-initiated actions in Phase 2 (fetching a pasted video's title/thumbnail,
   and playing an embedded video). Nothing else may touch the internet.
7. **Never invent web links.** You cannot verify YouTube videos from this
   environment, so ship **no video URLs** in the app. Video slots start empty
   for the owner to fill.
8. **Plain language everywhere the owner reads:** UI text, README, release
   notes, BUILD_LOG.md, and your final message. Explain any technical term the
   first time it appears.

---

## 1. Toolchain bootstrap (first task)

The cloud VM is Ubuntu 24.04 with Java 21 and Gradle, but **no Flutter and no
Android SDK**. Write an idempotent script `scripts/setup_toolchain.sh` and run it.
It must be safe to re-run (skip anything already installed), because a later
session may start on a fresh VM.

The script should:
- Install Flutter (stable channel) by cloning `https://github.com/flutter/flutter.git`
  into `$HOME/flutter`, add it to PATH, run `flutter precache --android`.
- Install Android command-line tools (from `dl.google.com`) into
  `$HOME/android-sdk`, then use `sdkmanager` to install `platform-tools`, the
  Android platform and build-tools that the current Flutter stable requires,
  and accept all licences non-interactively.
- Run `flutter config --android-sdk $HOME/android-sdk` and `flutter doctor -v`.

Long downloads may exceed command time limits — run them in the background
and poll. If any download is **blocked by the network policy**, record the
exact domain in `BUILD_LOG.md` and stop (rule 0.2): the owner will add that
domain to the environment's allowed list.

---

## 2. Project setup

- Create the Flutter project **in the repository root** (keep the existing
  README and manifest; you may rewrite the README).
  - App name: **Harmonica Coach**. Application ID: `com.harmonicacoach.app`.
  - `minSdkVersion 26` (Android 8.0); target the latest SDK Flutter stable
    supports. Record this in the Decisions log (owner's devices: Pixel 4a
    emulator on Android 15/API 35, and a OnePlus 12).
- Create `CLAUDE.md` with standing rules for future sessions: the privacy rules
  above, offline-first, plain-language explanations for a beginner owner,
  commit-after-milestones, read `BUILD_LOG.md` first, versioning scheme below.
- Sensible `.gitignore` for Flutter/Android.
- **App signing (important):** every build must be signed with the **same key**,
  otherwise the owner cannot install an update over the previous version
  without uninstalling it and losing their progress data.
  - Check repo visibility: `gh api repos/{owner}/{repo} --jq .private`.
  - **If private:** generate one dedicated "sideload" keystore with `keytool`,
    commit it as `android/app/sideload-keystore.jks` with an
    `android/key.properties` file, wire it into the release build config, and
    note in the README that this key is for personal sideloading only and must
    be replaced before any Play Store release.
  - **If public:** do NOT commit a keystore. Use the default signing, and
    write a clear warning in the README and final message that updates will
    need an uninstall/reinstall.
- Choose a simple, well-documented architecture a beginner could follow later:
  feature folders under `lib/`, one state-management approach (e.g. Riverpod
  or Provider — your choice, record it), comments explaining the *why*.

### Package rules
Before adding any package, check on pub.dev that it is maintained and works
with the current Flutter stable. Prefer fewer packages. Intended choices
(verify each, substitute if unmaintained, and record the decision):
- Local storage: **Hive** — use the community-maintained `hive_ce` if the
  original `hive` is no longer maintained.
- Reminders: `flutter_local_notifications` (use inexact scheduling so no
  "exact alarm" permission is needed).
- Video embedding: `youtube_player_flutter` (or a maintained alternative;
  fallback is opening the link in the YouTube app via `url_launcher`).
- Audio capture + pitch detection: see Phase 3.

---

## 3. Domain facts (C-key, 10-hole, Richter-tuned diatonic)

Use these as the starting data for a **harp configuration** object
(config-with-one-option: key = C only, but stored as data, not hard-coded logic).
Verify against your own knowledge before relying on them.

| Hole | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Blow | C4 | E4 | G4 | C5 | E5 | G5 | C6 | E6 | G6 | C7 |
| Draw | D4 | G4 | B4 | D5 | F5 | A5 | B5 | D6 | F6 | A6 |

Standard bends (no overblows/overdraws):
- Draw bends: 1D (half step), 2D (half, whole), 3D (half, whole, 1½),
  4D (half), 6D (half).
- Blow bends: 8B (half), 9B (half), 10B (half, whole).

Use **relative pitch** throughout (hole number + blow/draw), never "concert
pitch" names in beginner-facing feedback — see the manifest's decision log.

---

## 4. What to build, in order (one version per phase)

Version numbering follows the owner's scheme. Each phase ends with a
**release build** named with its version (see Section 5).

### v0.1 — Phase 1: skill tree, timeline, notes, scheduling (offline, no audio)
- **Skill tree** with these coarse nodes, in order:
  1. Orientation & Anatomy (zero prerequisites; visually first and unmissable)
  2. Clean Single Notes
  3. Simple Melodies
  4. Tongue-Blocking
  5. Bending
  6. Positions & Improvisation
  Each node has a short **original, plain-language lesson** written by you
  (what it is, why it matters, how to practise, common mistakes). Keep it
  accurate and beginner-safe.
- **Progress timeline:** a horizontal roadmap, one stop per node, filled in as
  completed. Tapping a stop shows date started, date completed and time taken.
- **Progress notes:** after a practice session, freeform text + a quick
  self-rating (e.g. 1–5). Notes are listed per node and overall.
- **Scheduling:** the user chooses either (a) a "what to practise next"
  suggestion shown in the app, or (b) a recurring reminder slot via local
  notifications, or both. Request notification permission only when the user
  turns reminders on.
- **Glossary / Concepts:** a plain-language entry for every technical term
  (hole, blow, draw, single note, embouchure, tongue-blocking, bend, cents,
  position, etc.). The **first time** a term appears in a lesson it is a tap-able
  link to its glossary entry.
- **Passive onboarding:** no forced walkthrough. The first time the user lands
  on any node, show a small dismissible tip (a banner or card — **not** a
  blocking pop-up).
- **Settings:** harp key (C only for now), reminder settings, theme
  (light/dark/system).

### v0.2 — Phase 2: curated content library
- One reusable **ingestion pipeline** (paste → check → file) — it will later be
  reused by an optional auto-suggest feature, so build it as a single service,
  not screen-specific code.
- **Paste a link** → fetch title/channel/thumbnail via YouTube's public oEmbed
  endpoint (no API key), only when the user taps "fetch". Handle no-internet
  gracefully.
- **Guided filing:** user picks skill node, level, and harp key (C).
- **Beginner vetting checklist:** a short set of yes/no questions a beginner can
  actually answer (e.g. "Does the teacher say which hole they are playing?").
  Draft the wording yourself and also save it to `CONTENT_CHECKLIST_DRAFT.md`
  for the owner to review — mark it clearly as a draft.
- **Slots, not a blank page:** each node shows empty "add a video for this"
  slots. **Gap-driven prompts:** when the user reaches a node with no videos,
  gently suggest adding one.
- **Starter set:** the shipped starter content is the original text lessons
  from Phase 1 — **no video URLs** (rule 0.7).
- Embedded playback only — never download or re-host videos.
- Add the INTERNET permission for these two features only.

### v0.3 — Phase 3: listening engine + practice mode
- Microphone capture (request RECORD_AUDIO only when the user first opens
  practice) using a maintained package.
- **Pitch detection:** prefer a well-tested pure-Dart YIN or McLeod (MPM)
  implementation you write and test yourself, or a maintained package if one
  is clearly suitable. Guard against octave errors and add a noise gate so
  silence/background noise is not reported as a note.
- Map detected frequency → nearest **hole + blow/draw** using the harp config,
  plus deviation in **cents**.
- **Feedback language:** plain by default ("a little low — relax your mouth
  slightly"); a toggle reveals the technical reading (cents).
- **Practice mode** (ungraded, "just try it"), available from Orientation
  onward: shows the target hole/breath, listens, and gives live feedback.
- **Automated tests you must write and pass:** generate synthetic signals
  (pure sine + harmonic-rich tones resembling a reed instrument) for all 20
  notes, with offsets of ±10, ±25 and ±45 cents, with and without added noise,
  and assert correct hole/breath and cents within tolerance. The real
  microphone cannot be tested in the cloud, so these tests are the proof.

> **STOP HERE for this development.** v0.4 and v1.0 below are the NEXT
> development. Do not build them now, but design the v0.3 listening engine so
> that bend measurement (v1.0) can extend it, and design storage so scored
> test results (v0.4) can be added without reworking existing data.

### v0.4 — Phase 4: test mode + adaptive scheduling (NEXT development)
- **Test mode** (scored), unlocked once Orientation is completed. Short
  sequences of target notes per node; score accuracy and steadiness; store
  every result.
- **Adaptive scheduling:** the "what to practise next" suggestion now weights
  nodes and specific notes with weaker or older scores (a simple, documented
  spaced-repetition rule — explain it in plain language in the README).
- Show test history per node.

### v1.0 — Phase 5: bend-accuracy detection (NEXT development)
- Extend the **same** detection engine (no second audio system) to measure
  bends: for each bendable hole, show how far the pitch has moved toward the
  target bend (half / whole / 1½ steps), with plain-language coaching.
- Bending practice and tests live under the Bending node, which unlocks after
  Clean Single Notes is complete.
- Extend the synthetic tests to cover every bend target in Section 3.

### Out of scope — do NOT build (future v2.x)
- Piece/sequence recognition (full tunes, timing-tolerant matching / DTW)
- Web-refresh that suggests new content
- Graphic tree-style progress view
- Additional harp keys (the config structure must allow them later, nothing more)

---

## 5. Checkpoints and the single release

**At the end of v0.1 and v0.2 (internal checkpoints — no APK):**
1. `flutter analyze` — no errors (fix warnings where reasonable).
2. `flutter test` — all tests pass (unit tests for logic, widget tests for key
   screens).
3. `flutter build apk --release` must succeed (proves it builds) — but do not
   publish the APK.
4. Update `CHANGELOG.md`, `BUILD_LOG.md` and the manifest.
5. Commit with message `checkpoint vX.Y: <summary>` and push to `origin main`.
6. Move straight on to the next version without waiting.

**At the end of v0.3 (the release):**
1. Run all of steps 1–3 above.
2. Copy the APK to `releases/HarmonicaCoach-v0.3.apk` — a single universal APK,
   under ~95 MB (GitHub's file limit is 100 MB). Set `version` in
   `pubspec.yaml` to `0.3.0+3`.
3. Write `releases/RELEASE_NOTES.md`: everything in v0.1–v0.3, in plain
   language, plus a **"How to check this on your phone"** checklist covering
   every feature — especially practice mode with a real harmonica.
4. Update `CHANGELOG.md`, `BUILD_LOG.md`, and the manifest (Section 7).
5. Commit with message `v0.3: first release` and push to `origin main`.

**Fallback:** if, after genuine effort, the v0.3 listening engine cannot be
made to pass its tests, do NOT ship a broken v0.3. Instead publish the last
good checkpoint as `releases/HarmonicaCoach-v0.2.apk` (version `0.2.0+2`) with
release notes, leave the v0.3 work-in-progress clearly marked in
`BUILD_LOG.md`, and explain the problem in your final message.

## 6. When everything is done (or you must stop)

End the session with a plain-language message to the owner covering:
- what was completed (v0.1–v0.3) and where the APK is,
- how to install the latest APK on the emulator and on the phone,
- what they must test by hand with their real harmonica,
- known limitations or anything you were unsure about,
- any decisions they might want to revisit.

---

Set "Next session — start here" in the manifest to: build v0.4 (test mode +
adaptive scheduling) and v1.0 (bend detection) as the next development.

## 7. Keep the manifest current

`harmonica-coach-manifest.md` is the long-term source of truth. At the end of
each version, update: Status and Last updated (Section 1), Tech setup incl. the
real packages chosen and min Android version (Section 3), Project structure
(Section 4), GitHub details (Section 5), Testing — what is tested and works,
known bugs (Section 6), Decisions log (Section 7), and "Next session — start
here" (Section 8).
