import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/s.dart';

/// Ritim yardımcısı (metronom): her vuruşta telefon titrer ve tıklar,
/// ekrandaki daire yanıp söner. Ritimle adım atmak donmayı aşmaya yardım eder.
/// Tempoyu fizyoterapist web panelinden belirler.
class RhythmHelper extends StatefulWidget {
  const RhythmHelper({super.key, required this.bpm});

  /// Dakikadaki vuruş sayısı.
  final int bpm;

  @override
  State<RhythmHelper> createState() => _RhythmHelperState();
}

class _RhythmHelperState extends State<RhythmHelper> {
  Timer? _timer;
  bool _flash = false;

  bool get _running => _timer != null;

  void _start() {
    final period = Duration(milliseconds: (60000 / widget.bpm).round());
    _beat();
    _timer = Timer.periodic(period, (_) => _beat());
    setState(() {});
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _flash = false;
    });
  }

  void _beat() {
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click);
    setState(() => _flash = true);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _flash = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.music_note, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(s.t('ex.rhythmTitle'),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                Text('${widget.bpm} ${s.t('unit.beatsPerMin')}',
                    style: theme.textTheme.labelLarge?.copyWith(
                        color: AppColors.primary, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _flash
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: _running ? 0.25 : 0.10),
              ),
              child: Icon(Icons.directions_walk,
                  size: 40, color: _flash ? Colors.white : AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(s.t('ex.rhythmHint'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _running ? _stop : _start,
                icon: Icon(_running ? Icons.stop : Icons.play_arrow),
                label: Text(s.t(_running ? 'ex.rhythmStop' : 'ex.rhythmStart')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
