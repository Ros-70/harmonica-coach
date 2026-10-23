# Build log — Harmonica Coach

Read this file first in any new or resumed session. It says where things
stand, right now, in plain language.

## Current version: v0.2 complete (internal checkpoint) — starting v0.3

## Status
v0.1 and v0.2 are both built, tested, and build into a release APK. Per
the build brief, these are internal checkpoints only: the APK is **not**
published until the final v0.3 release.

## Done
- v0.1: skill tree (6 nodes), progress timeline, practice notes,
  scheduling suggestion + optional reminder, glossary, passive
  onboarding, settings. See CHANGELOG.md for detail.
- v0.2: curated content library — paste-a-link ingestion pipeline
  (`lib/services/ingestion_service.dart`), YouTube oEmbed metadata
  fetch, guided filing screen (node/level/harp key + optional vetting
  checklist), per-node video slots with a gap-driven "add a video"
  prompt when empty, embedded playback (`youtube_player_flutter`) with
  an "open in YouTube app" fallback (`url_launcher`). INTERNET
  permission added for exactly these two features.
- `CONTENT_CHECKLIST_DRAFT.md` written at the repo root — **the owner
  should review this.**
- Checks run and passing for both v0.1 and v0.2:
  - `flutter analyze` — no issues.
  - `flutter test` — all tests pass (as of v0.2: 24 unit tests + 4
    widget tests). **Known container quirk, not an app bug:** the
    headless widget-test engine (`flutter_tester`) reliably finishes
    every test but then hangs during its own process shutdown instead
    of exiting. Worked around with `scripts/run_flutter_tests.sh`, which
    watches the test output instead of waiting on the process to exit.
    Use `flutter test test/harp_config_test.dart
    test/scheduling_service_test.dart test/ingestion_service_test.dart`
    for the pure-Dart tests (exits cleanly on its own) and `bash
    scripts/run_flutter_tests.sh test/widget_smoke_test.dart`
    separately for the widget tests — plain `flutter test` on the whole
    suite can appear to hang.
  - `flutter build apk --release` — succeeds; verified signed with the
    sideload keystore both times.
  - Maven Central still occasionally returns `429 Too Many Requests`
    through this container's shared network egress on a build's first
    Gradle attempt (new dependencies trigger a bigger download burst).
    Flutter's own automatic retry has resolved it both times so far — if
    it doesn't, wait ~30-60s and run the build again.

## Next
1. Build v0.3 (Phase 3 — listening engine + practice mode): pure-Dart
   pitch detection (YIN or MPM), frequency → hole/breath/cents mapping
   using the existing `HarpConfig`, plain-language feedback with a
   technical-cents toggle (`AppSettings.showTechnicalFeedback` already
   exists from v0.1), practice mode screen, and the **required**
   synthetic-signal automated tests (all 20 notes, several cent offsets,
   with/without noise).
2. If the listening engine can't be made to pass its tests after a
   genuine effort: do NOT ship a broken v0.3. Fall back to publishing
   `releases/HarmonicaCoach-v0.2.apk` instead, per the build brief's
   fallback plan, and explain the problem clearly in the final message.
3. Release v0.3: copy the APK to `releases/HarmonicaCoach-v0.3.apk`, set
   `pubspec.yaml` version to `0.3.0+3`, write
   `releases/RELEASE_NOTES.md` (incl. "how to check this on your phone"),
   update CHANGELOG/BUILD_LOG/manifest, commit `v0.3: first release`,
   push.

## Open problems
None blocking. See "known container quirk" above — it does not affect
app correctness, only how you run the test suite in this container.
