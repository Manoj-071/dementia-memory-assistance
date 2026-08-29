import 'package:flutter/material.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';
import 'package:smriti/modules/caregiver/widgets/alert_tile.dart';

/// Trend flags only — never phrased as diagnosis. Diagnosis stays with a clinician.
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  Widget build(BuildContext context) {
    final repo = CaregiverRepository.instance;
    // Unreviewed first, most recent within each group first.
    final alerts = [...repo.alerts]
      ..sort((a, b) {
        if (a.reviewed != b.reviewed) return a.reviewed ? 1 : -1;
        return b.timestamp.compareTo(a.timestamp);
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: alerts.isEmpty
          ? const Center(child: Text('No alerts right now.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => AlertTile(
                alert: alerts[index],
                onReviewed: () async {
                  await repo.markAlertReviewed(alerts[index].id);
                  setState(() {});
                },
              ),
            ),
    );
  }
}
