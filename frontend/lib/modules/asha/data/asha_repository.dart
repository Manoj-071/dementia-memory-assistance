import 'dart:async';

import 'package:smriti/core/models/patient.dart';
import 'package:smriti/core/models/session.dart';

enum SyncState { queued, syncing, synced }

class OutboxEntry {
  final String id;
  final String description;
  SyncState state;

  OutboxEntry({required this.id, required this.description, this.state = SyncState.queued});
}

/// In-memory mock standing in for the real SQLite-first repository.
///
/// Reads/writes here always succeed immediately (mirrors "SQLite is the source of truth
/// while offline, not a cache" from the tech-stack doc). `outbox` mirrors what would be
/// queued for the sync service; nothing in here ever blocks on connectivity.
class AshaRepository {
  AshaRepository._internal() {
    _seedDemoData();
  }

  static final AshaRepository instance = AshaRepository._internal();

  final List<Patient> _patients = [];
  final List<CareSession> _sessions = [];
  final List<ResponseRecord> _responseRecords = [];
  final List<OutboxEntry> outbox = [];

  final _changes = StreamController<void>.broadcast();
  Stream<void> get onChange => _changes.stream;

  List<Patient> get patients => List.unmodifiable(_patients);
  List<CareSession> get sessionsToday => List.unmodifiable(_sessions);

  void _seedDemoData() {
    const ashaId = 'asha-demo-1';
    _patients.addAll([
      const Patient(
        id: 'p1',
        name: 'Chubaimla Ao',
        language: 'Nagamese',
        assignedAshaId: ashaId,
        age: 74,
        missedSessionCount: 0,
      ),
      const Patient(
        id: 'p2',
        name: 'Ibemhal Devi',
        language: 'Meitei',
        assignedAshaId: ashaId,
        age: 68,
        missedSessionCount: 1,
        trendFlag: 'Slower recall than her baseline the last 3 sessions',
      ),
      const Patient(
        id: 'p3',
        name: 'Wanpen Marak',
        language: 'Garo',
        assignedAshaId: ashaId,
        age: 79,
        missedSessionCount: 2,
      ),
    ]);

    final now = DateTime.now();
    _sessions.addAll([
      CareSession(
        id: 's1',
        type: SessionType.group,
        conductedBy: ConductedBy.ashaSession,
        ashaId: ashaId,
        scheduledTime: DateTime(now.year, now.month, now.day, 10, 0),
        status: SessionStatus.scheduled,
        patientIds: const ['p1', 'p2', 'p3'],
      ),
      CareSession(
        id: 's2',
        type: SessionType.outreach,
        conductedBy: ConductedBy.ashaSession,
        ashaId: ashaId,
        scheduledTime: DateTime(now.year, now.month, now.day, 15, 30),
        status: SessionStatus.scheduled,
        patientIds: const ['p3'],
      ),
    ]);
  }

  Patient patientById(String id) => _patients.firstWhere((p) => p.id == id);

  CareSession? sessionById(String id) {
    try {
      return _sessions.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  void createSession({
    required SessionType type,
    required List<String> patientIds,
    required DateTime scheduledTime,
  }) {
    final session = CareSession(
      id: 's${_sessions.length + 1}-${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      conductedBy: ConductedBy.ashaSession,
      ashaId: 'asha-demo-1',
      scheduledTime: scheduledTime,
      status: SessionStatus.scheduled,
      patientIds: patientIds,
    );
    _sessions.add(session);
    _queueForSync('New ${type.name} session · ${patientIds.length} patient(s)');
    _changes.add(null);
  }

  void recordResponse(ResponseRecord record) {
    _responseRecords.add(record);
    _queueForSync(
      '${patientById(record.patientId).name} · round ${record.roundNumber} · ${record.marking.name}',
    );
    _changes.add(null);
  }

  List<ResponseRecord> responsesForSession(String sessionId) =>
      _responseRecords.where((r) => r.sessionId == sessionId).toList();

  void _queueForSync(String description) {
    outbox.add(OutboxEntry(id: '${DateTime.now().microsecondsSinceEpoch}', description: description));
  }

  /// Simulates "reconnect and watch the queue drain to zero" — the demo behavior called
  /// out explicitly in the ASHA module spec.
  Future<void> drainOutbox() async {
    final pending = outbox.where((e) => e.state == SyncState.queued).toList();
    for (final entry in pending) {
      entry.state = SyncState.syncing;
      _changes.add(null);
      await Future.delayed(const Duration(milliseconds: 400));
      entry.state = SyncState.synced;
      _changes.add(null);
    }
  }

  void dispose() => _changes.close();
}
