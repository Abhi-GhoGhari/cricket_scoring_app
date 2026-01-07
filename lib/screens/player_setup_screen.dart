import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/player.dart';
import '../providers/match_provider.dart';
import 'live_scoring_screen.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({super.key});

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  final List<TextEditingController> battingCtrls =
      List.generate(11, (i) => TextEditingController(text: 'Batsman ${i + 1}'));
  final List<TextEditingController> bowlingCtrls =
      List.generate(11, (i) => TextEditingController(text: 'Bowler ${i + 1}'));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Players Setup'),
        backgroundColor: Colors.green[800],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Batting Team Players',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...List.generate(11, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: TextField(
                  controller: battingCtrls[i],
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Player ${i + 1}',
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[850],
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            const Text(
              'Bowling Team Players',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...List.generate(11, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: TextField(
                  controller: bowlingCtrls[i],
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Player ${i + 1}',
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[850],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  final provider =
                      Provider.of<MatchProvider>(context, listen: false);

                  provider.battingPlayers = battingCtrls
                      .map((c) =>
                          Player(name: c.text.isEmpty ? 'Batsman' : c.text))
                      .toList();

                  provider.bowlingPlayers = bowlingCtrls
                      .map((c) =>
                          Player(name: c.text.isEmpty ? 'Bowler' : c.text))
                      .toList();

                  provider.striker = provider.battingPlayers[0];
                  provider.nonStriker = provider.battingPlayers[1];
                  provider.currentBowler = provider.bowlingPlayers[0];

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LiveScoringScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'START SCORING',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
