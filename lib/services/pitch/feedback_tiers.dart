/// Turns a cents deviation into the plain-language feedback the build
/// brief asks for by default ("a little low — relax your mouth
/// slightly"), with the exact number available separately for the
/// technical-reading toggle (see `AppSettings.showTechnicalFeedback`).
///
/// Tiers are intentionally coarse — a beginner needs "you're close" or
/// "you're off, in this direction", not a precise number to chase.
String plainLanguageFeedback(double cents) {
  final magnitude = cents.abs();
  final isFlat = cents < 0; // too low in pitch
  final isSharp = cents > 0; // too high in pitch

  if (magnitude <= 10) return 'Right in the pocket!';

  if (magnitude <= 30) {
    return isFlat
        ? 'A little low — relax your mouth slightly.'
        : 'A little high — ease off slightly.';
  }

  if (magnitude <= 60) {
    return isFlat
        ? "Noticeably low — relax your embouchure a bit more, or ease up on the air."
        : 'Noticeably high — tighten your embouchure a touch, or add a little more air.';
  }

  if (isSharp || isFlat) {
    return "That's quite far off — check you're on the hole and breath direction you meant to play.";
  }
  return 'Right in the pocket!'; // unreachable in practice, kept for exhaustiveness
}

/// Turns a *bend* attempt's cents deviation from its target (see
/// `PracticeEngine.analyzeBend`) into coaching language — v1.0. Written
/// separately from [plainLanguageFeedback] because the mechanics are
/// different: an unbent note is about breath/embouchure, but a bend is
/// about mouth-and-throat shape (see the Bending lesson in
/// `skill_nodes_content.dart`), so the wording shouldn't mix the two.
String plainLanguageBendFeedback(double cents) {
  final magnitude = cents.abs();
  final notBentEnough = cents > 0; // sharp of the bend target = under-bent

  if (magnitude <= 15) return 'Right on target for that bend!';

  if (magnitude <= 40) {
    return notBentEnough
        ? 'Close — bend just a little further.'
        : 'A touch too far — ease back slightly.';
  }

  return notBentEnough
      ? "Still a fair way from the target bend — keep changing your mouth and throat shape, not your air pressure."
      : 'Bent further than the target — ease back toward the starting note.';
}
