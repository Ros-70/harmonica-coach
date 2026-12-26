# Harmonica Coach — v1.0.1

**New in v1.0.1: the Bending test is fixed.** v1.0 asked for only half
the correct bend depth, so good bends were marked wrong. Please check:
- [ ] Take the Bending test. Slide into each bend and hold it for about
  half a second. A bend that sounds right should now be marked correct.
- [ ] The needle should start at the "sharp" side on the plain note and
  move to the middle as you bend.
- [ ] Older Bending tests should say "Not counted" in the history.

Everything below describes the app as a whole.

This is the full build described in the original plan — v0.1 through
v1.0, everything in one app, in one APK:
**`HarmonicaCoach-v1.0.1.apk`**. It installs right over any earlier
version (same signing key), so your existing progress, notes, and videos stay put.

It's an offline-first app for learning 10-hole diatonic harmonica (the
"C-key, 10-hole" kind — the common, beginner kind). Almost everything
works with no internet connection at all; the only two things that touch
the internet are both things *you* choose to do (see "What uses the
internet" below).

## What's in this release

### A guided skill tree (v0.1)
Six topics, in order, each with its own short lesson written in plain
language — what it is, why it matters, how to practise, and common
mistakes:
1. **Orientation & Anatomy** — holding the harmonica, hole numbers, blow
   vs. draw. Start here; it needs no prior knowledge.
2. **Clean Single Notes** — playing exactly one hole at a time.
3. **Simple Melodies** — short tunes using single notes.
4. **Tongue-Blocking** — a second way of shaping your mouth to play.
5. **Bending** — changing a note's pitch without changing holes.
6. **Positions & Improvisation** — playing in a different key than the
   harmonica's own key (most blues harmonica uses this).

Each topic unlocks once you complete the one before it. Tap any unlocked
word underlined in a lesson to open its definition in the **Glossary**
(the book icon, top right of the Home screen) — there's a plain-language
entry for every technical term used anywhere in the app.

### A progress timeline (v0.1)
The **Timeline** tab shows all six topics as a row of stops. Tap any
stop to see when you started it, when you finished it, and how long it
took.

### Practice notes (v0.1)
On any topic's page, tap **Add note** to jot down how a practice session
went, plus a quick 1-5 rating. All your notes together are on the
**Notes** tab, and both there and on a topic's page you can edit or
delete a note afterward.

### A "what to practise next" nudge, and optional reminders (v0.1, smarter since v0.4)
The Home screen always shows a suggestion for what to work on next — you
don't have to turn anything on for that. Once you've taken at least one
test (see Test mode below), the suggestion gets smarter: it leans toward
whichever topic you did worst on recently, or haven't tested in a while,
and names the specific note that needs the most work. Before you've
taken any test, it works exactly as before — just the next topic in
order. If you'd also like a daily reminder notification on top of that,
turn it on in **Settings** and pick a time; Android will ask for
notification permission right then, not before.

### A video library you build yourself (v0.2)
Every topic has a "Videos" section, plus a single **Video library**
screen (Home app bar) listing everything you've filed across every
topic. It starts empty on purpose — **this app never adds a video on
its own.** To add one: open a topic, tap "Add a video", and paste a
link. For a YouTube link, tap "fetch" to pull in its title and
thumbnail; for any other link, you type the title yourself. You can add
a short personal note to any video (shown in italics wherever it's
listed), and edit or delete a filed video any time. YouTube videos play
right inside the app (with an "open in YouTube app" fallback);
non-YouTube links open in your browser or whichever app handles them.

### Practice mode — the app listens to you play (v0.3)
Open the **Practice** tab (the microphone icon), pick a note from the
arrows at the top (e.g. "Hole 4 blow"), and tap **Start listening**.
Play that note on your real harmonica during the 4-second countdown that
appears — while it counts down, a live dial shows in real time how
close you are to the target note. When the countdown ends, the app
gives you one plain-language verdict that stays on screen until you tap
"Start listening" again — e.g. "Right in the pocket!" or "A little
low — relax your mouth slightly." There's a toggle in Settings ("Show
technical reading") if you'd like the precise number (in cents) shown
alongside the plain-language verdict.

Practice mode is **ungraded** — try it as many times as you like, on any
note, any time. Nothing here is scored or saved to history; that's what
Test mode (below) is for.

The app asks for microphone permission the first time you tap "Start
listening" anywhere (Practice or Test mode) — never before, and never
anywhere else.

### Test mode — a short, scored check (new in v1.0, build brief's v0.4)
On a topic's page (any topic except Orientation, once Orientation is
complete), scroll to "Test mode" and tap **Take a test**. You'll be
asked to play 5 notes in a row, each with its own short countdown and
live dial, the same way Practice mode works. At the end you get one
score out of 100 — a blend of how many notes you got right and how
steady they were — and it's saved, so a history of your past attempts
builds up on that topic's page. Unlike Practice mode, test attempts are
kept so you (and the "what to practise next" suggestion above) can see
how you're actually doing over time.

