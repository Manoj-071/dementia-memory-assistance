import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smriti/core/models/session.dart';
import 'package:smriti/core/theme.dart';

class SessionCard extends StatelessWidget {
  final CareSession session;
  final int patientCount;
  final VoidCallback onStart;

  const SessionCard({
    super.key,
    required this.session,
    required this.patientCount,
    required this.onStart,
  });

  String get _typeLabel => switch (session.type) {
        SessionType.group => 'Group session',
        SessionType.solo => 'Solo session',
        SessionType.outreach => 'Outreach visit',
      };

  IconData get _typeIcon => switch (session.type) {
        SessionType.group => Icons.groups_rounded,
        SessionType.solo => Icons.person_rounded,
        SessionType.outreach => Icons.directions_walk_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
              child: Icon(_typeIcon, color: AppTheme.primary, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_typeLabel, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormat.jm().format(session.scheduledTime)} · $patientCount patient${patientCount == 1 ? '' : 's'}',
                    style: TextStyle(fontSize: 15, color: Colors.black.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            ),
            ElevatedButton(onPressed: onStart, child: const Text('Start')),
          ],
        ),
      ),
    );
  }
}
