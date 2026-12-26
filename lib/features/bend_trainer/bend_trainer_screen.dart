import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/harp/c_key_harp.dart';
import '../../data/harp/harp_config.dart';
import '../../data/models/app_settings.dart';
import '../../services/listening_service.dart';
import '../../services/pitch/pitch_analyzer.dart';
import '../../services/reed_sound.dart';
import '../../services/sound_player.dart';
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
  /// Fixed while the screen is open; the level can't change from here.
  late final bool _advanced =
      ref.read(settingsProvider).level >= PlayerLevel.advanced;

  late final List<HarpNote> _targets = [
    ...cKeyHarp.bends,
    if (_advanced) ...cKeyHarp.overbends,
  ];

  late BendSession _session;
  late final SoundPlayer _player = ref.read(soundPlayerProvider);
  StreamSubscription<List<PitchFrame>>? _subscription;
  bool _starting = false;

  /// Set while "Hear it" is playing. The microphone hears the phone too, so
  /// until it ends nothing it picks up counts.
  Timer? _demonstration;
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
    _aimFor(
      widget.initialTarget ?? _targets.firstWhere((n) => n.tone.hole == 2),
    );
  }

  @override
  void dispose() {
    // Cancelling also switches the microphone off.
    _subscription?.cancel();
    if (_demonstration != null) _player.stop();
    _demonstration?.cancel();
    _ticker.dispose();
    _chartNow.dispose();
    super.dispose();
  }

  void _aimFor(HarpNote target) => _session = BendSession(
    harp: cKeyHarp,
    target: target,
    includeOverbends: _advanced,
  );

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
        _error = microphoneRefused;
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
    final muted = _demonstration != null;
    setState(() {
      for (final frame in frames) {
        _session.add(
          muted
              ? PitchFrame(timeSeconds: frame.timeSeconds, frequencyHz: null)
              : frame,
        );
      }
    });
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
    final next = (_targets.indexOf(_session.target) + by) % _targets.length;
    setState(() => _aimFor(_targets[next]));
  }

  /// A tap on a plain note picks the first target on that hole and breath.
  void _pick(HarpNote note) {
    for (final target in _targets) {
      if (note.isPlain
          ? target.tone.hole == note.tone.hole &&
                target.tone.breath == note.tone.breath
          : target == note) {
        return setState(() => _aimFor(target));
      }
    }
  }

  Future<void> _hearIt() async {
    // A little longer than the sound, for its echo and the phone's delay.
    final done = Timer(
      demonstrationLength + const Duration(milliseconds: 600),
      () => setState(() => _demonstration = null),
    );
    setState(() {
      _demonstration = done;
      _error = null;
    });
    try {
      await _player.play(demonstrationWav(_session.target));
    } on Exception {
      done.cancel();
      if (!mounted) return;
      setState(() {
        _demonstration = null;
        _error = "This phone couldn't play the sound.";
      });
    }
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
          _Coaching(
            session: _session,
            listening: _listening,
            message:
                _error ??
                (_demonstration != null
                    ? 'This is ${target.label}: the plain note, then the '
                          '${target.isOverbend ? 'jump up' : 'slide down'}.'
                    : null),
            isError: _error != null,
          ),
          if (showCents) ...[
            const SizedBox(height: 4),
            Text(_centsLine(), style: _muted(context)),
          ],
          const SizedBox(height: 16),
          HarpMap(
            harp: cKeyHarp,
            playing: {?_session.playing},
            showOverbends: _advanced,
            target: target,
            onTap: _pick,
          ),
          const SizedBox(height: 12),
          Text(
            'Tap a bend to aim for it. B is blow, D is draw, and '
            '½, 1 and 1½ are how many steps down the bend goes.'
            '${_advanced ? ' OB is overblow and OD is overdraw.' : ''}',
            style: _muted(context),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            OutlinedButton.icon(
              onPressed: _demonstration == null ? _hearIt : null,
              icon: const Icon(Icons.volume_up_outlined),
              label: const Text('Hear it'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _listening
                  ? OutlinedButton.icon(
                      onPressed: _stop,
                      icon: const Icon(Icons.stop),
                      label: const FittedBox(child: Text('Stop listening')),
                    )
                  : FilledButton.icon(
                      onPressed: _starting ? null : _start,
                      icon: const Icon(Icons.mic),
                      label: const FittedBox(child: Text('Start listening')),
                    ),
            ),
          ],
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

  static const _overbendHelp =
      'Overblows (OB) and overdraws (OD) go the other way: the pitch jumps up '
      'instead of sliding down. They are the hardest notes on the harp, and '
      'on many harps they only work once the reeds have been adjusted by '
      'someone who knows how. If one never sounds, it may be the harp, not '
      'you.\n\n';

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
              Text(
                '1. Pick a bend: tap it on the harp picture, or use the '
                'arrows at the top.\n\n'
                '2. Tap "Hear it" to know what you are aiming for. It is a '
                'computer-made sound: the plain note, then the bend.\n\n'
                '3. Tap "Start listening" and play the plain note. Your '
                'pitch appears as a line at the top of the chart.\n\n'
                '4. Slide into the bend. The line drops towards the '
                'highlighted band. Too far, and it goes past.\n\n'
                '5. Hold it inside the band for one second to land it.\n\n'
                'The harp picture lights up whichever note you are really '
                'playing. If it lights up a different hole, check you are '
                'covering just one.\n\n'
                '${_advanced ? _overbendHelp : ''}'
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
    required this.message,
    required this.isError,
  });

  final BendSession session;
  final bool listening;

  /// Shown in place of the advice.
  final String? message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final large = theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w600,
    );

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
              message ??
                  (listening
                      ? session.advice
                      : 'Tap "Start listening" and play '
                            '${session.target.holeLabel}.'),
              style: large?.copyWith(
                color: isError
                    ? theme.colorScheme.error
                    : message == null && listening && session.isOnTarget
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
