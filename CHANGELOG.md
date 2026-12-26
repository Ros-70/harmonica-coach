# Changelog

All notable changes to Harmonica Coach, in plain language.

## v0.1 (internal checkpoint — no APK published)
- Skill tree with 6 nodes (Orientation & Anatomy, Clean Single Notes,
  Simple Melodies, Tongue-Blocking, Bending, Positions & Improvisation),
  each with an original plain-language lesson (what it is, why it
  matters, how to practise, common mistakes).
- Progress timeline: a horizontal roadmap, one stop per node, showing
  date started/completed and time taken when tapped.
- Progress notes: freeform text plus a 1-5 self-rating, logged per node
  and viewable all together.
- Scheduling: an always-on "what to practise next" suggestion on the
  home screen, plus an optional daily reminder notification (off by
  default; asks for notification permission only when turned on).
- Glossary: a plain-language entry for every technical term used in a
  lesson, with the first mention of each term in a lesson tap-able.
- Passive onboarding: a small, dismissible tip banner the first time you
  land on each node — never a blocking pop-up.
- Settings: harp key (C only for now), theme (light/dark/system),
  reminder time, and a "show technical feedback" toggle (used from v0.3
  onward).
- All data stored on-device only (Hive); no accounts, no network use yet.

## v0.2 (internal checkpoint — no APK published)
- Curated content library: paste a YouTube link, fetch its title/
  channel/thumbnail (via YouTube's public oEmbed endpoint, no API key,
  only when you tap "fetch"), file it against a skill node + level +
  harp key.
- Beginner vetting checklist shown while filing (optional, never blocks
  saving) — draft wording also saved to `CONTENT_CHECKLIST_DRAFT.md` for
  review.
- Each node shows its filed videos as a list, or an "add a video for
  this" prompt when there are none yet — never a blank page.
- Embedded playback via `youtube_player_flutter`, with an "open in
  YouTube app" fallback.
- Added the INTERNET permission for exactly these two features; nothing
  else in the app uses the network.
- No video URLs are shipped — every video in the library is one a real
  person pasted in on their own device.

