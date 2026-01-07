import 'package:cricket_plus_classes/screens/player_setup_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/match_provider.dart';
import 'live_scoring_screen.dart';

class MatchSetupScreen extends StatefulWidget {
  const MatchSetupScreen({super.key});

  @override
  State<MatchSetupScreen> createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  final TextEditingController _teamAController = TextEditingController();
  final TextEditingController _teamBController = TextEditingController();
  final TextEditingController _oversController =
      TextEditingController(text: '20');
  TimeOfDay? _startTime;

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: now,
    );
    if (picked != null) {
      setState(() => _startTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('New Match Setup'),
        backgroundColor: Colors.green[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _teamAController,
              decoration: const InputDecoration(
                labelText: 'Team A',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _teamBController,
              decoration: const InputDecoration(
                labelText: 'Team B',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Custom overs
            TextField(
              controller: _oversController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Overs (custom)',
                hintText: 'e.g. 5, 10, 20',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Match start time picker
            InkWell(
              onTap: _pickTime,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Match Start Time',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _startTime == null
                          ? 'Select time'
                          : _startTime!.format(context),
                    ),
                    const Icon(Icons.access_time),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                final teamA = _teamAController.text.isEmpty
                    ? 'Team A'
                    : _teamAController.text;
                final teamB = _teamBController.text.isEmpty
                    ? 'Team B'
                    : _teamBController.text;

                final overs = int.tryParse(_oversController.text) ?? 20;

                Provider.of<MatchProvider>(context, listen: false)
                    .startNewMatch(
                  teamA: teamA,
                  teamB: teamB,
                  overs: overs,
                );

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PlayerSetupScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                padding:
                    const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'START MATCH',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
