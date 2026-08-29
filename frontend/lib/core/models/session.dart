enum SessionType { group, solo, outreach }

enum ConductedBy { ashaSession, independent }

enum SessionStatus { scheduled, inProgress, completed, missed }

/// The three-way marking an ASHA logs for each patient, each round, during a session.
enum ResponseMarking { independent, hint, noResponse }

String sessionTypeToJson(SessionType t) => t.name;

String conductedByToJson(ConductedBy c) => switch (c) {
      ConductedBy.ashaSession => 'asha_session',
      ConductedBy.independent => 'independent',
    };

String responseMarkingToJson(ResponseMarking m) => switch (m) {
      ResponseMarking.independent => 'independent',
      ResponseMarking.hint => 'hint',
      ResponseMarking.noResponse => 'no_response',
    };

class CareSession {
  final String id;
  final SessionType type;
  final ConductedBy conductedBy;
  final String? ashaId;
  final DateTime scheduledTime;
  final SessionStatus status;
  final List<String> patientIds;

  const CareSession({
    required this.id,
    required this.type,
    required this.conductedBy,
    required this.scheduledTime,
    required this.status,
    required this.patientIds,
    this.ashaId,
  });

  bool get isGroup => type == SessionType.group;

  factory CareSession.fromJson(Map<String, dynamic> json) => CareSession(
        id: json['id'] as String,
        type: SessionType.values.byName(json['type'] as String),
        conductedBy: (json['conducted_by'] as String) == 'asha_session'
            ? ConductedBy.ashaSession
            : ConductedBy.independent,
        ashaId: json['asha_id'] as String?,
        scheduledTime: DateTime.parse(json['scheduled_time'] as String),
        status: SessionStatus.values.byName(json['status'] as String),
        patientIds: List<String>.from(json['patient_ids'] as List),
      );
}

class ResponseRecord {
  final String sessionId;
  final String patientId;
  final int roundNumber;
  final ResponseMarking marking;
  final String gameModule;
  final DateTime timestamp;

  const ResponseRecord({
    required this.sessionId,
    required this.patientId,
    required this.roundNumber,
    required this.marking,
    required this.gameModule,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'session_id': sessionId,
        'patient_id': patientId,
        'round_number': roundNumber,
        'marking': responseMarkingToJson(marking),
        'game_module': gameModule,
        'timestamp': timestamp.toIso8601String(),
      };
}
