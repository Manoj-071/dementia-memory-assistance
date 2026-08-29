import 'dart:async';

import 'package:smriti/core/local_db/local_store.dart';
import 'package:smriti/core/models/reminder.dart';

class AlertItem {
  final String id;
  final String patientName;
  final String message;
  final DateTime timestamp;
  final bool reviewed;

  const AlertItem({
    required this.id,
    required this.patientName,
    required this.message,
    required this.timestamp,
    this.reviewed = false,
  });

  AlertItem copyWith({bool? reviewed}) => AlertItem(
        id: id,
        patientName: patientName,
        message: message,
        timestamp: timestamp,
        reviewed: reviewed ?? this.reviewed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_name': patientName,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'reviewed': reviewed,
      };

  factory AlertItem.fromJson(Map<String, dynamic> json) => AlertItem(
        id: json['id'] as String,
        patientName: json['patient_name'] as String,
        message: json['message'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        reviewed: json['reviewed'] as bool? ?? false,
      );
}

class ReminderAdherence {
  final Reminder reminder;
  final int acknowledged;
  final int missed;

  const ReminderAdherence({required this.reminder, required this.acknowledged, required this.missed});

  int get total => acknowledged + missed;
  double get rate => total == 0 ? 1.0 : acknowledged / total;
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

/// Local-first repository for the Caregiver module. Persists via [LocalStore]
/// (shared_preferences today, standing in for sqflite — see that class) so
/// reminders and acknowledgement history survive an app restart instead of
/// resetting to the seed data every time.
class CaregiverRepository {
  CaregiverRepository._internal();

  static final CaregiverRepository instance = CaregiverRepository._internal();

  static const _remindersKey = 'caregiver_reminders_v1';
  static const _acksKey = 'caregiver_acks_v1';
  static const _alertsKey = 'caregiver_alerts_v1';
  static const _voiceClipsKey = 'caregiver_voice_clips_v1';

  final List<Reminder> _reminders = [];
  final List<ReminderAck> _acks = [];
  final List<AlertItem> _alerts = [];
  final List<String> _voiceClips = [];

  bool _loaded = false;

  final _changes = StreamController<void>.broadcast();
  Stream<void> get onChange => _changes.stream;

  List<Reminder> get reminders => List.unmodifiable(_reminders);
  List<AlertItem> get alerts => List.unmodifiable(_alerts);

  /// Recorded clips available to reuse across reminders (novelty claim #6:
  /// "record once, reuse across reminders") instead of re-recording each time.
  List<String> get voiceClips => List.unmodifiable(_voiceClips);

  /// Call once at app startup, before reading anything else off this repository.
  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;

    final store = LocalStore.instance;
    final hasData = await store.hasKey(_remindersKey);

    if (!hasData) {
      _seedDemoData();
      await _persistAll();
      return;
    }

    final reminderJson = await store.readList(_remindersKey);
    final ackJson = await store.readList(_acksKey);
    final alertJson = await store.readList(_alertsKey);
    final voiceClipJson = await store.readList(_voiceClipsKey);

    _reminders.addAll(reminderJson.map(Reminder.fromJson));
    _acks.addAll(ackJson.map(ReminderAck.fromJson));
    _alerts.addAll(alertJson.map(AlertItem.fromJson));
    _voiceClips.addAll(voiceClipJson.map((j) => j['url'] as String));
  }

