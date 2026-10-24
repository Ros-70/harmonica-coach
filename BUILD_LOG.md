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
- `flutter test` — all tests pass: 306 pure-Dart tests (harp
  frequency/cents math, scheduling rule, YouTube link parsing, and —
  the big one — 280+ synthetic-signal pitch-detection tests covering
  all 20 notes × required cents offsets × with/without noise) + 5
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
