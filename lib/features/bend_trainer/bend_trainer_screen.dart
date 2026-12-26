import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/harp/c_key_harp.dart';
import '../../data/harp/harp_config.dart';
import '../../services/pitch/pitch_analyzer.dart';
import '../../widgets/harp_map.dart';
import 'bend_session.dart';
import 'widgets/bend_chart.dart';

/// Pick any bend, play, and watch the pitch slide towards it. Keeps
/// listening until stopped or the screen closes; nothing is recorded.
class BendTrainerScreen extends ConsumerStatefulWidget {
  const BendTrainerScreen({super.key, this.initialTarget});

  /// Defaults to 2 draw, ½ step: one of the easiest bends.
  final HarpNote? initialTarget;

  @override
  ConsumerState<BendTrainerScreen> createState() => _BendTrainerScreenState();
}

class _BendTrainerScreenState extends ConsumerState<BendTrainerScreen>
    with SingleTickerProviderStateMixin {
  static final _bends = cKeyHarp.bends;

  late BendSession _session;
  StreamSubscription<List<PitchFrame>>? _subscription;
  bool _starting = false;
  String? _error;

  /// Sound arrives in small bursts. Between them the chart keeps gliding on
  /// the clock, so the line moves smoothly instead of in steps.
  late final Ticker _ticker;
  final _chartNow = ValueNotifier<double>(0);
  Duration _tick = Duration.zero;
  Duration _burstAt = Duration.zero;
  double _burstTime = 0;

  bool get _listening => _subscription != null;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _tick = elapsed;
      final sinceBurst = (elapsed - _burstAt).inMicroseconds / 1e6;
      _chartNow.value = math.max(
        _chartNow.value,
        _burstTime + math.min(sinceBurst, 0.15),
      );
    });
    _aimFor(widget.initialTarget ?? _bends.firstWhere((n) => n.tone.hole == 2));
  }

  @override
  void dispose() {
    // Cancelling also switches the microphone off.
    _subscription?.cancel();
    _ticker.dispose();
    _chartNow.dispose();
    super.dispose();
  }

  void _aimFor(HarpNote target) =>
      _session = BendSession(harp: cKeyHarp, target: target);

  Future<void> _start() async {
    setState(() {
      _starting = true;
      _error = null;
    });
    final service = ref.read(listeningServiceProvider);
    final stream = await service.start(
      ref.read(settingsProvider).pitchAlgorithm,
    );
    if (!mounted) return service.stop();
    if (stream == null) {
      setState(() {
        _starting = false;
        _error =
            'The app needs permission to use the microphone before it can '
            'hear you play.';
      });
      return;
    }

    _tick = _burstAt = Duration.zero;
    _burstTime = _chartNow.value = 0;
    setState(() {
      _starting = false;
      _aimFor(_session.target);
      _subscription = stream.listen(_hear, onDone: _stop);
    });
    _ticker.start();
  }

  void _hear(List<PitchFrame> frames) {
    setState(() => frames.forEach(_session.add));
    _burstTime = frames.last.timeSeconds;
    _burstAt = _tick;
  }

  Future<void> _stop() async {
    final subscription = _subscription;
    if (subscription == null || !mounted) return;
    _ticker.stop();
    setState(() {
      _subscription = null;
      _session.playing = null;
    });
    await subscription.cancel();
  }

  void _step(int by) {
    final next = (_bends.indexOf(_session.target) + by) % _bends.length;
    setState(() => _aimFor(_bends[next]));
  }

  /// A tap on a plain note picks that hole's shallowest bend.
  void _pick(HarpNote note) {
    final steps = note.tone.bendStepsSemitones;
    if (steps.isEmpty) return;
    setState(
      () => _aimFor(note.isBend ? note : HarpNote(note.tone, steps.first)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showCents = ref.watch(settingsProvider).showTechnicalFeedback;
    final text = Theme.of(context).textTheme;
    final target = _session.target;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bend trainer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'How this works',
            onPressed: () => _showHowItWorks(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  target.label,
                  style: text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _step(-1),
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Previous bend',
              ),
              IconButton(
                onPressed: () => _step(1),
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Next bend',
              ),
            ],
          ),
          const SizedBox(height: 8),
          BendChart(session: _session, now: _chartNow),
          const SizedBox(height: 14),
          _Coaching(session: _session, listening: _listening, error: _error),
          if (showCents) ...[
            const SizedBox(height: 4),
            Text(_centsLine(), style: _muted(context)),
          ],
          const SizedBox(height: 16),
          HarpMap(
            harp: cKeyHarp,
            playing: _session.playing,
            target: target,
            onTap: _pick,
          ),
          const SizedBox(height: 12),
          Text(
            'Tap a bend to aim for it. B is blow, D is draw, and '
            '½, 1 and 1½ are how many steps down the bend goes.',
            style: _muted(context),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: _listening
            ? OutlinedButton.icon(
                onPressed: _stop,
                icon: const Icon(Icons.stop),
                label: const Text('Stop listening'),
              )
            : FilledButton.icon(
                onPressed: _starting ? null : _start,
                icon: const Icon(Icons.mic),
                label: const Text('Start listening'),
              ),
      ),
    );
  }

  String _centsLine() {
    final cents = _session.centsFromTarget?.round();
    if (!_listening || cents == null) return 'No reading';
    if (cents == 0) return 'Exactly on the target';
    return '${cents.abs()} cents ${cents > 0 ? 'above' : 'below'} the target';
  }

  void _showHowItWorks(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How this works',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              const Text(
                '1. Pick a bend: tap it on the harp picture, or use the '
                'arrows at the top.\n\n'
                '2. Tap "Start listening" and play the plain note. Your '
                'pitch appears as a line at the top of the chart.\n\n'
                '3. Slide into the bend. The line drops towards the '
                'highlighted band. Too far, and it goes past.\n\n'
                '4. Hold it inside the band for one second to land it.\n\n'
                'The harp picture lights up whichever note you are really '
                'playing. If it lights up a different hole, check you are '
                'covering just one.\n\n'
                'Nothing here is scored, recorded or saved. For a score, '
                'take the test on the Bending lesson page.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

TextStyle? _muted(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

/// The advice on the left, the hold time on the right.
class _Coaching extends StatelessWidget {
  const _Coaching({
    required this.session,
    required this.listening,
    required this.error,
  });

  final BendSession session;
  final bool listening;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final large = theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final error = this.error;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ConstrainedBox(
            // Room for two lines, so the harp below doesn't jump as the
            // advice changes length.
            constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context).scale(56),
            ),
            child: Text(
              error ??
                  (listening
                      ? session.advice
                      : 'Tap "Start listening" and play '
                            '${session.target.holeLabel}.'),
              style: large?.copyWith(
                color: error != null
                    ? theme.colorScheme.error
                    : listening && session.isOnTarget
                    ? LiveColors.of(context).live
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${session.heldSeconds.toStringAsFixed(1)} s', style: large),
            Text(
              session.timesLanded == 0
                  ? 'held'
                  : 'landed ${session.timesLanded}×',
              style: _muted(context),
            ),
          ],
        ),
      ],
    );
  }
}
