import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smriti/core/theme.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';

class AlertTile extends StatelessWidget {
  final AlertItem alert;

  const AlertTile({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.danger.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.flag_rounded, color: AppTheme.danger),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(alert.patientName, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(alert.message),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat.yMMMd().add_jm().format(alert.timestamp),
                    style: TextStyle(fontSize: 12, color: Colors.black.withValues(alpha: 0.5)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
