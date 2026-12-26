import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/content/node_test_notes.dart';
import '../../data/content/skill_nodes_content.dart';
import '../../data/models/test_attempt.dart';
import '../../services/pitch/test_scoring.dart';
import '../practice/widgets/cents_gauge.dart';

/// Shorter than Practice mode's 4-second window — a test runs through
/// several targets in one sitting, so each one is kept brisk.
const _listenSecondsPerTarget = 3;

/// A bend needs time to slide down from the plain note and then settle.
const _listenSecondsPerBend = 5;

enum _TestPhase { intro, listening, betweenTargets, finished }

/// Test mode (v0.4): a short, **scored** sequence of target notes for one
/// skill node, unlike Practice mode's ungraded single-note attempts.
/// Every completed attempt is saved (see `TestAttempt`) so the node's
/// test history and the adaptive "what to practise next" suggestion
/// (`scheduling_service.dart`) both have real data to work from.
///
/// Reachable only once Orientation & Anatomy is completed, and only for
/// nodes with content worth testing (see `node_test_notes.dart`) — the
/// node-detail screen is responsible for that gating before pushing
/// this screen.
class TestModeScreen extends ConsumerStatefulWidget {
  const TestModeScreen({super.key, required this.nodeId});

  final String nodeId;

  @override
  ConsumerState<TestModeScreen> createState() => _TestModeScreenState();
}

class _TestModeScreenState extends ConsumerState<TestModeScreen> {
  _TestPhase _phase = _TestPhase.intro;
  List<TestTarget> _sequence = [];
  int _currentIndex = 0;
  int _secondsRemaining = _listenSecondsPerTarget;
  double? _liveCents;
  TestNoteResult? _lastResult;
  final List<TestNoteResult> _results = [];
  TestAttempt? _finishedAttempt;
  String? _errorMessage;
  bool _cancelled = false;

  StreamSubscription<List<double>>? _audioSubscription;
  Timer? _countdownTimer;

  @override
  void dispose() {
    _audioSubscription?.cancel();
    _countdownTimer?.cancel();
    if (_phase == _TestPhase.listening) {
      ref.read(audioCaptureServiceProvider).stop();
    }
    super.dispose();
  }

  List<TestTarget> _pickSequence() {
    final pool = [...nodeTestTargets[widget.nodeId]!]..shuffle();
    return pool.take(testSequenceLength).toList();
  }

  Future<void> _startTest() async {
    setState(() {
      _errorMessage = null;
      _results.clear();
      _sequence = _pickSequence();
      _currentIndex = 0;
      _cancelled = false;
    });
    await _runSequence();
  }

  Future<void> _runSequence() async {
    for (var i = 0; i < _sequence.length; i++) {
      if (_cancelled || !mounted) return;
      setState(() {
        _currentIndex = i;
        _phase = _TestPhase.listening;
        _liveCents = null;
        _secondsRemaining = _sequence[i].isBend
            ? _listenSecondsPerBend
            : _listenSecondsPerTarget;
      });

      final result = await _listenForTarget(_sequence[i]);
      if (_cancelled || !mounted) return;

      _results.add(result);
      setState(() {
        _lastResult = result;
        _phase = _TestPhase.betweenTargets;
      });
      await Future.delayed(const Duration(milliseconds: 1300));
      if (_cancelled || !mounted) return;
    }

    final attempt = await ref
        .read(testAttemptsProvider.notifier)
        .addAttempt(nodeId: widget.nodeId, results: _results);
    if (!mounted) return;
    setState(() {
      _phase = _TestPhase.finished;
      _finishedAttempt = attempt;
    });
  }

  /// Listens for one target's window, scoring it with the same pure
  /// logic Practice mode's live gauge is driven by, plus
  /// `test_scoring.dart`'s pass/fail rule.
  Future<TestNoteResult> _listenForTarget(TestTarget target) async {
    final stream = await ref.read(audioCaptureServiceProvider).start();
    if (stream == null) {
      _cancelled = true;
      setState(() {
        _phase = _TestPhase.intro;
        _errorMessage =
            'Microphone permission was not granted — test mode needs it to listen to you play.';
      });
      return TestNoteResult(
        hole: target.tone.hole,
        breath: target.tone.breath.name,
        bendSemitones: target.bendSemitones,
        heard: false,
        cents: 0,
        correct: false,
      );
    }

    final engine = ref.read(practiceEngineProvider);
    final centsSamples = <double>[];
    final holeMatches = <bool>[];

    _audioSubscription = stream.listen((samples) {
      if (target.isBend) {
        final reading = engine.analyzeBend(
          samples,
          44100,
          baseTone: target.tone,
          bendSemitones: target.bendSemitones,
        );
        if (reading != null) {
          centsSamples.add(reading.cents);
          if (mounted) setState(() => _liveCents = reading.cents);
        }
      } else {
        final reading = engine.analyze(samples, 44100, target: target.tone);
        if (reading != null) {
          centsSamples.add(reading.cents);
          holeMatches.add(
            reading.detectedTone.hole == target.tone.hole &&
                reading.detectedTone.breath == target.tone.breath,
          );
          if (mounted) setState(() => _liveCents = reading.cents);
        }
      }
    });

    await _countdown();

    await _audioSubscription?.cancel();
    await ref.read(audioCaptureServiceProvider).stop();

    return scoreTarget(
      target,
      centsSamples: centsSamples,
      holeMatches: holeMatches,
    );
  }