## v0.3 (first release) — `releases/HarmonicaCoach-v0.3.apk`
- **Practice mode:** pick a note, play it on a real harmonica, and get
  live plain-language feedback (e.g. "Right in the pocket!" or "A little
  low — relax your mouth slightly"), with an optional technical cents
  reading. Ungraded — just try it, available any time.
- A pure-Dart YIN pitch detector, written and tested for this app (no
  third-party pitch-detection package), with a noise gate so silence/
  background noise is never reported as a note, and a narrowed search
  range to guard against octave errors.
- Maps the detected pitch to the nearest harmonica hole/breath using the
  existing harp config, plus the deviation in cents.
- RECORD_AUDIO permission requested only the first time Practice mode's
  "Start listening" is tapped — audio is analysed in memory and never
  saved or sent anywhere.
- 280+ automated synthetic-signal tests: all 20 notes, offsets of ±10,
  ±25 and ±45 cents (plus exactly on pitch), with and without added
  background noise — the proof this cloud build environment can give
  without a real microphone.
- See `releases/RELEASE_NOTES.md` for the full "how to check this on
  your phone" list.

## v0.3.1 (owner feedback round) — same release APK
- **Fixed:** the app crashed immediately on launch on a real device (a
  package-name mismatch from the earlier project setup).
- **Fixed:** Settings toggles had no visible effect (a Riverpod state
  bug — see `BUILD_LOG.md`).
- **Fixed:** content near the bottom of the screen, and bottom sheets,
  could be hidden behind Android's edge-to-edge navigation bar.
- Settings: a color palette picker (a warm "Brass" plus five pastel
  options) and a text-size slider.
- Notes can now be edited and deleted, not just added — on a node's
  page and on the all-notes screen.
- Videos can have a short personal note, shown in italics wherever
  they're listed; videos can also now be filed from non-YouTube links
  (no automatic title fetch for those — you type one yourself — and
  playback opens the link externally instead of embedding).
- A new Video library screen (Home app bar) lists every filed video
  across all nodes in one place, with edit/delete, mirroring the Notes
  screen.
- Practice mode redesigned: instead of continuously overwriting text
  (which read as flickering), it now listens for a short, counted-down
  window with a live dial showing how close you are, then gives one
  stable plain-language verdict that stays on screen until you try
  again.
- A new Harmonica care guide (construction, holding, cleaning,
  storage, common issues) — Home app bar and Settings.

## v1.0 (v0.4 + v1.0, built together) — `releases/HarmonicaCoach-v1.0.apk`
- **Test mode:** a short, scored sequence of 5 target notes per topic
  (Orientation excluded — it has no notes of its own), unlocked once
  Orientation & Anatomy is complete. Each attempt gets a score out of
  100 and is saved, building a history on that topic's page.
- **Adaptive "what to practise next":** once you've taken at least one
  test anywhere, the home screen's suggestion starts weighing which
  topic scored weakest recently, or hasn't been tested in a while, and
  names the specific note that needs the most work. Before your first
  test, it works exactly as before (just the next topic in order).
- **Bending accuracy:** the Bending topic's test now covers every
  standard bend on this harmonica (half, whole, and step-and-a-half, on
  every hole that has one), using the same listening engine as
  everything else — extended, not duplicated — with its own
  bending-specific plain-language coaching.
- New automated tests covering every bend target (clean and with
  background noise), the test-mode scoring rule, and the adaptive
  suggestion rule — 345 pure-Dart tests in total now.
- See `releases/RELEASE_NOTES.md` for the full "how to check this on
  your phone" list.

## v1.0 (polish round) — same release APK
- **New app icon:** an original, hand-drawn harmonica (brass body,
  silver comb plates, the row of holes) replacing Flutter's default
  icon — see `BUILD_LOG.md` for why it's original artwork rather than a
  downloaded image.
- **New Help screen** (Home app bar, and linked from Settings): detailed,
  plain-language answers covering every screen, the Practice-vs-Test
  mode distinction, what each Setting does, permissions, troubleshooting,
  and privacy.
- A pass over every lesson/screen's text to catch anything left over
  from before a feature existed (two lesson lines still said "once
  practice mode is available" even though it's been built since v0.3;
  a glossary entry mentioned an internal version number).

## v1.0.1 (bending fix) — `releases/HarmonicaCoach-v1.0.1.apk`
- **Fixed: the Bending test aimed at half the real bend depth.** For
  example, a "half step" on hole 2 draw lowers the pitch by 100 cents
  (100 cents = one semitone), but v1.0 aimed for 50, so correct bends
  were marked wrong. All 12 bend targets are corrected.
- **Fixed: sliding into a bend counted against you.** The test now gives
  you 5 seconds and scores the half second you held best.
- The dial covers the whole distance from the plain note to the bend.
- Bending tests taken in v1.0 stay in your history, marked "Not
  counted", and no longer affect "what to practise next".
- Lesson and Help wording corrected: Practice mode does not measure
  bends (the Bending test does), and the lesson now lists which holes
  bend and how far.

## v1.1 — `releases/HarmonicaCoach-v1.1.apk`
- **Levels:** Beginner (today's app), Intermediate and Advanced. Nothing
  is locked by level.
- **Live bend trainer** (Intermediate and up): your pitch drawn as a line
  sliding to the target, a picture of the harp that lights up what you
  play, and a count of bends held for a full second.
- **New listening engine:** about 43 readings a second instead of 11, with
  a choice of three methods (YIN, MPM, Hybrid) at the Advanced level.
  Practice mode and tests use it too.
- **New look** in light and dark, with the Barlow typeface (free licence,
  included in the app), and simpler navigation with a More screen.
- **Fixed:** the microphone stayed on if you left a test part-way through;
  two quick settings changes could lose the first; part of the lesson page
  ran off small screens with large text.

## v1.1.1 — `releases/HarmonicaCoach-v1.1.1.apk`
- **Fixed:** starting to listen stopped any music playing in another app,
  and a later sound, such as a message ping, froze the bend trainer until
  you tapped Stop. The app now keeps listening whatever else is playing,
  so it can also listen to a recording played on the same phone.

## v1.2 — `releases/HarmonicaCoach-v1.2.apk`
- **"Hear it"** in the bend trainer plays the target: the plain note, then
  the bend. The app ignores its own sound while it plays.
- **Overblows and overdraws** in the bend trainer (Advanced): seven new
  targets that jump up instead of sliding down.
- **Free play** (Advanced): play anything and see it named, including
  bends, double stops, chords, octaves and splits, with the tongue block
  that an octave needs, and a list of what you just played.
- Chords are recognised on the phone by Basic Pitch, Spotify's free
  listening model, combined with what a harp can physically play.
- Five new Glossary entries, and Help for all of the above.
