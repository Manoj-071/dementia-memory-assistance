import 'dart:async';

import 'package:smriti/core/models/reminder.dart';

class AlertItem {
  final String id;
  final String patientName;
  final String message;
  final DateTime timestamp;

  const AlertItem({
    required this.id,
    required this.patientName,
    required this.message,
    required this.timestamp,
  });
}

class ReminderAdherence {
  final Reminder reminder;
  final int acknowledged;
  final int missed;

  const ReminderAdherence({required this.reminder, required this.acknowledged, required this.missed});

  int get total => acknowledged + missed;
  double get rate => total == 0 ? 0 : acknowledged / total;
}

class WeeklyDigest {
  final int sessionsAttended;
  final int sessionsMissed;
  final double overallAdherenceRate;
  final List<String> highlights;

  const WeeklyDigest({
    required this.sessionsAttended,
    required this.sessionsMissed,
    required this.overallAdherenceRate,
    required this.highlights,
  });
}

/// Mock standing in for the real repository (SQLite locally, synced to Postgres via the
/// backend's sync service once connectivity is available).
class CaregiverRepository {
  CaregiverRepository._internal() {
    _seedDemoData();
  }

  static final CaregiverRepository instance = CaregiverRepository._internal();

  final List<Reminder> _reminders = [];
  final Map<String, ReminderAdherence> _adherence = {};
  final List<AlertItem> _alerts = [];

  final _changes = StreamController<void>.broadcast();
  Stream<void> get onChange => _changes.stream;

  List<Reminder> get reminders => List.unmodifiable(_reminders);
  List<AlertItem> get alerts => List.unmodifiable(_alerts);

  void _seedDemoData() {
    const patientId = 'p1';
    const caregiverId = 'caregiver-demo-1';

    final medReminder = Reminder(
      id: 'r1',
      patientId: patientId,
      createdBy: caregiverId,
      type: ReminderType.medicine,
      schedule: 'Daily 08:00, 20:00',
      textLabel: 'Take blood pressure tablet',
      voiceClipUrl: 'local://voice_clips/son_medicine.m4a',
    );
    final hydrationReminder = Reminder(
      id: 'r2',
      patientId: patientId,
      createdBy: caregiverId,
      type: ReminderType.hydration,
      schedule: 'Every 3 hours',
      textLabel: 'Drink a glass of water',
    );
    final appointmentReminder = Reminder(
      id: 'r3',
      patientId: patientId,
      createdBy: caregiverId,
      type: ReminderType.appointment,
      schedule: 'Fri 11:00',
      textLabel: 'PHC follow-up visit',
    );

    _reminders.addAll([medReminder, hydrationReminder, appointmentReminder]);
    _adherence[medReminder.id] = ReminderAdherence(reminder: medReminder, acknowledged: 11, missed: 3);
    _adherence[hydrationReminder.id] = ReminderAdherence(reminder: hydrationReminder, acknowledged: 18, missed: 2);
    _adherence[appointmentReminder.id] = ReminderAdherence(reminder: appointmentReminder, acknowledged: 3, missed: 1);

    _alerts.add(
      AlertItem(
        id: 'a1',
        patientName: 'Chubaimla Ao',
        message: 'Slower recall than her own baseline over the last 3 sessions — worth a check-in.',
        timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      ),
    );
  }

  ReminderAdherence adherenceFor(String reminderId) => _adherence[reminderId]!;

  void addReminder(Reminder reminder) {
    _reminders.add(reminder);
    _adherence[reminder.id] = ReminderAdherence(reminder: reminder, acknowledged: 0, missed: 0);
    _changes.add(null);
  }

  WeeklyDigest get weeklyDigest {
    final totalAck = _adherence.values.fold<int>(0, (sum, a) => sum + a.acknowledged);
    final totalMissed = _adherence.values.fold<int>(0, (sum, a) => sum + a.missed);
    final total = totalAck + totalMissed;
    return WeeklyDigest(
      sessionsAttended: 4,
      sessionsMissed: 1,
      overallAdherenceRate: total == 0 ? 0 : totalAck / total,
      highlights: const [
        'Attended 4 of 5 scheduled group sessions this week.',
        'Medicine reminders acknowledged 11 of 14 times.',
        'One trend flag raised — see Alerts.',
      ],
    );
  }

  void dispose() => _changes.close();
}
