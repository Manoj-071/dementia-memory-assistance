import 'package:flutter/material.dart';
import 'package:smriti/core/theme.dart';
import 'package:smriti/modules/asha/data/asha_repository.dart';

class PatientDetailScreen extends StatelessWidget {
  final String patientId;

  const PatientDetailScreen({super.key, required this.patientId});

  @override
  Widget build(BuildContext context) {
    final repo = AshaRepository.instance;
    final patient = repo.patientById(patientId);
    final responses = repo.responsesForPatient(patientId);

    return Scaffold(
      appBar: AppBar(title: Text(patient.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Baseline', style: TextStyle(fontSize: 15, color: Colors.black.withValues(alpha: 0.6))),
                  const SizedBox(height: 4),
                  const Text(
                    'Captured at onboarding. Later readings are compared against this, not population norms.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (patient.trendFlag != null)
            Card(
              color: AppTheme.danger.withValues(alpha: 0.08),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.flag_rounded, color: AppTheme.danger),
                    const SizedBox(width: 12),
                    Expanded(child: Text(patient.trendFlag!)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text('Recent session history', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (responses.isEmpty)
            const Text('No responses logged yet.')
          else
            ...responses.map(
              (r) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle_outline_rounded),
                title: Text('Round ${r.roundNumber} · ${r.marking.name}'),
                subtitle: Text(r.gameModule),
              ),
            ),
        ],
      ),
    );
  }
}
