import 'package:flutter/material.dart';
import 'package:smriti/modules/caregiver/data/caregiver_repository.dart';
import 'package:smriti/modules/caregiver/screens/new_reminder_screen.dart';
import 'package:smriti/modules/caregiver/widgets/reminder_card.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  @override
  Widget build(BuildContext context) {
    final reminders = CaregiverRepository.instance.reminders;

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const NewReminderScreen()),
          );
          setState(() {});
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New reminder'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: reminders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => ReminderCard(reminder: reminders[index]),
      ),
    );
  }
}
