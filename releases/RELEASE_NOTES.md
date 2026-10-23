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

### Practice mode — the app listens to you play (v0.3)
This is the headline feature. Open the **Practice** tab (the microphone
icon), pick a note from the arrows at the top (e.g. "Hole 4 blow"), tap
**Start listening**, and play that note on your real harmonica. The app
listens through your phone's microphone and tells you, in plain
language, how close you were — e.g. "Right in the pocket!" or "A little
low — relax your mouth slightly." There's a toggle in Settings
("Show technical reading") if you'd like the precise number (in cents)
alongside the plain-language feedback.

Practice mode is **ungraded** — just try it, as many times as you like,
on any note, any time. Nothing here is scored or saved to a history yet
(that's planned for the next development, v0.4).

The app asks for microphone permission the first time you tap "Start
listening" in Practice mode — never before, and never anywhere else.

## What uses the internet
Exactly two things, both only when you ask for them:
1. Fetching a pasted video's title/thumbnail (tapping "fetch" when
   adding a video).
2. Playing an embedded video.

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
  microphone permission when asked). **Play hole 4 blow on your real
  harmonica.** You should see live feedback within a second or two.
  Then try:
  - Playing it cleanly — you should see something like "Right in the
    pocket!"
  - Playing a different hole on purpose — the app should say which
    hole it actually heard.
  - Playing very softly, or staying silent — it should just keep
    listening quietly, not report a false note.
  - Turning on "Show technical reading" in Settings and checking the
    cents number appears alongside the plain-language feedback.
  - Trying a few different holes/breaths across the full range (low
    end, like hole 1, and high end, like hole 10).
- [ ] **Theme.** In Settings, switch between light, dark, and "match
  system" — confirm the whole app actually changes.

If anything on this list doesn't work the way it's described, that's
useful to know — note which step, and what happened instead.
