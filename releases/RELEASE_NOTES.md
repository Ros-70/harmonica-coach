# Harmonica Coach — v0.3 (first release)

This is the first real release of Harmonica Coach — everything built so
far (v0.1 through v0.3), in one app, in one APK:
**`HarmonicaCoach-v0.3.apk`**.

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
**Notes** tab.

### A "what to practise next" nudge, and optional reminders (v0.1)
The Home screen always shows a suggestion for what to work on next — you
don't have to turn anything on for that. If you'd also like a daily
reminder notification, turn it on in **Settings** (the gear icon on
Home) and pick a time; Android will ask for notification permission
right then, not before.

### A video library you build yourself (v0.2)
Every topic has a "Videos" section. It starts empty on purpose — **this
app never adds a video on its own.** To add one: open a topic, tap "Add
a video", paste a YouTube link, and tap "fetch" to pull in its title and
thumbnail. You'll be asked which topic, what level, and walked through a
short checklist of questions worth asking yourself about the video
(answering is optional — it's there to help you judge, not to block you).
Videos play right inside the app; if a video won't play embedded, there's
a button to open it in the YouTube app instead.

### Practice mode — the app listens to you play (v0.3, redesigned since)
This is the headline feature. Open the **Practice** tab (the microphone
icon), pick a note from the arrows at the top (e.g. "Hole 4 blow"), and
tap **Start listening**. Play that note on your real harmonica during
the 4-second countdown that appears — while it counts down, a live dial
shows in real time how close you are to the target note. When the
countdown ends, the app gives you one plain-language verdict that stays
on screen until you tap "Start listening" again — e.g. "Right in the
pocket!" or "A little low — relax your mouth slightly." There's a toggle
in Settings ("Show technical reading") if you'd like the precise number
(in cents) shown alongside the plain-language verdict.

Practice mode is **ungraded** — just try it, as many times as you like,
on any note, any time. Nothing here is scored or saved to a history yet
(that's planned for the next development, v0.4).

The app asks for microphone permission the first time you tap "Start
listening" in Practice mode — never before, and never anywhere else.

### Settings: color palette and text size (owner feedback round)
Settings now has a palette picker (a warm "Brass" default plus five
pastel options) and a font-size slider, in addition to the original
harp key, appearance (light/dark/system), reminder, and technical-reading
settings.

### Notes and videos can now be edited and deleted (owner feedback round)
On any topic's page, and on the all-Notes and all-Videos screens, tap a
note or video to edit or delete it — this didn't used to be possible.

### A note on each video, and non-YouTube links (owner feedback round)
When you file a video, you can add a short personal note (shown in
italics wherever that video is listed). Filing also now accepts links
from outside YouTube — paste any link; if it's not a YouTube link you
type the title yourself (no automatic fetch is possible for an
unrecognised site), and it opens in your browser or the relevant app
instead of playing embedded.

### All your videos in one place (owner feedback round)
The Home screen's app bar now has a "Video library" icon, listing every
video you've filed across every topic in one screen — like the Notes
tab already did for notes.

### A harmonica care guide (owner feedback round)
A new guide (Home app bar, and also linked from Settings) covering how a
harmonica is built, how to hold it, how to clean it, how to store it, and
common issues to watch for.

## What uses the internet
Exactly two things, both only when you ask for them:
1. Fetching a pasted YouTube video's title/thumbnail (tapping "fetch"
   when adding a video).
2. Playing an embedded YouTube video, or opening a non-YouTube link you
   filed.

Nothing else — no accounts, no analytics, no ads, no background syncing.
Everything else lives only on your phone.

## Known limitations (read before you test)
- **Only a C-key harmonica is supported right now.** If your harmonica
  isn't marked "C" or "Key of C", Practice mode's feedback will be
  wrong for you (it's all computed around C-key pitches).
- **Only single, unbent notes are measured in Practice mode.** Bending
  accuracy is planned for a later release (v1.0) — bending itself is
  still taught as a topic/lesson now, just not yet measured by ear.
- Practice mode works best in a reasonably quiet room, holding the phone
  within a couple of feet of the harmonica.
- Two holes on a real harmonica — hole 2 draw and hole 3 blow — are
  tuned to the *exact same pitch* (that's a fact about the harmonica
  itself, not a bug). Practice mode already knows which hole you asked
  to practise, so this doesn't cause wrong feedback in Practice mode.
- Test mode (a scored version of practice, with history) is **not** in
  this release — see "what's next" below.

## What's next (not in this release)
- v0.4: a scored **test mode**, and a smarter "what to practise next"
  suggestion that also looks at your actual note-by-note scores.
- v1.0: bend-accuracy measurement, extending Practice mode to the
  Bending topic.

---

## How to check this on your phone

You'll need the APK file (`HarmonicaCoach-v0.3.apk`) on your phone, with
"install from unknown sources" allowed for whichever app you use to open
it (your file manager, or a cable-transfer tool) — this is normal for an
app installed outside the Play Store.

Go through this list on your actual device (the Pixel 4a emulator or the
OnePlus 12):

- [ ] **Install.** The APK installs without errors.
- [ ] **Orientation.** Open the app — you land on Home. Tap the Skill
  tree tab; Orientation & Anatomy is unlocked, the rest are locked.
- [ ] **Lesson + glossary.** Open Orientation & Anatomy. Read the
  lesson. Tap an underlined word — its definition opens.
- [ ] **Complete a topic.** Tap "Mark complete" on Orientation &
  Anatomy. Go back to Skill tree — Clean Single Notes is now unlocked.
- [ ] **Timeline.** Open the Timeline tab. Tap the Orientation stop —
  you should see a start date, a completion date, and a time taken.
- [ ] **Notes.** On any topic, tap "Add note", write something, pick a
  rating, save. Check it shows up both on that topic's page and on the
  overall Notes tab.
- [ ] **Reminder.** In Settings, turn on the daily reminder and pick a
  time a couple of minutes from now. Confirm Android asks for
  notification permission, and that the notification actually arrives.
  Turn it back off afterward if you don't want it yet.
- [ ] **Add a video.** Open any topic, tap "Add a video", paste a real
  YouTube link, tap fetch, confirm the title/thumbnail show up, pick a
  topic/level, save. Confirm it now shows on that topic's Videos list.
- [ ] **Play a video.** Tap the video you just added — it should play
  embedded in the app. Try the "open in YouTube app" button too.
- [ ] **Practice mode — the big one.** Open the Practice tab. Pick
  "Hole 4 blow" with the arrows. Tap "Start listening" (grant
  microphone permission when asked), and **play hole 4 blow on your
  real harmonica during the countdown.** You should see the dial move in
  real time, then one verdict appear once the countdown ends. Then try:
  - Playing it cleanly — you should see something like "Right in the
    pocket!"
  - Playing a different hole on purpose — the verdict should say which
    hole it actually heard.
  - Playing very softly, or staying silent during the countdown — it
    should not report a false note.
  - Turning on "Show technical reading" in Settings and checking the
    cents number appears alongside the plain-language verdict.
  - Trying a few different holes/breaths across the full range (low
    end, like hole 1, and high end, like hole 10).
- [ ] **Theme and palette.** In Settings, switch between light, dark,
  and "match system" — confirm the whole app changes. Then tap a
  different palette swatch and confirm the app's accent color changes.
- [ ] **Font size.** In Settings, move the text-size slider and confirm
  text throughout the app gets visibly larger/smaller.
- [ ] **Edit/delete a note.** On any topic or the Notes tab, tap an
  existing note, edit its text, save, and confirm it updated. Then
  delete a note and confirm it's gone.
- [ ] **Video note + non-YouTube link.** File a video with a short note
  — confirm the note shows in italics under it. Then try filing a
  non-YouTube link (any ordinary webpage URL) — confirm it asks you to
  type a title and opens externally when tapped, rather than embedding.
- [ ] **Video library.** Tap the Video library icon on Home — confirm
  it lists every video you've filed, across topics, and that edit/delete
  work there too.
- [ ] **Care guide.** Tap the care guide icon on Home (or the link in
  Settings) and confirm it opens and reads sensibly.
- [ ] **Bottom nav bar overlap.** On a phone with on-screen (gesture or
  button) navigation, open "What to practise next" and scroll to the
  bottom — confirm nothing is hidden behind the system navigation bar.
  Check a bottom sheet (e.g. adding a note) the same way.

If anything on this list doesn't work the way it's described, that's
useful to know — note which step, and what happened instead.
