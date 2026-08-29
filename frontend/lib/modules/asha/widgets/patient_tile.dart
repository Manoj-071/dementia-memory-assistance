import 'package:flutter/material.dart';
import 'package:smriti/core/models/patient.dart';
import 'package:smriti/core/theme.dart';

class PatientTile extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const PatientTile({super.key, required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: AppTheme.accent.withValues(alpha: 0.15),
          backgroundImage: patient.photoUrl != null ? NetworkImage(patient.photoUrl!) : null,
          child: patient.photoUrl == null
              ? Text(
                  patient.name.characters.first,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.accent),
                )
              : null,
        ),
        title: Text(patient.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        subtitle: Text(
          patient.trendFlag ??
              (patient.missedSessionCount > 0
                  ? '${patient.missedSessionCount} missed session${patient.missedSessionCount == 1 ? '' : 's'}'
                  : 'On track'),
          style: TextStyle(
            color: patient.trendFlag != null ? AppTheme.danger : Colors.black54,
            fontWeight: patient.trendFlag != null ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
