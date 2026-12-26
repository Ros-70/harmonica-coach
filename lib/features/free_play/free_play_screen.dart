import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/harp/c_key_harp.dart';
import '../../services/listening_service.dart';
import '../../services/pitch/pitch_analyzer.dart';
import '../../widgets/harp_map.dart';
import '../../widgets/listening_method_picker.dart';
import 'free_play_session.dart';

/// Play anything and see it named: single notes, bends, overblows, double
/// stops, chords and octaves. Nothing is recorded or saved.
class FreePlayScreen extends ConsumerStatefulWidget {
  const FreePlayScreen({super.key});

  @override
  ConsumerState<FreePlayScreen> createState() => _FreePlayScreenState();
}

class _FreePlayScreenState extends ConsumerState<FreePlayScreen> {
  FreePlaySession _session = FreePlaySession(cKeyHarp);
  StreamSubscription<List<PitchFrame>>? _subscription;
  bool _starting = false;
  String? _error;
  bool _canHearChords = true;

  @override
  void dispose() {
    // Cancelling also switches the microphone off.
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _starting = true;
      _error = null;
    });
    final session = FreePlaySession(cKeyHarp);
    final service = ref.read(listeningServiceProvider);
    final stream = await service.start(
      ref.read(settingsProvider).pitchAlgorithm,
      onChord: (reading) {
        if (mounted) setState(() => session.addChord(reading));
      },
    );
    if (!mounted) return service.stop();
    setState(() {
      _starting = false;
      if (stream == null) {
        _error = microphoneRefused;
        return;
      }
      _session = session;
      _canHearChords = service.canHearChords;
      _subscription = stream.listen(
        (frames) => setState(() => session.addFrames(frames)),
        onDone: _stop,
      );
    });
  }

  Future<void> _stop() async {
    final subscription = _subscription;
    if (subscription == null || !mounted) return;
    setState(() {
      _subscription = null;
      _session.current = null;
    });
    await subscription.cancel();
  }

  Future<void> _changeMethod() async {
    unawaited(_stop());
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: ListeningMethodPicker(
            onPicked: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final listening = _subscription != null;
    final current = _session.current;
    final error = _error;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Free play'),
        actions: [
          TextButton(
            onPressed: _changeMethod,
            child: Text(
              listeningMethodName(ref.watch(settingsProvider).pitchAlgorithm),
              semanticsLabel: 'Change listening method',
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          ConstrainedBox(
            // A fixed space, so the harp doesn't jump as the words change.
            constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context).scale(108),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  current != null ? 'You are playing' : 'Play anything',
                  style: muted,
                ),
                Text(
                  error ??
                      current?.title ??
                      (listening ? 'Listening…' : 'and see it named here'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: error != null
                        ? theme.colorScheme.error
                        : current != null
                        ? LiveColors.of(context).live
                        : null,
                  ),
                ),
                if (current != null)
                  Text(current.technique, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
          if (!_canHearChords)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                "This phone can't run the part that hears chords. Single "
                'notes, bends and overblows still work.',
                style: muted,
              ),
            ),
          HarpMap(
            harp: cKeyHarp,
            playing: current?.notes ?? const {},
            showOverbends: true,
          ),
          const SizedBox(height: 12),
          Text(
            'B blow, D draw, ½ 1 1½ bends, OB overblow, OD overdraw',
            style: muted,
          ),
          if (_session.history.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Just played', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            for (final entry in _session.history) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.sound.title,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(entry.sound.technique, style: muted),
                        ],
                      ),
                    ),
                    Text(
                      '${(_session.now - entry.endedAt).round()} s ago',
                      style: muted,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
            ],
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: listening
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
}
