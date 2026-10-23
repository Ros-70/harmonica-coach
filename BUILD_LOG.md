# Build log — Harmonica Coach

Read this file first in any new or resumed session. It says where things
stand, right now, in plain language.

## Current version: starting v0.1

## Status
Toolchain bootstrap and project scaffolding are being set up now. No app
code yet.

## Done
- Read the build brief and manifest.
- Confirmed this build container can reach GitHub, Google's Android SDK
  download servers, Maven, and pub.dev (needed to build the app). It
  cannot reach YouTube from inside this container — that's fine, because
  the video-fetching feature runs on the phone later, not here.
- Confirmed the GitHub repo is **private**, so the plan is to commit a
  dedicated sideload signing keystore (see Section 2 of the build brief).
- Wrote `scripts/setup_toolchain.sh` (installs Flutter + Android SDK,
  safe to re-run) and started it running.

## Next
1. Confirm toolchain install finished cleanly (`flutter doctor`).
2. `flutter create` the project in the repo root, wire up signing, write
   `.gitignore`, pick the architecture (Riverpod, feature folders).
3. Build v0.1 (skill tree, timeline, notes, scheduling) — no audio yet.
4. Checkpoint, then v0.2 (content library), checkpoint, then v0.3
   (listening engine + practice mode), then release.

## Open problems
None yet.
