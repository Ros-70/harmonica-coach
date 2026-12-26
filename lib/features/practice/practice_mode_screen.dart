import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/harp/c_key_harp.dart';
import '../../data/harp/harp_config.dart';
import '../../services/pitch/feedback_tiers.dart';
import '../../services/pitch/pitch_analyzer.dart';
import '../../services/pitch/practice_engine.dart';
import 'widgets/cents_gauge.dart';

/// How long one listening attempt lasts. Chosen as a middle ground: long
/// enough to catch a sustained note past the first, often-unstable
/// instant of breath, short enough not to feel tedious waiting for a
/// verdict.
const _listenDurationSeconds = 4;

enum _Phase { idle, listening, done }

/// Practice mode: ungraded, "just try it" (per the build brief).
/// Available any time — there's no lock on this screen — shows a target
/// hole/breath, listens through the microphone for a short, timed
/// window with a live dial, then gives one stable plain-language verdict
/// once the window ends (rather than continuously overwriting text,
/// which read as flickering and was hard to follow).
///
/// Microphone access is requested only when the player taps "Start
/// listening" here, never before (see CLAUDE.md's privacy rules and
/// `ListeningService`'s doc comment).
class PracticeModeScreen extends ConsumerStatefulWidget {
  const PracticeModeScreen({super.key});

  @override
  ConsumerState<PracticeModeScreen> createState() => _PracticeModeScreenState();
}

class _PracticeModeScreenState extends ConsumerState<PracticeModeScreen> {
  int _targetIndex = 0;
  _Phase _phase = _Phase.idle;
  int _secondsRemaining = _listenDurationSeconds;
  double? _liveCents; // drives the gauge continuously while listening
  final List<PracticeReading> _collected = [];
  PracticeReading? _finalReading;
  String? _finalMessage; // used instead of _finalReading when nothing was heard
  String? _errorMessage;

  StreamSubscription<List<PitchFrame>>? _audioSubscription;
  Timer? _countdownTimer;

  HoleTone get _targetTone => cKeyHarp.tones[_targetIndex];

  @override
  void dispose() {
    _audioSubscription?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _changeTarget(int delta) {
    setState(() {
      _targetIndex = (_targetIndex + delta) % cKeyHarp.tones.length;
      if (_targetIndex < 0) _targetIndex += cKeyHarp.tones.length;
      _phase = _Phase.idle;
      _liveCents = null;
      _finalReading = null;
      _finalMessage = null;
    });
  }

  Future<void> _startListening() async {
    setState(() {
      _errorMessage = null;
      _collected.clear();
      _finalReading = null;
      _finalMessage = null;
      _liveCents = null;
    });

    final listening = ref.read(listeningServiceProvider);
    final stream = await listening.start(
      ref.read(settingsProvider).pitchAlgorithm,
    );
    if (!mounted) return listening.stop();
    if (stream == null) {
      setState(
        () => _errorMessage = 'Microphone permission was not granted — practice mode needs it to listen to you play.',
      );
      return;
    }

    final engine = ref.read(practiceEngineProvider);
    setState(() {
      _phase = _Phase.listening;
      _secondsRemaining = _listenDurationSeconds;
    });

    _audioSubscription = stream.listen((frames) {
      for (final frame in frames) {
        final hz = frame.frequencyHz;
        final reading = hz == null
            ? null
            : engine.readingFor(hz, target: _targetTone);
        if (reading != null) _collected.add(reading);
        _liveCents = reading?.cents;
      }
      setState(() {});
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _secondsRemaining--);
      if (_secondsRemaining <= 0) {
        timer.cancel();
        _finishListening();
      }
    });
  }

  Future<void> _finishListening() async {
    await _audioSubscription?.cancel();
    if (!mounted) return;

    if (_collected.isEmpty) {
      setState(() {
        _phase = _Phase.done;
        _liveCents = null;
        _finalMessage = "Didn't hear a clear note — try again a little louder, or closer to the mic.";
      });
      return;
    }

    // Use whichever hole/breath was heard most often during the window
    // (ignoring brief mis-detections), then average the cents reading
    // across just those matching moments for a steadier final number
    // than any single instant.
    final counts = <String, int>{};
    for (final r in _collected) {
      final key = '${r.detectedTone.hole}-${r.detectedTone.breath.name}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final modeKey = counts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    final matching = _collected
        .where(
          (r) =>
              '${r.detectedTone.hole}-${r.detectedTone.breath.name}' == modeKey,
        )
        .toList();
    final averageCents =
        matching.map((r) => r.cents).reduce((a, b) => a + b) / matching.length;

    final finalReading = PracticeReading(
      detectedTone: matching.first.detectedTone,
      cents: averageCents,
      plainFeedback: plainLanguageFeedback(averageCents),
    );

    setState(() {
      _phase = _Phase.done;
      _liveCents = averageCents;
      _finalReading = finalReading;
    });
  }

  Future<void> _cancelListening() async {
    _countdownTimer?.cancel();
    await _audioSubscription?.cancel();
    if (!mounted) return;
    setState(() {
      _phase = _Phase.idle;
      _liveCents = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final showTechnical = ref.watch(settingsProvider).showTechnicalFeedback;
    final canChangeTarget = _phase != _Phase.listening;

    return Scaffold(
      appBar: AppBar(title: const Text('Practice mode')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                'Ungraded — just try it. Pick a note below, then listen for a few seconds while you play it.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: canChangeTarget ? () => _changeTarget(-1) : null,
                    icon: const Icon(Icons.chevron_left),
                    iconSize: 32,
                  ),
                  Text(
                    _targetTone.label,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  IconButton(
                    onPressed: canChangeTarget ? () => _changeTarget(1) : null,
                    icon: const Icon(Icons.chevron_right),
                    iconSize: 32,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CentsGauge(cents: _liveCents),
              const SizedBox(height: 16),
              if (_phase == _Phase.listening)
                Text(
                  'Listening... $_secondsRemaining',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                )
              else
                FilledButton.icon(
                  onPressed: _startListening,
                  icon: const Icon(Icons.mic),
                  label: Text(
                    _phase == _Phase.done ? 'Try again' : 'Start listening',
                  ),
                ),
              if (_phase == _Phase.listening) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _cancelListening,
                  child: const Text('Cancel'),
                ),
              ],
              const SizedBox(height: 20),
              if (_errorMessage != null)
                Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              if (_phase == _Phase.done)
                _VerdictCard(
                  reading: _finalReading,
                  message: _finalMessage,
                  targetTone: _targetTone,
                  showTechnical: showTechnical,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The one stable verdict shown after a listening window ends — stays
/// on screen until the player starts another attempt, rather than being
/// overwritten every fraction of a second.
class _VerdictCard extends StatelessWidget {
  const _VerdictCard({
    required this.reading,
    required this.message,
    required this.targetTone,
    required this.showTechnical,
  });

  final PracticeReading? reading;
  final String? message;
  final HoleTone targetTone;
  final bool showTechnical;

  @override
  Widget build(BuildContext context) {
    if (reading == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(message ?? '', textAlign: TextAlign.center),
        ),
      );
    }

    final matchesTarget =
        reading!.detectedTone.hole == targetTone.hole &&
        reading!.detectedTone.breath == targetTone.breath;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (!matchesTarget)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  "Mostly heard ${reading!.detectedTone.label} instead of ${targetTone.label}.",
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            Text(
              reading!.plainFeedback,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (showTechnical) ...[
              const SizedBox(height: 8),
              Text(
                '${reading!.cents.toStringAsFixed(1)} cents (averaged)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
