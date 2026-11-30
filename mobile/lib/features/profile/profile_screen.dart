import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/mock/mock_data.dart';
import '../../data/mock/mock_exercises.dart';
import '../../data/models/child_profile.dart';
import '../../l10n/locale_controller.dart';
import '../../l10n/s.dart';
import '../../shared/widgets/date_block.dart';
import '../../shared/widgets/tappable.dart';

/// Profil: çocuğun bilgileri, sağlık ekibi, raporlar, randevu, hatırlatıcılar,
/// cihaz ve ayarlar (dil dahil).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Hatırlatıcı ve ayarlar şimdilik uygulama açıkken tutulur.
  bool _remOrthosis = true;
  bool _remExercise = true;
  bool _remMedicine = false;
  bool _notifications = true;
  bool _shareWithDoctor = true;

  static const _languageNames = {
    'tr': 'Türkçe',
    'en': 'English',
    'ar': 'العربية',
  };

  String _sideKey(AffectedSide side) => switch (side) {
        AffectedSide.left => 'profile.side.left',
        AffectedSide.right => 'profile.side.right',
        AffectedSide.both => 'profile.side.both',
      };

  Future<void> _pickLanguage(S s) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final current = appLocale.value?.languageCode;
        Widget option(String label, String? code) => ListTile(
              title: Text(label),
              trailing: current == code
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                appLocale.value = code == null ? null : Locale(code);
                Navigator.of(context).pop();
              },
            );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(s.t('profile.languageSystem'), null),
              for (final e in _languageNames.entries) option(e.value, e.key),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(S s) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.t('profile.deleteTitle')),
        content: Text(s.t('profile.deleteBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.t('common.cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.t('common.send')),
          ),
        ],
      ),
    );
    if (ok == true) {
      messenger.showSnackBar(SnackBar(content: Text(s.t('profile.deleteConfirm'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    const child = MockData.child;
    final appt = MockData.nextAppointment;
    final time =
        '${appt.hour.toString().padLeft(2, '0')}:${appt.minute.toString().padLeft(2, '0')}';
    final langCode = appLocale.value?.languageCode;

    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 4),
                  child: Text(title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                ...children,
              ],
            ),
          ),
        );

    Widget info(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted))),
              Text(value,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.t('nav.profile'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Çocuğun bilgileri
          section(s.t('profile.child'), [
            ListTile(
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Text(child.name.substring(0, 1),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 20)),
              ),
              title: Text(child.name,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: Text(s.t('profile.ageValue', {'n': child.ageYears})),
            ),
            info(s.t('profile.side'), s.t(_sideKey(child.affectedSide))),
            info(s.t('profile.gmfcs'), s.t('profile.gmfcsValue', {'n': child.gmfcsLevel})),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(s.t('gmfcs.${child.gmfcsLevel}'),
                    style: theme.textTheme.bodyMedium),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Text(s.t('profile.enteredByDoctor'),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            ),
          ]),

          // Sağlık ekibi
          section(s.t('profile.team'), [
            ListTile(
              leading: const Icon(Icons.medical_services_outlined, color: AppColors.primary),
              title: Text(child.doctorName),
              subtitle: Text(s.t('profile.doctor')),
            ),
            ListTile(
              leading: const Icon(Icons.accessibility_new, color: AppColors.primary),
              title: const Text(MockExercises.physioName),
              subtitle: Text(s.t('profile.physio')),
            ),
          ]),

          // Randevularım
          section(s.t('profile.appointments'), [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Row(
                children: [
                  DateBlock(date: appt),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.t('profile.nextAppointment'),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(
                          s.t('profile.appointmentWith', {
                            'doctor': child.doctorName,
                            'date': s.dayMonth(appt),
                            'time': time,
                          }),
                          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ]),

          // Raporlarım
          section(s.t('profile.reports'), [
            for (final r in MockData.reports)
              ListTile(
                leading: const Icon(Icons.description_outlined, color: AppColors.primary),
                title: Text(s.t(r.titleKey)),
                subtitle: Text('${s.fullDate(r.date)} · ${r.author}\n${s.t(r.noteKey)}'),
                isThreeLine: true,
              ),
            const SizedBox(height: 4),
          ]),

          // Hatırlatıcılar
          section(s.t('profile.reminders'), [
            SwitchListTile(
              secondary: const Icon(Icons.accessibility_new),
              title: Text(s.t('profile.remOrthosis')),
              value: _remOrthosis,
              onChanged: (v) => setState(() => _remOrthosis = v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.directions_walk),
              title: Text(s.t('profile.remExercise')),
              value: _remExercise,
              onChanged: (v) => setState(() => _remExercise = v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.medication_outlined),
              title: Text(s.t('profile.remMedicine')),
              value: _remMedicine,
              onChanged: (v) => setState(() => _remMedicine = v),
            ),
          ]),

          // Cihazım
          section(s.t('profile.device'), [
            info('OmniGait',
                MockData.deviceConnected ? s.t('profile.deviceConnected') : '—'),
            info(s.t('profile.battery'), s.pct(MockData.deviceBatteryPct)),
            info(s.t('profile.lastSync'), s.dayMonth(MockData.latest.date)),
            const SizedBox(height: 10),
          ]),

          // Ayarlar
          section(s.t('profile.settings'), [
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(s.t('profile.language')),
              subtitle: Text(langCode == null
                  ? s.t('profile.languageSystem')
                  : _languageNames[langCode] ?? langCode),
              trailing: const TapArrow(),
              onTap: () async {
                await _pickLanguage(s);
                if (mounted) setState(() {});
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_none),
              title: Text(s.t('profile.notifications')),
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.lock_outline),
              title: Text(s.t('profile.shareWithDoctor')),
              subtitle: Text(s.t('profile.privacy')),
              value: _shareWithDoctor,
              onChanged: (v) => setState(() => _shareWithDoctor = v),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.danger),
              title: Text(s.t('profile.deleteData'),
                  style: const TextStyle(color: AppColors.danger)),
              trailing: const TapArrow(),
              onTap: () => _confirmDelete(s),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(s.t('profile.logout')),
              trailing: const TapArrow(),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.t('profile.logoutSoon'))),
              ),
            ),
          ]),
          Center(
            child: Text(s.t('profile.version', {'v': '1.0.0'}),
                style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ),
        ],
      ),
    );
  }
}
