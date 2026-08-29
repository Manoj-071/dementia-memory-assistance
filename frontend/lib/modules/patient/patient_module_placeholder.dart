import 'package:flutter/material.dart';

/// Placeholder only — the Patient module (photo-tile login, voice-first prompts, the
/// Flame-based cognitive games) is owned by the other teammate and lands here separately.
/// Kept as a stub so ASHA's "Start session" flow has somewhere to hand off to for now.
class PatientModulePlaceholder extends StatelessWidget {
  const PatientModulePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Patient module')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'This module is being built separately (photo-tile login + cognitive games).\n'
            'This screen is a placeholder so the ASHA/Caregiver flows have somewhere to link to.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
