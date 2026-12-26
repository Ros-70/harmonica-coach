#!/usr/bin/env bash
# Idempotent toolchain bootstrap for Harmonica Coach.
#
# Installs a pinned Flutter version and the Android command-line tools into
# the current user's home directory, then points Flutter at the Android SDK.
# Safe to re-run: every step checks whether its target already exists.
#
# Usage: bash scripts/setup_toolchain.sh
set -euo pipefail

FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter}"
ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
# Pinned so a fresh machine builds the same app; raise it deliberately.
FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.7}"
CMDLINE_TOOLS_VERSION="11076708" # commandlinetools-linux-${ver}_latest.zip
CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip"

log() { echo "[setup_toolchain] $*"; }

# ---------------------------------------------------------------------------
# 1. Flutter
# ---------------------------------------------------------------------------
if [ -x "$FLUTTER_HOME/bin/flutter" ]; then
  log "Flutter already present at $FLUTTER_HOME — skipping clone."
else
  log "Cloning Flutter $FLUTTER_VERSION (shallow) into $FLUTTER_HOME ..."
  git clone -b "$FLUTTER_VERSION" --depth 1 https://github.com/flutter/flutter.git "$FLUTTER_HOME"
fi

export PATH="$FLUTTER_HOME/bin:$PATH"

log "Running flutter precache --android ..."
flutter precache --android

# ---------------------------------------------------------------------------
# 2. Android command-line tools
# ---------------------------------------------------------------------------
SDKMANAGER="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"

if [ -x "$SDKMANAGER" ]; then
  log "Android command-line tools already present — skipping download."
else
  log "Downloading Android command-line tools ..."
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  TMP_ZIP="$(mktemp -d)/cmdline-tools.zip"
  curl -fSL "$CMDLINE_TOOLS_URL" -o "$TMP_ZIP"
  unzip -q "$TMP_ZIP" -d "$ANDROID_HOME/cmdline-tools"
  # The zip extracts to cmdline-tools/cmdline-tools; sdkmanager expects .../cmdline-tools/latest/...
  mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
  rm -rf "$(dirname "$TMP_ZIP")"
fi

export ANDROID_HOME
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

# Work out which platform/build-tools the current Flutter stable wants.
# Flutter prints this in `flutter doctor -v` / gradle output; we pin to a
# recent, known-good pair and let sdkmanager fetch exactly that.
PLATFORM_VERSION="${PLATFORM_VERSION:-36}"
BUILD_TOOLS_VERSION="${BUILD_TOOLS_VERSION:-36.0.0}"

log "Accepting Android SDK licences ..."
yes | "$SDKMANAGER" --licenses --sdk_root="$ANDROID_HOME" >/dev/null 2>&1 || true

log "Installing platform-tools, platform;android-$PLATFORM_VERSION, build-tools;$BUILD_TOOLS_VERSION ..."
"$SDKMANAGER" --sdk_root="$ANDROID_HOME" \
  "platform-tools" \
  "platforms;android-$PLATFORM_VERSION" \
  "build-tools;$BUILD_TOOLS_VERSION"

log "Re-accepting licences (in case new components added new licence IDs) ..."
yes | "$SDKMANAGER" --licenses --sdk_root="$ANDROID_HOME" >/dev/null 2>&1 || true

# ---------------------------------------------------------------------------
# 3. Point Flutter at this SDK and report status
# ---------------------------------------------------------------------------
flutter config --android-sdk "$ANDROID_HOME"

log "Toolchain setup complete."
log "Add this to your shell profile to use it in new shells:"
log "  export FLUTTER_HOME=\"$FLUTTER_HOME\""
log "  export ANDROID_HOME=\"$ANDROID_HOME\""
log "  export ANDROID_SDK_ROOT=\"$ANDROID_HOME\""
log "  export PATH=\"\$FLUTTER_HOME/bin:\$ANDROID_HOME/cmdline-tools/latest/bin:\$ANDROID_HOME/platform-tools:\$PATH\""

flutter doctor -v
