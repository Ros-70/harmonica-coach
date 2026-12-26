# Build log — Harmonica Coach

Read this file first in any new or resumed session. It says where things
stand, right now, in plain language.

## Current version: v1.2 released (Hear it, overbends, Free play)

**In progress:** the owner-approved Intermediate/Advanced expansion. v1.3
is next (see "Next"). v1.1, v1.1.1 and v1.2 are on the working branch only;
the owner has not yet asked for them to be merged into `main`, nor said how
the bend trainer behaves on their phone.

## Status
v0.1 through v1.0 are all built, tested, and released. The v0.3 round
shipped `releases/HarmonicaCoach-v0.3.apk`; this session built v0.4
(test mode + adaptive scheduling) and v1.0 (bend-accuracy detection)
together, as one development, per the owner's "proceed to the full v1.0
build" request, and released `releases/HarmonicaCoach-v1.0.apk`. This
completes everything in `HARMONICA_BUILD_BRIEF_v1.1.md` — v2.x items
(full tune recognition, extra harp keys, web-refresh suggestions, a
graphic tree view) remain explicitly out of scope, not started.

## Done (all three phases)
- v0.1 — skill tree (6 nodes, original lessons), progress timeline,
  practice notes, "what to practise next" suggestion + optional daily
  reminder, glossary with first-mention links, passive onboarding,
  settings.
- v0.2 — curated content library: paste-a-link ingestion pipeline,
  YouTube oEmbed metadata fetch, guided filing (node/level/harp key),
  beginner vetting checklist (draft at `CONTENT_CHECKLIST_DRAFT.md` —
  **owner should review this**), per-node video slots with a
  gap-driven prompt, embedded playback with an "open in YouTube app"
  fallback. INTERNET permission added for exactly these two features.
- v0.3 — listening engine + practice mode: a pure-Dart YIN pitch
  detector (`lib/services/pitch/yin_pitch_detector.dart`, written and
  tested here, not a third-party package), with a noise gate and a
  narrowed frequency search range to guard against octave errors.
  Maps detected pitch to nearest hole/breath + cents using the existing
  harp config. Plain-language feedback by default
  (`lib/services/pitch/feedback_tiers.dart`), technical cents reading
  behind a Settings toggle. Practice mode screen, available any time
  (no lock), microphone permission requested only on first "Start
  listening" tap. RECORD_AUDIO permission added for exactly this.
- v0.3.1 — owner feedback round: Settings palette/font-size controls,
  note+video edit/delete, non-YouTube video links, a Video library
  screen, a redesigned timed Practice mode with a live dial, a
  harmonica care guide, and fixes for the Settings-toggle bug and
  content hidden behind Android's nav bar. See the "Fixed after owner
  feedback round 3" section below for detail.
- v0.4 + v1.0 (built together) — Test mode (scored, 5-note sequences
  per topic, saved history), an adaptive "what to practise next" rule
  that weighs recent test scores and staleness, and bend-accuracy
  detection extending the same listening engine. See "Built: v0.4 + v1.0"
  below for detail.

## Checks (all passing)
- `flutter analyze` — no issues.
- `flutter test` — all 419 tests pass: 407 that need no screen, and 12
  widget tests (`widget_smoke`, `bend_trainer`, `advanced_level`; run each
  through `scripts/run_flutter_tests.sh`).
  - **Known container quirk, not an app bug:** the headless
    `flutter_tester` engine reliably finishes every widget test but
    then hangs during its own process shutdown instead of exiting.
    Worked around with `scripts/run_flutter_tests.sh` (watches test
    output instead of waiting on the process). Use:
    `flutter test test/harp_config_test.dart test/scheduling_service_test.dart
    test/ingestion_service_test.dart test/yin_pitch_detector_test.dart`
    for the pure-Dart tests (exits cleanly on its own), and
    `bash scripts/run_flutter_tests.sh test/widget_smoke_test.dart`
    separately for the widget tests.
