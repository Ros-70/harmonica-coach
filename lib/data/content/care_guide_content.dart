/// One section of the harmonica care guide: a heading and a plain-
/// language body. Original content written for this app, covering the
/// instrument itself (construction, holding, cleaning, storage, common
/// issues) rather than how to play it — that's the skill tree's job.
class CareGuideSection {
  const CareGuideSection({required this.title, required this.body});

  final String title;
  final String body;
}

const List<CareGuideSection> careGuideSections = [
  CareGuideSection(
    title: 'What a harmonica is made of',
    body:
        'A 10-hole diatonic harmonica has three main parts. The comb is '
        "the body running the length of the harmonica — it's drilled with "
        'the 10 air channels and might be plastic, wood, or metal, '
        "depending on the model. Inside, two thin brass reed plates (one "
        "for blow, one for draw) are screwed or bolted to the comb; each "
        "plate holds 10 reeds — small metal strips that vibrate when air "
        "passes over them, which is what actually makes the sound. Metal "
        "cover plates on the top and bottom protect the reed plates and "
        "give you something comfortable to hold and cup your hands "
        "around.",
  ),
  CareGuideSection(
    title: 'How to hold it',
    body:
        'Hold the harmonica between your thumb and the side of your '
        'index finger on one hand, with the numbers printed on the top '
        'cover plate facing up where you can read them and hole 1 to '
        'your left. Many players cup their other hand around the back '
        "to shape the tone, but that's optional while you're starting "
        "out — a simple, relaxed one-handed or two-handed grip that lets "
        "you read the numbers is all you need.",
  ),
  CareGuideSection(
    title: 'Cleaning after playing',
    body:
        'Playing a harmonica blows warm, moist breath across the reeds '
        'every time, so a little moisture inside is normal — the main '
        "care routine is just managing it. After playing, tap the "
        'harmonica gently against your palm (comb facing down) to shake '
        'out any excess moisture, then let it air-dry somewhere open for '
        'a few minutes before putting it away. Avoid rinsing a wooden- or '
        'metal-combed harmonica under water — plastic-combed models can '
        "tolerate an occasional light rinse with plain water (no soap, "
        "no hot water), but check what your specific model's maker "
        "recommends first. Never put a harmonica in a dishwasher or "
        "submerge it for a soak.",
  ),
  CareGuideSection(
    title: 'Storing it',
    body:
        'Store the harmonica in its case, somewhere dry and at a steady '
        'room temperature — not a hot car, a damp bathroom, or anywhere '
        'with big temperature swings, since that encourages condensation '
        'inside and can affect the wood or metal over time. If you play '
        'daily, let it fully air-dry (comb down, somewhere open) before '
        'closing it in its case, rather than sealing in any leftover '
        'moisture.',
  ),
  CareGuideSection(
    title: 'Common issues and what they usually mean',
    body:
        "A note that won't sound, or sounds weak and buzzy, is often "
        "just moisture sitting on that reed — tap the harmonica out and "
        "try again after it airs out. A note that sounds permanently "
        "sour, stuck, or rattly even once dry can mean a reed has "
        "shifted or gathered debris; this usually needs a technician or "
        "the manufacturer, not a DIY fix, since reeds are precisely "
        "tuned and easy to damage further by prodding at them. If a "
        "harmonica has gone completely silent on one whole side (all "
        "blow or all draw notes), check first that you're covering the "
        "right holes with a clean embouchure before assuming the "
        "instrument itself is at fault.",
  ),
];
