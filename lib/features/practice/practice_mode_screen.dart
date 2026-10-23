import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/harp/c_key_harp.dart';
import '../../data/harp/harp_config.dart';
import '../../services/pitch/practice_engine.dart';

/// Practice mode: ungraded, "just try it" (per the build brief).
/// Available any time — there's no lock on this screen — shows a target
/// hole/breath, listens through the microphone, and gives live feedback.
///
/// Microphone access is requested only when the player taps "Start
/// listening" here, never before (see CLAUDE.md's privacy rules and
/// `AudioCaptureService`'s doc comment).
class PracticeModeScreen extends ConsumerStatefulWidget {
  const PracticeModeScreen({super.key});

  @override
  ConsumerState<PracticeModeScreen> createState() => _PracticeModeScreenState();
}

class _PracticeModeScreenState extends ConsumerState<PracticeModeScreen> {
  int _targetIndex = 0;
  bool _listening = false;
  String? _errorMessage;
  PracticeReading? _reading;
  StreamSubscription<List<double>>? _subscription;

  HoleTone get _targetTone => cKeyHarp.tones[_targetIndex];

  @override
  void dispose() {
    _subscription?.cancel();
    if (_listening) {
      ref.read(audioCaptureServiceProvider).stop();
    }
    super.dispose();
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _subscription?.cancel();
      await ref.read(audioCaptureServiceProvider).stop();
      setState(() {
        _listening = false;
        _reading = null;
      });
      return;
    }

    setState(() => _errorMessage = null);
    final stream = await ref.read(audioCaptureServiceProvider).start();
    if (stream == null) {
      setState(() => _errorMessage = 'Microphone permission was not granted — practice mode needs it to listen to you play.');
      return;
    }

    final engine = ref.read(practiceEngineProvider);
    setState(() => _listening = true);
    _subscription = stream.listen((samples) {
      final reading = engine.analyze(samples, 44100, target: _targetTone);
      if (mounted) setState(() => _reading = reading);
    });
  }

  void _changeTarget(int delta) {
    setState(() {
      _targetIndex = (_targetIndex + delta) % cKeyHarp.tones.length;
      if (_targetIndex < 0) _targetIndex += cKeyHarp.tones.length;
      _reading = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final showTechnical = ref.watch(settingsProvider).showTechnicalFeedback;

    return Scaffold(
      appBar: AppBar(title: const Text('Practice mode')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Ungraded — just try it. Pick a note below, play it, and see how close you are.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _listening ? null : () => _changeTarget(-1),
                  icon: const Icon(Icons.chevron_left),
                  iconSize: 32,
                ),
                Text(_targetTone.label, style: Theme.of(context).textTheme.displaySmall),
                IconButton(
                  onPressed: _listening ? null : () => _changeTarget(1),
                  icon: const Icon(Icons.chevron_right),
                  iconSize: 32,
                ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _toggleListening,
              icon: Icon(_listening ? Icons.stop : Icons.mic),
              label: Text(_listening ? 'Stop listening' : 'Start listening'),
            ),
            const SizedBox(height: 24),
            if (_errorMessage != null)
              Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error), textAlign: TextAlign.center),
            if (_listening && _reading == null)
              const Text('Listening... play the note shown above.', textAlign: TextAlign.center),
            if (_reading != null) _ReadingCard(reading: _reading!, targetTone: _targetTone, showTechnical: showTechnical),
          ],
        ),
      ),
    );
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({required this.reading, required this.targetTone, required this.showTechnical});

  final PracticeReading reading;
  final HoleTone targetTone;
  final bool showTechnical;

  @override
  Widget build(BuildContext context) {
    final matchesTarget = reading.detectedTone.hole == targetTone.hole && reading.detectedTone.breath == targetTone.breath;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (!matchesTarget)
              Text(
                "Heard ${reading.detectedTone.label} instead of ${targetTone.label}.",
                style: TextStyle(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
            Text(reading.plainFeedback, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
            if (showTechnical) ...[
              const SizedBox(height: 8),
              Text('${reading.cents.toStringAsFixed(1)} cents', style: Theme.of(context).textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