- `flutter build apk --release` — succeeds; output verified signed
  with the sideload keystore (not debug) every time.
- **Not tested:** on an actual emulator or physical device (this cloud
  session has no display or microphone). The release notes'
  "How to check this on your phone" checklist covers this — the owner
  needs to do it, especially Practice mode with a real harmonica.

## Fallback plan status
Not needed — v0.3's listening engine passed its required tests, so the
real release is v0.3, not a v0.2 fallback.

## Next (approved by the owner, C harp only)
Current features stay as the Beginner level; levels can be switched any
time and nothing is locked.
1. ~~Sample screens~~ — approved, see
   https://claude.ai/artifact/At18v6eqmnzSkejR2BWvU8 (private to the
   owner). Still the reference for v1.2 and v1.3.
2. ~~v1.1~~ — done.
3. ~~v1.2~~ — done.
4. **v1.3** — follow-a-tune, name-that-tune from the app's own library
   (about 10 public-domain tunes plus tabs the owner types in), and a
   tree-style progress view.

Useful facts already established: on a C harp every natural note, bend,
overblow and overdraw has its own pitch except hole 2 draw / hole 3
blow, so pitch alone names the technique. Basic Pitch 0.4.0 is Apache
2.0, a 0.2 MB `.tflite`, takes 2-second 22,050 Hz windows, and on
synthetic harp tones got 20/20 single notes, 18/18 double stops, 13/16
three-hole chords and 12/14 octaves (note output averaged, threshold
0.3) before adding any knowledge of the harp's layout.

## Open problems
None blocking. The two things worth remembering (see "Checks" above and
the next two sections): the widget-test shutdown hang is a container
quirk, not a code bug; and Hive box writes hang forever if awaited
inside a `testWidgets` body in this environment (also not an app bug —
see below).

## Built: v1.2 (Hear it, overblows and overdraws, Free play)
**Chords.** `ChordDetector` runs Basic Pitch 0.4.0 (`assets/models/`, Apache
2.0) through `flutter_litert`, in its own isolate, four times a second on
the last two seconds. The model gives a likelihood per piano key; instead
of trusting each key, it scores every shape a harp can play (1 to 4 holes
in a row, or 2 holes with 2 or 3 covered) and takes the best. That raised
three-hole chords from 13/16 to 16/16 on synthetic sounds.

**Octaves.** The upper note hides in the lower one's overtones, so the
model alone finds only about 70% (at 3% false alarms). Two real reeds are
never exactly in tune, so shared overtones waver; one reed's don't.
`_octaveIsSounding` combines the model with that wavering, weights fitted
to 576 synthetic sounds with breath wobble, for about 99%. **These weights
have never met a real harp. If the owner reports single notes shown as
octaves, or octaves missed, start there.**

**Free play.** `FreePlaySession` merges the quick pitch line (bends,
overbends) with the slower chords: an early single-note guess is replaced,
not listed, when a chord follows, and one hole ringing on after a chord is
ignored.

**Overbends.** `HarpNote.bendSemitones` is negative for them.
`HoleTone.overbendSemitones` holds the size of the jump.

**Hear it.** `demonstrationWav` makes the sound, `SoundPlayer` plays it.
While it plays the trainer feeds silence to its session, because the
microphone hears the phone.

**New packages.** `flutter_litert` (Google's; replaces the older
`tflite_flutter`; it can download models if told to, which we never do) and
`audioplayers`. The APK grew from 60 to 85 MB; GitHub refuses files over
100 MB, so watch this in v1.3.

**Test sounds.** The owner has five MP3s: 1 and 2 bends, 3 plain notes, 4
chords and octaves, 5 overblow on 6. All verified through the full engine.

## Fixed in v1.1.1: other sounds stopped the listening
The `record` plugin's default asks Android for "audio focus": it stops
other apps' sound, and pauses the recording for good when anything else
plays, even a notification. `microphoneConfig()` now sets
`AudioInterruptionMode.none`. Found when the owner, who can't bend notes
yet, asked to test with a recording on the same phone. They were sent
three computer-made MP3s (2 draw ½ step, 3 draw 1 step, all plain notes);
fed straight into the engine, all three methods land 8 of 8 bends and name
every plain note.

