# Build log — Harmonica Coach

Read this file first in any new or resumed session. It says where things
stand, right now, in plain language.

## Current version: v0.1 complete (internal checkpoint) — starting v0.2

## Status
v0.1 (skill tree, timeline, notes, scheduling — no audio yet) is built,
tested, and builds into a release APK. Per the build brief, this is an
internal checkpoint only: the APK is **not** published for v0.1/v0.2, only
for the final v0.3 release.

## Done
- Toolchain: Flutter 3.47.7 (stable) and Android SDK 36 installed via
  `scripts/setup_toolchain.sh`. `flutter`, `dart`, `adb`, `sdkmanager` are
  symlinked onto `/usr/local/bin` so they work in any shell without
  re-sourcing a profile (plain `.bashrc` exports aren't picked up by this
  container's non-interactive shells).
- Flutter project created in the repo root. `applicationId`/namespace
  `com.harmonicacoach.app`, `minSdk 26`, Riverpod + Hive (`hive_ce`,
  since plain `hive` hasn't been updated since 2022) architecture,
  feature folders under `lib/features/`.
- Dedicated sideload signing keystore committed (repo is private):
  `android/app/sideload-keystore.jks` + `android/key.properties`. Every
  future release build must keep using this same key.
- v0.1 built: 6-node skill tree with original lessons, progress
  timeline, practice notes with self-rating, "what to practise next"
  suggestion + optional daily reminder, glossary with first-mention
  links, passive onboarding tips, settings (harp key/theme/reminders/
  technical-feedback toggle).
- Checks run and passing:
  - `flutter analyze` — no issues.
  - `flutter test` — all 13 tests pass (11 unit tests for the harp
    frequency/cents math and the scheduling rule; 2 widget tests for the
    home and skill-tree screens). **Known container quirk:** the
    headless widget-test engine (`flutter_tester`) reliably finishes
    every test but then hangs during its own process shutdown instead of
    exiting — confirmed harmless (killing it afterwards produces a
    zombie process, not one still doing work). Worked around with
    `scripts/run_flutter_tests.sh`, which watches the test output instead
    of waiting on the process to exit. Future sessions: use that script
    (or just `flutter test test/harp_config_test.dart
    test/scheduling_service_test.dart` directly, which exits cleanly, and
    `bash scripts/run_flutter_tests.sh test/widget_smoke_test.dart`
    separately for the widget tests) rather than plain
    `flutter test` on the whole suite, which can appear to hang.
  - `flutter build apk --release` — succeeds; verified the output is
    signed with our sideload keystore (not the debug key).
- Other things fixed along the way, worth knowing for later sessions:
  - Maven Central occasionally returns `429 Too Many Requests` through
    this container's shared network egress during a Gradle build. Fixed
    by setting `org.gradle.workers.max=2` and `org.gradle.parallel=false`
    in `android/gradle.properties` (fewer simultaneous downloads); retry
    after a short wait if it still happens.
  - `flutter_local_notifications` needs core library desugaring enabled
    (`isCoreLibraryDesugaringEnabled = true` + the `desugar_jdk_libs`
    dependency) — already wired into `android/app/build.gradle.kts`.

## Next
1. Build v0.2 (Phase 2 — curated content library): ingestion pipeline
   (paste → check → file), YouTube oEmbed fetch, guided filing, beginner
   vetting checklist (+ `CONTENT_CHECKLIST_DRAFT.md`), empty slots per
   node, starter set = the existing text lessons (no video URLs).
2. Checkpoint v0.2 (same checks as v0.1).
3. Build v0.3 (Phase 3 — listening engine + practice mode), including
   the required synthetic-signal automated tests.
4. Release v0.3: APK to `releases/HarmonicaCoach-v0.3.apk`, release
   notes, final manifest/changelog update.

## Open problems
None blocking. See "known container quirk" above for the one thing worth
remembering, but it does not affect app correctness.