  void _seedDemoData() {
    const patientId = 'p1';
    const caregiverId = 'caregiver-demo-1';
    final now = DateTime.now();

    _reminders.addAll([
      const Reminder(
        id: 'r1',
        patientId: patientId,
        createdBy: caregiverId,
        type: ReminderType.medicine,
        schedule: 'Daily 08:00, 20:00',
        textLabel: 'Take blood pressure tablet',
        voiceClipUrl: 'seed://son_medicine',
      ),
      const Reminder(
        id: 'r2',
        patientId: patientId,
        createdBy: caregiverId,
        type: ReminderType.hydration,
        schedule: 'Every 3 hours',
        textLabel: 'Drink a glass of water',
      ),
      const Reminder(
        id: 'r3',
        patientId: patientId,
        createdBy: caregiverId,
        type: ReminderType.appointment,
        schedule: 'Fri 11:00',
        textLabel: 'PHC follow-up visit',
      ),
    ]);

    // Seed a plausible ack history so the demo doesn't start from a blank 0%.
    void seedHistory(String reminderId, int acknowledged, int missed) {
      for (var i = 0; i < acknowledged; i++) {
        _acks.add(
          ReminderAck(
            reminderId: reminderId,
            patientId: patientId,
            timestamp: now.subtract(Duration(hours: i * 6)),
            status: AckStatus.acknowledged,
          ),
        );
      }
      for (var i = 0; i < missed; i++) {
        _acks.add(
          ReminderAck(
            reminderId: reminderId,
            patientId: patientId,
            timestamp: now.subtract(Duration(hours: i * 9)),
            status: AckStatus.missed,
          ),
        );
      }
    }

    seedHistory('r1', 11, 3);
    seedHistory('r2', 18, 2);
    seedHistory('r3', 3, 1);

    _alerts.add(
      AlertItem(
        id: 'a1',
        patientName: 'Chubaimla Ao',
        message: 'Slower recall than her own baseline over the last 3 sessions — worth a check-in.',
        timestamp: now.subtract(const Duration(hours: 6)),
      ),
    );
  }

  ReminderAdherence adherenceFor(String reminderId) {
    final reminder = _reminders.firstWhere((r) => r.id == reminderId);
    final acksForReminder = _acks.where((a) => a.reminderId == reminderId);
    return ReminderAdherence(
      reminder: reminder,
      acknowledged: acksForReminder.where((a) => a.status == AckStatus.acknowledged).length,
      missed: acksForReminder.where((a) => a.status == AckStatus.missed).length,
    );
  }

  Future<void> addReminder(Reminder reminder) async {
    _reminders.add(reminder);
    if (reminder.voiceClipUrl != null && !_voiceClips.contains(reminder.voiceClipUrl)) {
      _voiceClips.add(reminder.voiceClipUrl!);
    }
    await _persistAll();
    _changes.add(null);
  }

  /// Demo/dev stand-in for the elder-side ack arriving through the sync
  /// service. Lets a reminder's adherence be driven live instead of frozen
  /// at whatever the seed data said.
  Future<void> recordAck(String reminderId, AckStatus status) async {
    final reminder = _reminders.firstWhere((r) => r.id == reminderId);
    _acks.add(
      ReminderAck(reminderId: reminderId, patientId: reminder.patientId, timestamp: DateTime.now(), status: status),
    );
    await _persistAll();
    _changes.add(null);
  }

  Future<void> markAlertReviewed(String alertId) async {
    final index = _alerts.indexWhere((a) => a.id == alertId);
    if (index == -1) return;
    _alerts[index] = _alerts[index].copyWith(reviewed: true);
    await _persistAll();
    _changes.add(null);
  }

  WeeklyDigest get weeklyDigest {
    final allAdherence = _reminders.map((r) => adherenceFor(r.id)).toList();
    final totalAck = allAdherence.fold<int>(0, (sum, a) => sum + a.acknowledged);
    final totalMissed = allAdherence.fold<int>(0, (sum, a) => sum + a.missed);
    final total = totalAck + totalMissed;
    final openAlerts = _alerts.where((a) => !a.reviewed).length;

    return WeeklyDigest(
      sessionsAttended: 4,
      sessionsMissed: 1,
      overallAdherenceRate: total == 0 ? 1.0 : totalAck / total,
      highlights: [
        'Attended 4 of 5 scheduled group sessions this week.',
        if (allAdherence.isNotEmpty)
          'Medicine reminders acknowledged ${allAdherence.first.acknowledged} of ${allAdherence.first.total} times.',
        if (openAlerts > 0)
          '$openAlerts trend flag${openAlerts == 1 ? '' : 's'} raised — see Alerts.'
        else
          'No open trend flags this week.',
      ],
    );
  }

  Future<void> _persistAll() async {
    final store = LocalStore.instance;
    await Future.wait([
      store.writeList(_remindersKey, _reminders.map((r) => r.toJson()..['id'] = r.id).toList()),
      store.writeList(_acksKey, _acks.map((a) => a.toJson()).toList()),
      store.writeList(_alertsKey, _alerts.map((a) => a.toJson()).toList()),
      store.writeList(_voiceClipsKey, _voiceClips.map((url) => {'url': url}).toList()),
    ]);
  }

  void dispose() => _changes.close();
}