**Remember:** the owner is learning and cannot bend yet, so never rely on
them to confirm bends (or overblows, chords, octaves) by playing.

## Built: v1.1 (levels, listening engine, bend trainer, new look)
**Listening engine.** `ListeningService` opens the microphone and runs the
analysis in an isolate (a separate thread). `PitchAnalyzer` cuts the sound
into half-overlapping 2048-sample windows and gives one `PitchFrame` every
23 ms, timed by the sound itself. `PitchTracker` runs YIN, MPM or Hybrid
and takes the middle of the last three readings so one bad reading is
never shown. Hybrid blends the two when they agree within 35 cents;
otherwise it drops anything a C harp can't play and prefers whichever
continues the previous note. Cancelling the frame stream switches the
microphone off, and so does sending the app to the background.

**Recorder buffer.** Phones refuse buffers below their own minimum, so it
tries 4096 bytes, then 8192, then the plugin's default. Not yet tried on a
real phone: if the trainer's line arrives in jerks, look here first.

**Bend trainer.** `BendSession` holds all the logic (advice, hold time,
landings) without sound or screen. Advice must be true for 0.3 s before it
is shown; the owner reported flickering text in v0.3. `HarpMap` draws the
harp and is meant to be reused in v1.2, where overblows and overdraws go
in the empty cells next to the plain notes.

**Fixed on the way.** (1) `TestModeScreen.dispose` used `ref`, which
Riverpod 3 forbids there, so it threw and never stopped the microphone.
Never use `ref` in `dispose`; cancel a stream subscription instead. (2)
`SettingsNotifier` saved before updating `state`, so a second quick change
was built on old settings. (3) A lesson-page row overflowed at large text.

**Checks.** 393 tests. All three methods name all 38 pitches of a C harp
(hand-written published frequencies) in three timbres with breath noise,
and follow a 1½ step bend within 25 cents. Screens were rendered and
looked at in light, dark, and on a small phone at the largest text size.
Never tested with a real harmonica or a real phone.

## Fixed in v1.0.1: every bend target was half its real depth
**Root cause:** `bendStepsSemitones` held 0.5/1.0/1.5 — fractions of a
*whole step* — while the engine read them as *semitones*. A half step IS
one semitone, so the values must be 1/2/3. The tests passed because they
worked out their expected pitch from the same wrong numbers.
`test/bend_detection_test.dart` now uses hand-written published note
frequencies, plus a physical rule (a hole's deepest bend stops one
semitone above its other note); 26 of its 27 tests fail on the old data.

**Also fixed:** scoring averaged the whole window, so the slide into a
bend made a correct bend fail — now the best-held half second counts
(`_scoreBend`), in a 5-second window. The dial's range now reaches the
unbent note.

**Old results:** `TestAttempt.scoringVersion` (missing on old records =
1) marks v1.0 bending tests as not counted; nothing is deleted.

**Build notes:** `scripts/setup_toolchain.sh` now pins Flutter 3.47.7;
"latest stable" had moved to 3.50.4, which deprecates the bundled
Material library. If Gradle says a plugin or file "could not be
resolved", look for HTTP 429 (Maven Central rate limit) and simply
re-run every minute or so: each try keeps what it downloaded.

The v1.0 and polish rounds' "345 tests" left out
`settings_notifier_test.dart` by mistake. Run them all with
`flutter test $(ls test/*_test.dart | grep -v widget_smoke)`.

## Built: v0.4 + v1.0 (test mode, adaptive scheduling, bend accuracy)
The owner, after trying the v0.3.1 feedback round, asked to "proceed to
the full v1.0 build" — the manifest's own "next development" entry,
v0.4 and v1.0 together. Built autonomously per CLAUDE.md, making the
design calls below where the build brief left room for judgment, and
recording each one in the manifest's Decisions log.

