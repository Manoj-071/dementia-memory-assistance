import 'dart:async';

import 'package:smriti/core/local_db/local_store.dart';
import 'package:smriti/core/models/patient.dart';
import 'package:smriti/core/models/session.dart';

enum SyncState { queued, syncing, synced }

class OutboxEntry {
  final String id;
  final String description;
  SyncState state;

  OutboxEntry({required this.id, required this.description, this.state = SyncState.queued});

  Map<String, dynamic> toJson() => {'id': id, 'description': description, 'state': state.name};

  factory OutboxEntry.fromJson(Map<String, dynamic> json) => OutboxEntry(
        id: json['id'] as String,
        description: json['description'] as String,
        // Anything mid-sync when the app closed is neither synced nor safely
        // resumable as "syncing" — treat it as still queued on reload.
        state: json['state'] == 'synced' ? SyncState.synced : SyncState.queued,
      );
}

/// Local-first repository for the ASHA module. Persists via [LocalStore] (see
/// that class for why it's shared_preferences today, not sqflite) so session
/// logs, patient rosters, and the sync outbox all survive an app restart —
/// this mirrors "SQLite is the source of truth while offline, not a cache"
/// from the tech-stack doc, just backed by a different local store for now.
class AshaRepository {
  AshaRepository._internal();

  static final AshaRepository instance = AshaRepository._internal();

  static const _patientsKey = 'asha_patients_v1';
  static const _sessionsKey = 'asha_sessions_v1';
  static const _responsesKey = 'asha_responses_v1';
  static const _outboxKey = 'asha_outbox_v1';

  final List<Patient> _patients = [];
  final List<CareSession> _sessions = [];
  final List<ResponseRecord> _responseRecords = [];
  final List<OutboxEntry> outbox = [];

  bool _loaded = false;

  final _changes = StreamController<void>.broadcast();
  Stream<void> get onChange => _changes.stream;

  List<Patient> get patients => List.unmodifiable(_patients);
  List<CareSession> get sessionsToday => List.unmodifiable(_sessions);

  /// Call once at app startup, before reading anything else off this repository.
  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;

    final store = LocalStore.instance;
    final hasData = await store.hasKey(_patientsKey);

    if (!hasData) {
      _seedDemoData();
      await _persistAll();
      return;
    }

    final patientJson = await store.readList(_patientsKey);
    final sessionJson = await store.readList(_sessionsKey);
    final responseJson = await store.readList(_responsesKey);
    final outboxJson = await store.readList(_outboxKey);

    _patients.addAll(patientJson.map(Patient.fromLocalJson));
    _sessions.addAll(sessionJson.map(CareSession.fromLocalJson));
    _responseRecords.addAll(responseJson.map(ResponseRecord.fromJson));
    outbox.addAll(outboxJson.map(OutboxEntry.fromJson));
  }

  void _seedDemoData() {
    const ashaId = 'asha-demo-1';
    _patients.addAll([
      const Patient(id: 'p1', name: 'Chubaimla Ao', language: 'Nagamese', assignedAshaId: ashaId, age: 74),
      const Patient(id: 'p2', name: 'Ibemhal Devi', language: 'Meitei', assignedAshaId: ashaId, age: 68),
      const Patient(id: 'p3', name: 'Wanpen Marak', language: 'Garo', assignedAshaId: ashaId, age: 79),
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

  Future<void> createSession({
    required SessionType type,
    required List<String> patientIds,
    required DateTime scheduledTime,
  }) async {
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
    await _persistAll();
    _changes.add(null);
  }

  Future<void> startSession(String sessionId) async {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return;
    _sessions[index] = _sessions[index].copyWith(status: SessionStatus.inProgress);
    await _persistAll();
    _changes.add(null);
  }

  /// Marks the session complete and re-evaluates each participant's trend
  /// flag against their own recent history (own-baseline scoring — never
  /// population norms, never phrased as diagnosis, just "review with...").
  Future<void> completeSession(String sessionId) async {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return;
    final session = _sessions[index];
    _sessions[index] = session.copyWith(status: SessionStatus.completed);

    for (final patientId in session.patientIds) {
      _refreshTrendFlag(patientId);
    }

    _queueForSync('Completed ${session.type.name} session · ${session.patientIds.length} patient(s)');
    await _persistAll();
    _changes.add(null);
  }

  void _refreshTrendFlag(String patientId) {
    final recent = _responseRecords.where((r) => r.patientId == patientId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final lastFew = recent.take(6).toList();
    if (lastFew.length < 3) return;

    final needsHelp = lastFew.where((r) => r.marking != ResponseMarking.independent).length;
    final patientIndex = _patients.indexWhere((p) => p.id == patientId);
    if (patientIndex == -1) return;

    // Trend only — routed to the ASHA for review, never phrased as a diagnosis.
    final flag = needsHelp >= (lastFew.length * 0.6).ceil()
        ? 'Needed a hint or gave no response in $needsHelp of her last ${lastFew.length} rounds — worth a review'
        : null;
    _patients[patientIndex] = _patients[patientIndex].copyWith(trendFlag: flag);
  }

  Future<void> recordResponse(ResponseRecord record) async {
    _responseRecords.add(record);
    _queueForSync(
      '${patientById(record.patientId).name} · round ${record.roundNumber} · ${record.marking.name}',
    );
    await _persistAll();
    _changes.add(null);
  }

  List<ResponseRecord> responsesForPatient(String patientId) =>
      _responseRecords.where((r) => r.patientId == patientId).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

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
      await _persistAll();
      _changes.add(null);
    }
  }

  Future<void> _persistAll() async {
    final store = LocalStore.instance;
    await Future.wait([
      store.writeList(_patientsKey, _patients.map((p) => p.toLocalJson()).toList()),
      store.writeList(_sessionsKey, _sessions.map((s) => s.toLocalJson()).toList()),
      store.writeList(_responsesKey, _responseRecords.map((r) => r.toJson()).toList()),
      store.writeList(_outboxKey, outbox.map((e) => e.toJson()).toList()),
    ]);
  }

  void dispose() => _changes.close();
}
