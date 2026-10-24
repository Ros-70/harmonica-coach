# Build log — Harmonica Coach

Read this file first in any new or resumed session. It says where things
stand, right now, in plain language.

## Current version: v0.3 released — this development is done

## Status
v0.1 through v0.3 are built, tested, and released as one APK:
`releases/HarmonicaCoach-v0.3.apk`. This matches the build brief's scope
exactly — v0.1/v0.2 were internal checkpoints only, v0.3 is the one
published release. **The next development is v0.4 + v1.0** (see "Next",
below) — do not start it unless asked; this file exists so that session
can pick up cleanly when it does.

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

## Checks (all passing)
- `flutter analyze` — no issues.
- `flutter test` — all tests pass: 310 pure-Dart tests (harp
  frequency/cents math, scheduling rule, YouTube link parsing, and —
  the big one — 280+ synthetic-signal pitch-detection tests covering
  all 20 notes × required cents offsets × with/without noise) + 4
  widget tests.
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

## Next (the *next* development — do not start without being asked)
1. v0.4 — Phase 4: scored test mode (short sequences of target notes
   per node, scored on accuracy + steadiness, results stored) and
   adaptive scheduling (the "what to practise next" rule — currently
   `lib/services/scheduling_service.dart`'s `suggestNextPractice` —
   starts weighting individual note scores, not just node order).
   Explain the scheduling rule in plain language in the README once
   built.
2. v1.0 — Phase 5: bend-accuracy detection, extending the *same*
   `PracticeEngine`/`YinPitchDetector` (no second audio system) —
   `HoleTone.bendStepsSemitones` already carries the bend-depth data
   needed for this, unused until now. Extend the synthetic tests to
   cover every bend target.
3. Both should keep using the same Hive storage approach; `ContentItem`,
   `SkillNodeProgress` and `ProgressNote` schemas are stable and don't
   need to change for v0.4/v1.0 — add new models/boxes alongside them
   (e.g. a `TestAttempt` box) rather than reworking what's there.

## Open problems
None blocking. The two things worth remembering (see "Checks" above and
the next two sections): the widget-test shutdown hang is a container
quirk, not a code bug; and Hive box writes hang forever if awaited
inside a `testWidgets` body in this environment (also not an app bug —
see below).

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