**Test mode (v0.4).** New `TestAttempt`/`TestNoteResult` Hive models
(`lib/data/models/test_attempt.dart`, typeIds 8/9 — next free after the
existing 1-7) and a `testAttempts` Hive box. Each attempt is a short
(5-note) sequence drawn from a per-node candidate pool
(`lib/data/content/node_test_notes.dart`), shuffled fresh each run so a
retry isn't the identical sequence. Scoring is pure, pre-audio logic
(`lib/services/pitch/test_scoring.dart`'s `scoreTarget`, and
`TestAttempt`'s `accuracy`/`steadiness`/`scorePercent` getters) so it's
unit-testable without any audio/widget harness — same philosophy as the
synthetic-signal pitch tests. A note counts as correct within ±25 cents
(±35 for a bend — bending precisely is harder); accuracy is the hit
rate, steadiness is based on average cents-off among notes that were
*heard at all* (so one missed note doesn't also crater the steadiness
of the notes that were actually played), and the displayed score blends
them 70/30 toward accuracy. `TestModeScreen`
(`lib/features/test_mode/test_mode_screen.dart`) runs the sequence with
the same per-target countdown-plus-live-dial pattern as Practice mode,
then a quick hit/miss flash between notes, then a final score screen.
Reachable from a node's own page once Orientation & Anatomy is
complete (test mode doesn't test Orientation's own content — it has no
notes). Past attempts are listed on the node's page, newest first
(`TestHistoryTile`).

**Which notes each topic tests** was a judgment call, documented in
`node_test_notes.dart`'s own doc comment: ranges matched to what each
lesson actually teaches (e.g. Simple Melodies tests holes 3-6, the range
its named starter tunes use), honestly scoped where listening alone
can't verify the real skill (Tongue-Blocking's test re-uses the
single-note range rather than pretending to check embouchure, since
pucker and tongue-blocking sound identical to a pitch detector;
Positions & Improvisation tests the cross-harp note range, not actual
improvisation).

**Adaptive scheduling (v0.4).** `scheduling_service.dart`'s
`suggestNextPractice` gained an optional `allTestAttempts` parameter
(default empty, so every pre-existing call site and test keeps working
unchanged). Until any test attempt exists anywhere, behaviour is
byte-for-byte the old rule (earliest incomplete unlocked node by tree
order) — a brand-new player's experience doesn't change. Once test
history exists, each unlocked/incomplete node gets a "due score": a
never-tested node scores 100 (maximally due); a tested one scores
`(100 - latest scorePercent) + 2 per day since that attempt`, capped at
100 — so a weak recent score *and* simple staleness both raise priority,
a plain version of spaced repetition. The highest-due node is suggested,
and if its latest attempt has a wrong note, the single weakest one
(not-heard-at-all ranks worse than heard-but-off-pitch) is named in the
message for a concrete nudge. Explained in plain language in the
glossary (`spaced-repetition` entry) and `README.md`.

**Bend-accuracy detection (v1.0).** `PracticeEngine.analyzeBend` (new
method, alongside the existing `analyze`) reuses the same `YinPitchDetector`
instance — no second audio pipeline — but skips `HarpConfig.nearestTone`'s
whole-config search entirely: a bend target is measured directly against
its own known target frequency (the base hole's unbent pitch, lowered by
the intended bend depth in semitones), since the player already knows
which hole they're bending the same way Practice mode already knows
its target. Returns a `BendReading` with its own plain-language coaching
(`plainLanguageBendFeedback` in `feedback_tiers.dart`) worded around
mouth/throat shape rather than breath, since that's what the Bending
lesson actually teaches. The Bending topic's test pool is every standard
bend from the build brief's Section 3 (12 total: holes 1/4/6 draw and
8/9 blow at a half step, hole 2 draw at half+whole, hole 3 draw at
half+whole+1½, hole 10 blow at half+whole).