### Bending accuracy (new in v1.0, build brief's Phase 5)
The Bending topic's test now includes every standard bend on this
harmonica (half-step, whole-step, and step-and-a-half bends, wherever
the harmonica allows them) — not just plain notes. It uses the exact
same listening engine as everything else, extended rather than
duplicated: you pick a bendable hole, bend it toward the target depth
shown, and the dial and verdict tell you how close you got, in the same
plain language as Practice mode but worded for bending specifically
(e.g. "Close — bend just a little further").

### Settings: color palette and text size (v0.3.1)
Settings has a palette picker (a warm "Brass" default plus five pastel
options) and a font-size slider, alongside harp key, appearance
(light/dark/system), reminder, and technical-reading settings.

### A harmonica care guide (v0.3.1)
A guide (Home app bar, and linked from Settings) covering how a
harmonica is built, how to hold it, how to clean it, how to store it,
and common issues to watch for.

### A new app icon (polish round)
The launcher icon is now an original drawing of a harmonica (brass
body, silver comb plates, the row of holes), replacing Flutter's
default icon.

### A detailed Help screen (polish round)
A new Help icon (Home app bar, and linked from Settings) with 15
collapsible topics: what each screen does, the difference between
Practice mode and Test mode, what each Settings option does, why the
app asks for permissions and when, troubleshooting tips, what happens
to your data across an update, and a plain-language privacy summary.

## What uses the internet
Exactly two things, both only when you ask for them:
1. Fetching a pasted YouTube video's title/thumbnail (tapping "fetch"
   when adding a video).
2. Playing an embedded YouTube video, or opening a non-YouTube link you
   filed.

Nothing else — no accounts, no analytics, no ads, no background syncing,
and test results/scores never leave your phone either. Everything lives
only on your phone.

