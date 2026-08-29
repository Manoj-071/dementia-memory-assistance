import 'package:flutter/material.dart';
import 'package:smriti/core/theme.dart';
import 'package:smriti/modules/asha/asha_home.dart';
import 'package:smriti/modules/caregiver/caregiver_home.dart';

void main() {
  runApp(const SmritiApp());
}

class SmritiApp extends StatelessWidget {
  const SmritiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smriti',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const RoleSelectScreen(),
    );
  }
}

/// Dev-only entry point for this branch. ASHA/caregiver authenticate normally (JWT)
/// once the login screen is wired to the backend; this picker stands in for that
/// during ASHA + Caregiver module development.
class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Smriti', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text(
                  'SIH26003 — dev role picker',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary, foregroundColor: Colors.white),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AshaHome()),
                    ),
                    icon: const Icon(Icons.groups_rounded),
                    label: const Text('ASHA worker'),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accent, foregroundColor: Colors.white),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const CaregiverHome()),
                    ),
                    icon: const Icon(Icons.favorite_rounded),
                    label: const Text('Caregiver'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
