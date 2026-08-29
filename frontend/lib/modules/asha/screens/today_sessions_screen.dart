import 'package:flutter/material.dart';
import 'package:smriti/core/models/session.dart';
import 'package:smriti/modules/asha/data/asha_repository.dart';
import 'package:smriti/modules/asha/screens/new_session_screen.dart';
import 'package:smriti/modules/asha/screens/session_detail_screen.dart';
import 'package:smriti/modules/asha/widgets/session_card.dart';

/// Panel 1 of 3. Shows both group and solo/outreach sessions — group is the default,
/// core delivery mechanism; solo/outreach is the exception, not a separate primary flow.
class TodaySessionsScreen extends StatefulWidget {
  const TodaySessionsScreen({super.key});

  @override
  State<TodaySessionsScreen> createState() => _TodaySessionsScreenState();
}

class _TodaySessionsScreenState extends State<TodaySessionsScreen> {
  final _repo = AshaRepository.instance;

  @override
  Widget build(BuildContext context) {
    final sessions = _repo.sessionsToday;

    return Scaffold(
      appBar: AppBar(title: const Text("Today's Sessions")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const NewSessionScreen()),
          );
          setState(() {});
          if (created == true && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Session scheduled')));
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New session'),
      ),
      body: sessions.isEmpty
          ? const Center(child: Text('No sessions scheduled for today.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sessions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final session = sessions[index];
                return SessionCard(
                  session: session,
                  patientCount: session.patientIds.length,
                  onStart: () async {
                    if (session.status == SessionStatus.scheduled) {
                      await _repo.startSession(session.id);
                    }
                    if (!context.mounted) return;
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SessionDetailScreen(sessionId: session.id)),
                    );
                    setState(() {});
                  },
                );
              },
            ),
    );
  }
}
