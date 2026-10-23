/// The beginner vetting checklist: a short set of yes/no questions a true
/// beginner can actually answer about a video *without already knowing
/// harmonica* — the whole point (see the build brief and the manifest's
/// decisions log: a beginner can't judge whether a video is technically
/// correct, but they can notice whether it's beginner-friendly in form).
///
/// This wording is a **draft** — also saved to `CONTENT_CHECKLIST_DRAFT.md`
/// at the repo root for the owner to review and edit. Answers are stored
/// per video but never block saving; they're a prompt to think it over,
/// not a gate.
class VettingQuestion {
  const VettingQuestion({required this.id, required this.question});

  final String id;
  final String question;
}

const List<VettingQuestion> vettingChecklist = [
  VettingQuestion(
    id: 'says-hole-numbers',
    question: 'Does the teacher say which hole number they are playing (not just "this note")?',
  ),
  VettingQuestion(
    id: 'says-blow-or-draw',
    question: 'Does the teacher say "blow" or "draw" for each note, rather than just playing and moving on?',
  ),
  VettingQuestion(
    id: 'slow-enough-to-follow',
    question: "Could you actually follow along at the speed it's taught, or is it too fast to copy?",
  ),
  VettingQuestion(
    id: 'camera-shows-mouth-or-hands',
    question: "Can you actually see what the teacher's mouth or hands are doing, not just hear them play?",
  ),
  VettingQuestion(
    id: 'no-unexplained-jargon',
    question: 'Does the video avoid unexplained jargon, or explain any technical term before using it?',
  ),
  VettingQuestion(
    id: 'matches-10-hole-diatonic',
    question: 'Is this clearly about a standard 10-hole diatonic harmonica, not chromatic or a different style?',
  ),
];
