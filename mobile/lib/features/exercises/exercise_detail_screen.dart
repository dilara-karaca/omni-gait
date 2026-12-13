import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/care_plan.dart';
import '../../data/models/exercise.dart';
import '../../data/stores/exercise_store.dart';
import '../../l10n/s.dart';
import 'widgets/rhythm_helper.dart';

/// Egzersiz detayı: anlatım, video alanı, sayaç ve "Tamamladık" butonu.
class ExerciseDetailScreen extends StatefulWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});
  final AssignedExercise exercise;

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  int _set = 1; // şu anki set
  int _left = 0; // süreli egzersizde kalan saniye
  Timer? _timer;

  AssignedExercise get e => widget.exercise;
  bool get _allSetsDone => _set > e.sets;

  @override
  void initState() {
    super.initState();
    _left = e.holdSeconds ?? 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _left--;
        if (_left <= 0) {
          t.cancel();
          _timer = null;
          _nextSet();
        }
      });
    });
    setState(() {});
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _timer = null);
  }

  void _nextSet() {
    _set++;
    _left = e.holdSeconds ?? 0;
  }

  void _finish() {
    ExerciseStore.instance.setDone(e.id, true);
    final messenger = ScaffoldMessenger.of(context);
    final text = S.of(context).t('ex.finished', {'name': e.name(S.of(context))});
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final running = _timer != null;

    return Scaffold(
      appBar: AppBar(title: Text(e.name(s))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Video alanı (videolar fizyoterapistten gelince eklenecek)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_circle_outline, size: 56, color: AppColors.primary),
                  const SizedBox(height: 6),
                  Text(s.t('ex.videoSoon'),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('${e.category.label(s)} · ${e.dose(s)}',
              style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),

          // Adımlar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.t('ex.howTo'),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  for (var i = 0; i < e.exercise.stepCount; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: AppColors.primary,
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(e.exercise.steps(s)[i],
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(height: 1.4))),
                        ],
                      ),
                    ),
                  for (final (key, note) in [
                    ('ex.tip', e.exercise.libraryNote(s)),
                    ('ex.physioNote', e.note),
                  ])
                    if (note != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      margin: const EdgeInsets.only(top: 6),
                      child: Text(s.t(key, {'note': note}),
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Ritim yardımcısı (sadece ritimli egzersizlerde)
          if (e.rhythmBpm != null) ...[
            RhythmHelper(bpm: e.rhythmBpm!),
            const SizedBox(height: 12),
          ],

          // Sayaç
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    _allSetsDone
                        ? s.t('ex.allSetsDone')
                        : s.t('ex.setOf', {'n': _set, 'total': e.sets}),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  if (!_allSetsDone)
                    Text(
                      e.isTimed
                          ? s.t('ex.secLeft', {'n': _left})
                          : s.t('ex.reps', {'n': e.reps}),
                      style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  const SizedBox(height: 12),
                  if (!_allSetsDone)
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: e.isTimed
                          ? FilledButton.icon(
                              onPressed: running ? _pauseTimer : _startTimer,
                              icon: Icon(running ? Icons.pause : Icons.play_arrow),
                              label: Text(s.t(running ? 'ex.pause' : 'ex.start')),
                            )
                          : FilledButton.icon(
                              onPressed: () => setState(_nextSet),
                              icon: const Icon(Icons.check),
                              label: Text(s.t('ex.setDone')),
                            ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 56,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.success),
              onPressed: _finish,
              child: Text(s.t('ex.finish'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
