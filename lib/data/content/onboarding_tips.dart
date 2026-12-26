/// Short first-landing tips shown once per node (see `TipBanner`). Kept
/// separate from the lesson content itself since these are about *using
/// the app*, not about playing the harmonica.
String onboardingTipFor(String nodeId) {
  if (nodeId == 'orientation') {
    return 'First time here? Underlined words link to the Glossary — tap '
        'one any time you hit an unfamiliar term. Nothing here is graded; '
        'read at your own pace.';
  }
  return 'Read the lesson below, then try it on your harmonica. When you feel '
      'ready, tap "Mark complete" to unlock the next topic. There\'s no time '
      'limit, and nothing is graded unless you choose to take the test.';
}