  /// Ticks [_secondsRemaining] down once a second, resolving when it hits
  /// zero or the test is cancelled (checked once per tick, so a tap on
  /// "Cancel" takes effect within a second).
  Future<void> _countdown() {
    final completer = Completer<void>();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _cancelled) {
        timer.cancel();
        if (!completer.isCompleted) completer.complete();
        return;
      }
      setState(() => _secondsRemaining--);
      if (_secondsRemaining <= 0) {
        timer.cancel();
        if (!completer.isCompleted) completer.complete();
      }
    });
    return completer.future;
  }

  Future<void> _cancelTest() async {
    _cancelled = true;
    _countdownTimer?.cancel();
    await _audioSubscription?.cancel();
    await ref.read(audioCaptureServiceProvider).stop();
    if (!mounted) return;
    setState(() => _phase = _TestPhase.intro);
  }

  @override
  Widget build(BuildContext context) {
    final def = skillNodeById(widget.nodeId);
    final showTechnical = ref.watch(settingsProvider).showTechnicalFeedback;

    return Scaffold(
      appBar: AppBar(title: Text('Test: ${def.title}')),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _body(context, def.title, showTechnical),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, String nodeTitle, bool showTechnical) {
    switch (_phase) {
      case _TestPhase.intro:
        return _IntroView(
          nodeTitle: nodeTitle,
          poolSize: nodeTestTargets[widget.nodeId]!.length,
          errorMessage: _errorMessage,
          onStart: _startTest,
        );
      case _TestPhase.listening:
        return _ListeningView(
          target: _sequence[_currentIndex],
          index: _currentIndex,
          total: _sequence.length,
          secondsRemaining: _secondsRemaining,
          liveCents: _liveCents,
          onCancel: _cancelTest,
        );
      case _TestPhase.betweenTargets:
        return _BetweenTargetsView(
          target: _sequence[_currentIndex],
          result: _lastResult!,
          index: _currentIndex,
          total: _sequence.length,
        );
      case _TestPhase.finished:
        return _FinishedView(
          attempt: _finishedAttempt!,
          showTechnical: showTechnical,
          onDone: () => Navigator.of(context).pop(),
          onRetry: _startTest,
        );
    }
  }
}

class _IntroView extends StatelessWidget {
  const _IntroView({
    required this.nodeTitle,
    required this.poolSize,
    required this.errorMessage,
    required this.onStart,
  });

  final String nodeTitle;
  final int poolSize;
  final String? errorMessage;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final count = poolSize < testSequenceLength ? poolSize : testSequenceLength;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'A short test for "$nodeTitle"',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              "You'll be asked to play $count notes, one at a time, a few "
              'seconds each. Unlike Practice mode, this one is scored and '
              'saved, so you can see your progress on this topic over time.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
              ),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start test'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListeningView extends StatelessWidget {
  const _ListeningView({
    required this.target,
    required this.index,
    required this.total,
    required this.secondsRemaining,
    required this.liveCents,
    required this.onCancel,
  });

  final TestTarget target;
  final int index;
  final int total;
  final int secondsRemaining;
  final double? liveCents;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Note ${index + 1} of $total',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Text(
            target.label,
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (target.isBend)
            CentsGauge(
              cents: liveCents,
              // Wide enough that the needle moves from the unbent note.
              maxCents: target.bendSemitones * 100 + 50,
              inTuneCents: bendToleranceCents,
            )
          else
            CentsGauge(cents: liveCents),
          const SizedBox(height: 16),
          Text(
            'Listening... $secondsRemaining',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onCancel,
            child: const Text('Cancel test'),
          ),
        ],
      ),
    );
  }
}

class _BetweenTargetsView extends StatelessWidget {
  const _BetweenTargetsView({
    required this.target,
    required this.result,
    required this.index,
    required this.total,
  });

  final TestTarget target;
  final TestNoteResult result;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final String message;
    if (!result.heard) {
      message = "Didn't hear a clear note that time.";
    } else if (result.correct) {
      message = 'Nice — that one hit!';
    } else {
      message = 'Missed that one — on to the next.';
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            result.correct ? Icons.check_circle : Icons.cancel,
            color: result.correct ? colors.primary : colors.error,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            'Note ${index + 1} of $total',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Text(target.label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _FinishedView extends StatelessWidget {
  const _FinishedView({
    required this.attempt,
    required this.showTechnical,
    required this.onDone,
    required this.onRetry,
  });

  final TestAttempt attempt;
  final bool showTechnical;
  final VoidCallback onDone;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final correctCount = attempt.results.where((r) => r.correct).length;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Test complete',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              '${attempt.scorePercent}',
              style: Theme.of(context).textTheme.displayLarge,
            ),
            Text(
              'out of 100 — a blend of hitting the right notes and how '
              'steady they were',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Text('$correctCount of ${attempt.results.length} notes correct'),
            if (showTechnical) ...[
              const SizedBox(height: 4),
              Text(
                'Accuracy ${(attempt.accuracy * 100).round()}% · '
                'Steadiness ${(attempt.steadiness * 100).round()}%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton(onPressed: onDone, child: const Text('Done')),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
