import 'package:flutter/material.dart';
import 'package:smriti/core/theme.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';

/// Decision-support, not just charts — every metric here has an action attached.
/// Built for someone checking in occasionally from another city or country.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final digest = CaregiverRepository.instance.weeklyDigest;
    final alertCount = CaregiverRepository.instance.alerts.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: 'Sessions this week',
                  value: '${digest.sessionsAttended}/${digest.sessionsAttended + digest.sessionsMissed}',
                  color: digest.sessionsMissed > 0 ? AppTheme.accent : AppTheme.primary,
                  actionLabel: digest.sessionsMissed > 0 ? 'Check in with ASHA' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'Reminder adherence',
                  value: '${(digest.overallAdherenceRate * 100).round()}%',
                  color: digest.overallAdherenceRate < 0.7 ? AppTheme.danger : AppTheme.primary,
                  actionLabel: digest.overallAdherenceRate < 0.7 ? 'Review reminders' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatTile(
            label: 'Active alerts',
            value: '$alertCount',
            color: alertCount > 0 ? AppTheme.danger : AppTheme.primary,
            actionLabel: alertCount > 0 ? 'Open Alerts tab' : null,
            wide: true,
          ),
          const SizedBox(height: 20),
          Text('This week', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...digest.highlights.map(
            (h) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.circle, size: 6),
                  const SizedBox(width: 10),
                  Expanded(child: Text(h)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String? actionLabel;
  final bool wide;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    this.actionLabel,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.black.withValues(alpha: 0.6))),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color)),
            if (actionLabel != null) ...[
              const SizedBox(height: 6),
              Text(actionLabel!, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }
}
