import 'package:flutter/material.dart';
import 'package:smriti/core/theme.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';
import 'package:smriti/modules/caregiver/screens/alerts_screen.dart';
import 'package:smriti/modules/caregiver/screens/reminders_screen.dart';

/// Decision-support, not just charts — every metric here has an action attached.
/// Built for someone checking in occasionally from another city or country.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<void> _refreshAfter(Future<void> Function() navigate) async {
    await navigate();
    if (mounted) setState(() {});
  }

  Future<void> _confirmFlagToAsha() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Flag to ASHA'),
        content: const Text(
          'This lets her ASHA worker know a scheduled session was missed, so she can follow up on the next '
          'visit or outreach round.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Flag it')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Flagged to ASHA')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final digest = CaregiverRepository.instance.weeklyDigest;
    final openAlertCount = CaregiverRepository.instance.alerts.where((a) => !a.reviewed).length;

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
                  actionLabel: digest.sessionsMissed > 0 ? 'Flag to ASHA' : null,
                  onTap: digest.sessionsMissed > 0 ? _confirmFlagToAsha : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  label: 'Reminder adherence',
                  value: '${(digest.overallAdherenceRate * 100).round()}%',
                  color: digest.overallAdherenceRate < 0.7 ? AppTheme.danger : AppTheme.primary,
                  actionLabel: digest.overallAdherenceRate < 0.7 ? 'Review reminders' : null,
                  onTap: digest.overallAdherenceRate < 0.7
                      ? () => _refreshAfter(
                            () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RemindersScreen())),
                          )
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatTile(
            label: 'Active alerts',
            value: '$openAlertCount',
            color: openAlertCount > 0 ? AppTheme.danger : AppTheme.primary,
            actionLabel: openAlertCount > 0 ? 'Open Alerts' : null,
            onTap: openAlertCount > 0
                ? () => _refreshAfter(
                      () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AlertsScreen())),
                    )
                : null,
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
  final VoidCallback? onTap;
  final bool wide;

  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
    this.actionLabel,
    this.onTap,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(actionLabel!, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
                    Icon(Icons.chevron_right_rounded, size: 16, color: color),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
