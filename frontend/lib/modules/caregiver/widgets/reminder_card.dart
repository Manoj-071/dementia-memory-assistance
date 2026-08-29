import 'package:flutter/material.dart';
import 'package:smriti/core/models/reminder.dart';
import 'package:smriti/core/theme.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';
import 'package:smriti/modules/caregiver/widgets/adherence_meter.dart';

class ReminderCard extends StatelessWidget {
  final Reminder reminder;

  const ReminderCard({super.key, required this.reminder});

  IconData get _icon => switch (reminder.type) {
        ReminderType.medicine => Icons.medication_rounded,
        ReminderType.hydration => Icons.water_drop_rounded,
        ReminderType.activity => Icons.self_improvement_rounded,
        ReminderType.appointment => Icons.event_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final adherence = CaregiverRepository.instance.adherenceFor(reminder.id);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                  child: Icon(_icon, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reminder.textLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(reminder.schedule, style: TextStyle(color: Colors.black.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                if (reminder.voiceClipUrl != null)
                  const Icon(Icons.record_voice_over_rounded, color: AppTheme.accent),
              ],
            ),
            const SizedBox(height: 12),
            AdherenceMeter(rate: adherence.rate),
            if (adherence.rate < 0.6) ...[
              const SizedBox(height: 8),
              Text(
                'Adherence is falling for this reminder — worth a check-in call.',
                style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