## Known limitations (read before you test)
- **Only a C-key harmonica is supported right now.** If your harmonica
  isn't marked "C" or "Key of C", Practice mode and Test mode's feedback
  will be wrong for you (it's all computed around C-key pitches).
- **Test mode can't tell pucker from tongue-blocking.** Both embouchures
  make the same pitch, so the Tongue-Blocking topic's test honestly
  re-uses the single-note range rather than pretending to check your
  technique — it's still a useful check that notes stay clean while
  you're learning the new mouth shape.
- **The Positions & Improvisation topic's test checks single notes in
  the cross-harp range (holes 1-4 draw)**, not full phrasing or
  improvisation — listening alone can't judge musicality, only pitch.
- Practice mode and Test mode both work best in a reasonably quiet room,
  holding the phone within a couple of feet of the harmonica.
- Two holes on a real harmonica — hole 2 draw and hole 3 blow — are
  tuned to the *exact same pitch* (that's a fact about the harmonica
  itself, not a bug). Both modes already know which hole you're asked
  to play, so this doesn't cause wrong feedback.
- Bending reliably takes real practice — don't read a low bend score as
  something being broken; the Bending lesson itself says this can take
  weeks even for players doing everything right.

## What's next (out of scope for this build)
This build completes everything in the original plan (v0.1 through
v1.0). Anything beyond that — full tune/sequence recognition, additional
harp keys, a web-refresh suggestion feature, a graphic tree-style
progress view — is explicitly future work (v2.x), not started here.

---

## How to check this on your phone

You'll need the APK file (`HarmonicaCoach-v1.0.1.apk`) on your phone, with
"install from unknown sources" allowed for whichever app you use to open
it (your file manager, or a cable-transfer tool) — this is normal for an
app installed outside the Play Store. Installing it over the v0.3 APK
keeps your existing progress (same signing key).

Go through this list on your actual device:

- [ ] **Install.** The APK installs without errors, over the old version.
- [ ] **Orientation.** Open the app — you land on Home. Tap the Skill
  tree tab; Orientation & Anatomy is unlocked, the rest are locked.
- [ ] **Lesson + glossary.** Open Orientation & Anatomy. Read the
  lesson. Tap an underlined word — its definition opens.
- [ ] **Complete a topic.** Tap "Mark complete" on Orientation &
  Anatomy. Go back to Skill tree — Clean Single Notes is now unlocked.
- [ ] **Timeline.** Open the Timeline tab. Tap the Orientation stop —
  you should see a start date, a completion date, and a time taken.
- [ ] **Notes.** On any topic, tap "Add note", write something, pick a
  rating, save. Confirm it shows up on that topic's page and the Notes
  tab; then edit it, then delete it.
- [ ] **Reminder.** In Settings, turn on the daily reminder and pick a
  time a couple of minutes from now. Confirm Android asks for
  notification permission, and the notification arrives.
- [ ] **Add a video.** Open any topic, tap "Add a video", paste a real
  YouTube link, tap fetch, confirm the title/thumbnail show up, add a
  short note, save. Confirm it shows on that topic's list and on the
  Video library screen, with your note in italics. Try a non-YouTube
  link too — confirm it asks for a title and opens externally.
- [ ] **Practice mode.** Open the Practice tab. Pick "Hole 4 blow". Tap
  "Start listening" (grant microphone permission when asked), and play
  it on your real harmonica during the countdown. Confirm the dial
  moves live and one verdict appears when the countdown ends.
- [ ] **Test mode — new in this release.** Open Clean Single Notes (it
  should be unlocked once Orientation is complete). Scroll to "Test
  mode" and tap "Take a test". Play the 5 notes it asks for, one at a
  time. Confirm a score appears at the end, and that it's listed in the
  test history on that topic's page afterward.
- [ ] **Bending test — new in this release.** Once Bending is unlocked,
  take its test. Confirm it asks you to *bend* (not just play plain
  notes), and that the dial/verdict respond sensibly as you bend toward
  the target.
- [ ] **Adaptive suggestion — new in this release.** After taking at
  least one test, check the Home screen's "what to practise next" card —
  it should now sometimes mention a specific note from your last test
  ("hole 3 draw needed the most work") rather than only the next topic
  in order.
- [ ] **Theme, palette, and font size.** In Settings, switch theme and
  palette, and move the text-size slider — confirm the app visibly
  changes each time.
- [ ] **Care guide.** Tap the care guide icon on Home and confirm it
  opens and reads sensibly.
- [ ] **New app icon.** Confirm the app's launcher icon (on your home
  screen / app drawer) shows the new harmonica drawing, not Flutter's
  old default icon.
- [ ] **Help screen.** Tap the Help icon on Home (there are now 5 icons
  along the top — confirm they all still fit without crowding or
  getting cut off on your screen, especially if you've turned the text
  size up in Settings). Confirm a few topics expand/collapse and read
  sensibly. Also confirm the same Help screen opens from Settings.
- [ ] **Bottom nav bar overlap.** On a phone with on-screen navigation,
  open "What to practise next" and scroll to the bottom, and open a
  bottom sheet (e.g. adding a note) — confirm nothing is hidden behind
  the system navigation bar.

If anything on this list doesn't work the way it's described, that's
useful to know — note which step, and what happened instead.
