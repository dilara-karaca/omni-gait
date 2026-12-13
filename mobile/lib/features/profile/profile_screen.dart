import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/app_data.dart';
import '../../data/mock/mock_data.dart';
import '../../data/models/patient_profile.dart';
import '../../data/stores/display_prefs.dart';
import '../../data/stores/reminder_prefs.dart';
import '../../l10n/locale_controller.dart';
import '../../l10n/s.dart';
import '../../shared/widgets/date_block.dart';
import '../../shared/widgets/tappable.dart';

/// Profil: hasta bilgileri, sağlık ekibi, raporlar, randevu, hatırlatıcılar,
/// cihaz ve ayarlar (dil ve yazı boyutu dahil).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Ayarlar şimdilik uygulama açıkken tutulur.
  final _prefs = ReminderPrefs.instance;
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

  Future<void> _pickTextSize(S s) {
    final prefs = DisplayPrefs.instance;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final size in TextSize.values)
              ListTile(
                title: Text(s.t('profile.textSize.${size.name}'),
                    textScaler: TextScaler.linear(size.scale)),
                trailing: prefs.textSize.value == size
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  prefs.textSize.value = size;
                  Navigator.of(context).pop();
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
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
    final plan = AppData.plan;
    final patient = plan.patient;
    final appt = plan.nextAppointment;
    String hhmm(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    final exerciseTimes = {
      for (final e in plan.exercises)
        if (e.reminderTime != null) e.reminderTime!,
    }.toList()
      ..sort();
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
          // Hasta bilgileri
          section(s.t('profile.patient'), [
            ListTile(
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Text(patient.name.substring(0, 1),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 20)),
              ),
              title: Text(patient.name,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              subtitle: Text(s.t('profile.ageValue', {'n': patient.ageYears})),
            ),
            info(s.t('profile.diagnosis'), '${patient.diagnosisYear}'),
            info(s.t('profile.side'), s.t(_sideKey(patient.affectedSide))),
            info(s.t('profile.stage'), s.t('profile.stageValue', {'n': patient.stage})),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(s.t('stage.${patient.stage}'),
                    style: theme.textTheme.bodyMedium),
              ),
            ),
            if (patient.caregiverName != null)
              info(s.t('profile.caregiver'), patient.caregiverName!),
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
              title: Text(plan.team.doctor),
              subtitle: Text(s.t('profile.doctor')),
            ),
            ListTile(
              leading: const Icon(Icons.accessibility_new, color: AppColors.primary),
              title: Text(plan.team.physiotherapist),
              subtitle: Text(s.t('profile.physio')),
            ),
          ]),

          // Randevularım
          if (appt != null)
          section(s.t('profile.appointments'), [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Row(
                children: [
                  DateBlock(date: appt.date),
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
                            'doctor': appt.doctor,
                            'date': s.dayMonth(appt.date),
                            'time': hhmm(appt.date),
                          }),
                          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                        ),
                        if (appt.place != null)
                          Text(appt.place!,
                              style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ]),

          // Raporlarım
          section(s.t('profile.reports'), [
            for (final r in plan.reports)
              ListTile(
                leading: const Icon(Icons.description_outlined, color: AppColors.primary),
                title: Text(r.title),
                subtitle: Text('${s.fullDate(r.date)} · ${r.author}\n${r.note}'),
                isThreeLine: true,
              ),
            const SizedBox(height: 4),
          ]),

          // Hatırlatıcılar: doktorun / fizyoterapistin planından oluşur.
          // Kullanıcı sadece bildirimin gelip gelmeyeceğini seçer.
          ValueListenableBuilder<Set<String>>(
            valueListenable: _prefs.muted,
            builder: (context, mutedSet, _) {
              Widget reminder({
                required String key,
                required IconData icon,
                required String title,
                required String detail,
                required String assignedBy,
              }) =>
                  SwitchListTile(
                    secondary: Icon(icon, color: AppColors.primary),
                    title: Text(title),
                    subtitle: Text('$detail\n${s.t('profile.assignedBy', {'name': assignedBy})}'),
                    isThreeLine: true,
                    value: _prefs.isOn(key),
                    onChanged: (v) => _prefs.set(key, v),
                  );
              return section(s.t('profile.reminders'), [
                for (final m in plan.medications)
                  reminder(
                    key: 'med_${m.id}',
                    icon: Icons.medication_outlined,
                    title: m.name,
                    detail: [
                      '${m.dose} · ${m.times.join(', ')}',
                      if (m.note != null) m.note!,
                    ].join('\n'),
                    assignedBy: m.assignedBy,
                  ),
                if (exerciseTimes.isNotEmpty)
                  reminder(
                    key: 'exercises',
                    icon: Icons.directions_walk,
                    title: s.t('profile.remExercise'),
                    detail: exerciseTimes.join(', '),
                    assignedBy: plan.team.physiotherapist,
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: Text(s.t('profile.remindersHint'),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                ),
              ]);
            },
          ),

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
            ListTile(
              leading: const Icon(Icons.text_fields),
              title: Text(s.t('profile.textSize')),
              subtitle: Text(
                  s.t('profile.textSize.${DisplayPrefs.instance.textSize.value.name}')),
              trailing: const TapArrow(),
              onTap: () async {
                await _pickTextSize(s);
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
