import 'package:flutter/material.dart';
import 'package:smriti/modules/asha/data/asha_repository.dart';
import 'package:smriti/modules/asha/screens/patient_detail_screen.dart';
import 'package:smriti/modules/asha/widgets/patient_tile.dart';

/// Panel 2 of 3. Roster assigned to this ASHA, surfacing trend flags and missed sessions
/// at a glance — never phrased as diagnosis, only "deviation from baseline".
class MyPatientsScreen extends StatelessWidget {
  const MyPatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final patients = AshaRepository.instance.patients;

    return Scaffold(
      appBar: AppBar(title: const Text('My Patients')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: patients.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final patient = patients[index];
          return PatientTile(
            patient: patient,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => PatientDetailScreen(patientId: patient.id)),
            ),
          );
        },
      ),
    );
  }
}
