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
