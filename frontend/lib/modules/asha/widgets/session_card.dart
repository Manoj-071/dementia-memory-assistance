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
    final isCompleted = session.status == SessionStatus.completed;
    final isInProgress = session.status == SessionStatus.inProgress;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: (isCompleted ? AppTheme.primary : AppTheme.primary).withValues(
                alpha: isCompleted ? 0.08 : 0.12,
              ),
              child: Icon(
                isCompleted ? Icons.check_rounded : _typeIcon,
                color: isCompleted ? AppTheme.primary.withValues(alpha: 0.6) : AppTheme.primary,
                size: 28,
              ),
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
            if (isCompleted)
              const Chip(
                label: Text('Completed'),
                avatar: Icon(Icons.check_circle_rounded, size: 18, color: AppTheme.primary),
                backgroundColor: Colors.transparent,
                side: BorderSide(color: AppTheme.primary),
              )
            else
              ElevatedButton(
                style: isInProgress
                    ? ElevatedButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: Colors.white)
                    : null,
                onPressed: onStart,
                child: Text(isInProgress ? 'Resume' : 'Start'),
              ),
          ],
        ),
      ),
    );
  }
}
