import 'package:flutter/material.dart';
import 'package:smriti/core/theme.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';

/// Async weekly digest — deliberate design for a caregiver checking in occasionally
/// from another city or country, not a live feed they're expected to watch.
class DigestScreen extends StatelessWidget {
  const DigestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final digest = CaregiverRepository.instance.weeklyDigest;

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly digest')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppTheme.primary.withValues(alpha: 0.06),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('This week at a glance', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Text('Sessions attended: ${digest.sessionsAttended}'),
                  Text('Sessions missed: ${digest.sessionsMissed}'),
                  Text('Overall reminder adherence: ${(digest.overallAdherenceRate * 100).round()}%'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Highlights', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...digest.highlights.map(
            (h) => Card(
              child: ListTile(
                leading: const Icon(Icons.check_circle_outline_rounded),
                title: Text(h),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