**New automated tests** (`test/bend_detection_test.dart`,
`test/test_scoring_test.dart`, plus 3 new cases in
`scheduling_service_test.dart`): every one of the 12 standard bend
targets, clean and with background noise (24 tests, mirroring the
existing single-note synthetic-signal tests' tolerances: ±5 cents clean,
±12 noisy), 3 direction sanity checks (unbent reads as "not bent
enough", over-bending reads negative, exactly-on-target reads
encouraging), 9 tests of the scoring rule and `TestAttempt`'s getters,
and 3 tests of the adaptive suggestion rule (weak score outranks
never-tested, staleness outranks a too-recent good score, the weakest
note is named correctly). 345 pure-Dart tests pass in total now, plus
the existing 4 widget tests (unchanged — none of this needed new ones,
since the existing structural assertions didn't touch test mode).

**Verification:** `flutter analyze` clean; full suite passing as above;
`flutter build apk --release` succeeds; signing re-verified against the
same sideload keystore (same SHA-256); launcher activity re-verified.
Version bumped to `1.0.0+4` (first bump since the original `0.3.0+3` —
this is genuinely new scope, matching the versioning rule in CLAUDE.md).

## Polish round: new app icon, a Help screen, and a stale-text pass
The owner, after trying the v1.0 build, asked for three more things:
(1) a more representative app icon, "maybe by downloading license-free
resources"; (2) a detailed in-app Help section; (3) a pass over the
whole codebase to catch stray/stale visible text left over from earlier
versions.

**App icon.** Tried the "download" route first, as asked: searched the
web, then (once that search didn't surface a verifiably-licensed,
harmonica-specific vector) tried fetching from several plausible
sources directly — Wikimedia Commons, OpenClipart, SVG Repo, and a few
GitHub-hosted open icon sets (Lucide, Tabler, Google's Material
Symbols). This cloud session's network policy only allows a short
allowlist of hosts (npm/pypi/GitHub raw content/etc.) — most of those
sites were refused outright by the egress proxy, and the two reachable,
genuinely permissively-licensed icon sets checked directly on GitHub
(Lucide/ISC, Tabler/MIT, both large, both checked by fetching their
file lists) turned out not to have a harmonica-specific icon at all —
only generic music-note/piano glyphs, which wouldn't actually be "more
representative" the way the owner asked for. Rather than ship something
whose license I couldn't verify, or that image-searches turned up with
no clear usage rights, I drew an original icon instead (`assets/icon/`,
generated by `assets/icon/make_icon.py` — a plain Python/Pillow script,
no network, no third-party art): a simple flat-style front view of a
harmonica — brass body, silver comb plates top and bottom, the row of
holes along the top — in the same warm "Brass" tone as the app's own
default color palette. Wired in via the `flutter_launcher_icons`
package (actively maintained, resolved cleanly against current Flutter
stable), which generated both the adaptive icon (foreground + a cream
`#FAF0E3` background layer) and the legacy/round icon for every
density. The foreground artwork is deliberately drawn larger than the
final on-screen result, since Android's adaptive-icon XML adds its own
~16% inset on top of the source image — a first pass sized to just the
safe zone came out too small/timid once both paddings stacked.

**Help screen.** New `lib/features/help/help_screen.dart` +
`lib/data/content/help_content.dart`: 15 collapsible topics (original
content, not reused from elsewhere) covering what each screen/tab does,
the Practice-mode-vs-Test-mode distinction specifically (the two are
easy to conflate since they share the same listening UI), what each
Settings option actually does, why the app asks for the microphone or
notification permission and when, troubleshooting (mic not picking up a
clean note, a video that won't fetch or play), what happens to your
data across an update vs. a full uninstall, and the same privacy
summary as the README/CLAUDE.md but written for the in-app reader.
Reachable from the Home app bar (a new Help icon, 5th alongside
Glossary/Video library/Care guide/Settings) and from a new "Help"
section at the bottom of Settings — the same double-entry-point pattern
already used for the care guide.

**Stale-text pass.** Grepped the whole `lib/` tree for version-number
mentions, forward references ("once X is available"), and placeholder-
style text. Found and fixed: two lesson lines (Clean Single Notes and
Bending, in `skill_nodes_content.dart`) still said "once practice mode
is available" in future tense, even though Practice mode (and now Test
mode) have existed since v0.3/v1.0 — reworded to present tense and,
for Bending, to also mention the new bend test. One Glossary entry
("Test mode") mentioned "(added in v0.4)," an internal version number
that doesn't mean anything to the owner reading it in-app — removed.
Everything else matching those search patterns turned out to be in
`///` doc comments (for future Claude Code sessions, not shown in the
app) or genuinely-current references, so was left alone.

**Verification:** `flutter analyze` clean; the same 345 pure-Dart tests
pass unchanged, plus a new widget test confirming the Help icon opens
the Help screen with its content; `flutter build apk --release`
succeeds; signing re-verified against the same sideload keystore (same
SHA-256); launcher activity re-verified. No version bump — same
`1.0.0+4`, since this is a polish pass on the v1.0 release, not new
scope (matches how the v0.3.1 feedback round reused v0.3's version).
`releases/HarmonicaCoach-v1.0.apk` was replaced in place with this
build.

## Fixed after owner feedback round 3 (nine items, one combined update)
The owner sent nine items after trying v0.3.1 for real: (1) asked whether
Settings' 4 categories were intentional, plus wanted a color palette and
a font-size control; (2) content and bottom sheets hidden behind the
Android edge-to-edge navigation bar, especially inside "What to practise
next"; (3) wanted a short note per saved video, shown in italics, and
asked whether non-YouTube sources could be supported; (4) wanted all
saved videos visible from one screen, like Notes, with edit/delete; (5)
saved notes couldn't be edited or deleted; (6) "Show technical reading
(cents)" in Settings seemed to do nothing; (7) Practice mode's feedback
flickered and didn't stay on screen — suggested a timed listen with a
visible countdown, one combined verdict, and a real-time dial, with
explicit latitude for a different implementation; (8) asked for a
harmonica care guide; (9) asked for `CONTENT_CHECKLIST_DRAFT.md`'s
content verbatim (delivered directly in chat, not a code change).

**(1) Settings design confirmed, palette + font size added.** The 4
categories (harp key, appearance, reminders, show technical reading)
were the intended v0.1–v0.3 design, not a bug — confirmed to the owner.
Added a 6-swatch pastel-ish palette picker (`lib/app/color_palettes.dart`,
a warm "Brass" default plus Lavender/Sky/Mint/Peach/Blush) feeding
`ColorScheme.fromSeed` in `lib/app/theme.dart`, and a font-size slider
(0.85x–1.3x) applied via a `TextScaler.linear` override in
`MaterialApp.builder` (`lib/app/app.dart`). Both save to `AppSettings`
(`colorPaletteId`, `fontScale`) the same `copyWith`-based way as every
other setting, per the standing CLAUDE.md rule.

**(2) Bottom content/sheets hidden behind the nav bar.** Root cause:
Android's edge-to-edge display (enforced on newer API levels) means the
system navigation bar overlaps app content unless a screen explicitly
reserves space for it. The bottom navigation shell already handled its
own inset, but pushed-route screens and bottom sheets didn't. Fixed by
wrapping each affected screen/sheet body in `SafeArea(top: false)`
individually (node detail, settings, notes, video library, care guide,
glossary, timeline, add-note sheet, guided filing, video player) —
deliberately not one blanket app-level `SafeArea`, which would have
double-padded the nav-bar-aware bottom shell.

**(3) Per-video notes + non-YouTube links.** `ContentItem` gained a
`note` field (shown in italics under the video everywhere it's listed)
and an `externalUrl` field alongside the existing `videoId`, with a
constructor assertion that exactly one is set. Guided filing
(`lib/features/content/guided_filing_screen.dart`) now accepts any
http(s) link: a recognised YouTube link still auto-fetches title/
thumbnail via oEmbed as before; anything else is filed as a plain
external link with a manually-typed title (no automatic metadata fetch
possible for an arbitrary site) and opens via `url_launcher` instead of
an embedded player. This keeps the privacy rule intact — the only
network calls remain the YouTube oEmbed fetch and playing a chosen
video/opening a chosen link, both still user-triggered.

**(4) Single "all videos" screen.** Added `allContentItemsProvider`
(flattens every node's video list, newest first) and a new Video
library screen (`lib/features/content/video_library_screen.dart`,
reachable from the Home app bar), mirroring the existing Notes screen.
Both it and each node's own video list now share one
`VideoItemTile` widget with built-in edit-note and delete actions.

**(5) Notes couldn't be edited or deleted.** Added
`ProgressNote.copyWith`, `ProgressRepository.updateNote`/`.deleteNote`,
and matching `NotesNotifier` methods. `add_note_sheet.dart` now accepts
an optional `existingNote` to edit in place; a new `NoteListTile` (used
on both the per-node view and the Notes screen) adds edit/delete actions
with a confirm dialog for delete.

**(6) "Show technical reading" seemed to do nothing.** This setting was
already wired correctly — it toggles whether Practice mode's cents
number is shown. It looked broken for two compounding reasons: the
Settings-toggle bug from the previous round (now fixed) made it easy to
doubt any toggle on that screen, and the old Practice mode's flickering
feedback (see next item) made it hard to even see the cents line before
it changed again. Fixed in the course of fixing (7) — the setting's
effect is now clearly visible on the redesigned, stable Verdict Card.

**(7) Practice mode redesign.** Replaced continuous overwrite-as-you-go
feedback with: a "Start listening" button that begins a 4-second visible
countdown; a live `CentsGauge` (new `CustomPainter`, a semicircular dial
with an "in tune" band and a needle that tracks live cents deviation)
updates continuously during the countdown so the player gets real-time
positional feedback without the text changing; then, once the window
ends, one combined verdict is computed (most-common detected hole/breath
during the window, cents averaged across readings) and shown on a
persistent `_VerdictCard` that stays on screen until the player starts
again. A "Cancel" option aborts early. This was built using the latitude
the owner explicitly gave ("free to give your suggestions") — the timed
countdown and the live dial were both requested; combining a *stable*
verdict with a *live* dial (rather than making the dial itself the only
feedback, or making the verdict live) was the design call made here.

**(8) Harmonica care guide.** Added `lib/data/content/care_guide_content.dart`
(five original sections: construction, holding, cleaning, storing, and
common issues) and a `CareGuideScreen`, reachable from both the Home app
bar and Settings.

**(9) `CONTENT_CHECKLIST_DRAFT.md` content.** Not a code change — the
file's content was pasted verbatim into chat for the owner, since the
file exists in the repo but the owner couldn't locate it on their phone.

**Verification:** `flutter analyze` clean; full pure-Dart suite (310
tests) and widget suite (4 tests, one removed per the `testWidgets`+Hive
rule below) both passing; `flutter build apk --release` succeeds;
signing verified against the same sideload keystore; launcher activity
re-verified. No version bump (`pubspec.yaml` stays `0.3.0+3`) — this is
a feedback/polish round on the same v0.3 release, not new scope.

## Fixed after owner testing: settings toggles did nothing, plus a visual pass
The owner reported (after installing the crash-fixed v0.3 APK) that the
Settings screen opened but none of its toggles had any visible effect,
and asked for general visual polish, and noticed the APK wasn't visible
browsing the repo on GitHub's mobile app.

**Settings bug, root cause:** `SettingsNotifier` mutated the current
`AppSettings` object's fields in place and then did `state = state` to
"notify listeners". Riverpod only notifies watchers when the state
*reference* changes — reassigning the exact same object is a silent
no-op. Every toggle visually did nothing, even though the value was
technically saved to Hive underneath. Fixed by adding `AppSettings.
copyWith(...)` and having every setter in `SettingsNotifier` build a
genuinely new instance via it before saving + assigning `state`.

**A real testing pitfall found and worked around along the way:** while
writing a regression test for this, discovered that `await box.put(...)`
on a Hive native-VM-backed box hangs forever when called from inside a
`testWidgets()` body in this project's test environment — confirmed with
a minimal reproduction using nothing but `Hive.init` + `await box.put()`,
no app or provider involved at all, and confirmed it is unrelated to
`tester.pump()` fake-clock timing (tried `tester.runAsync()` with a real
delay; still hung). This is a Hive_ce + `flutter_test` interaction, not
an app bug, and is unrelated to the separate, already-documented
widget-test-shutdown hang below. **Consequence for future sessions:**
never write a `testWidgets` test that awaits a real Hive box write
(directly or via a notifier) — test that logic with a plain `test()` and
a bare `ProviderContainer()` instead (see `settings_notifier_test.dart`
for the pattern), and keep `testWidgets` tests to UI structure/navigation
assertions that don't require a Hive write to actually resolve.

**Visual pass:** expanded `lib/app/theme.dart` with consistent component
theming (cards, buttons, nav bar, inputs, sheets — rounded corners,
warmer surface colors) instead of bare Material defaults; added a
per-topic icon (`lib/data/content/skill_node_icons.dart`) used on the
skill tree list and the home screen's suggestion card; gave the home
screen a proper header. Nothing behavioural changed.

**APK not visible on GitHub mobile app:** confirmed via the GitHub API —
the `releases/` folder (and everything else built this session) only
existed on branch `ccr-ca9d52a3-qdqb6h`, not on `main`. GitHub's mobile
app (like its web UI) shows the default branch unless you switch
branches, and nothing had been merged to `main` yet — that was the
whole explanation, not a missing/failed upload. **Resolved:** owner
asked for it to be merged; `main` was fast-forwarded to match
`ccr-ca9d52a3-qdqb6h` (a clean fast-forward, `main` was a direct
ancestor, no conflicts). Future sessions: keep developing on your own
working branch as usual; don't assume `main` should be kept in sync
automatically going forward — merge again only if asked.

## Fixed after initial release: app crashed immediately on launch
The owner reported the v0.3 APK installed but closed immediately on
opening, on an Android 16 phone. Root cause: when the Android
`namespace`/`applicationId` was set to `com.harmonicacoach.app` back in
Section 2's project setup, the `MainActivity.kt` source file was never
moved out of its original `flutter create`-generated location/package
(`com.harmonicacoach.harmonica_coach`). The manifest's launcher activity
resolved to `com.harmonicacoach.app.MainActivity`, but the actual
compiled class was `com.harmonicacoach.harmonica_coach.MainActivity` —
so Android couldn't find the class at launch and the app died
immediately, every time, on every device (not Android-16-specific; it
would have failed the same way on any version).

Fixed by moving the file to
`android/app/src/main/kotlin/com/harmonicacoach/app/MainActivity.kt`
and updating its `package` declaration to match. Verified two ways
after rebuilding: `aapt dump badging` shows
`launchable-activity: name='com.harmonicacoach.app.MainActivity'`, and
`dexdump` on the built APK's `classes.dex` confirms a compiled class at
exactly that descriptor (`Lcom/harmonicacoach/app/MainActivity;`).
Rebuilt, re-signed with the same sideload keystore (confirmed same
SHA-256), and replaced `releases/HarmonicaCoach-v0.3.apk` in place —
still version `0.3.0+3`, no version bump, since this fixes a build
defect in the same release rather than shipping new functionality.

**Lesson for later sessions:** whenever `namespace` or `applicationId`
changes in `android/app/build.gradle.kts`, check that every Kotlin/Java
source file's `package` declaration (and folder path) still matches —
Gradle will happily compile a mismatch without any warning, and it only
surfaces as a runtime crash on a real device, never in `flutter
analyze`, `flutter test`, or even a successful `flutter build apk`.
