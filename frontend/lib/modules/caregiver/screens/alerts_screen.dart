import 'package:flutter/material.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';
import 'package:smriti/modules/caregiver/widgets/alert_tile.dart';

/// Trend flags only — never phrased as diagnosis. Diagnosis stays with a clinician.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = CaregiverRepository.instance.alerts;

    return Scaffold(
      appBar: AppBar(title: const Text('Alerts')),
      body: alerts.isEmpty
          ? const Center(child: Text('No alerts right now.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => AlertTile(alert: alerts[index]),
            ),
    );
  }
}
