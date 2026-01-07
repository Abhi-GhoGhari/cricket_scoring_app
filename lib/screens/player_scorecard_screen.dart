import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/match_provider.dart';
import '../models/player.dart';

class PlayerScorecardScreen extends StatelessWidget {
  const PlayerScorecardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<MatchProvider>(context);
    final batting = provider.battingPlayers;
    final bowling = provider.bowlingPlayers;
    Provider.of<MatchProvider>(context);

    final aBat = provider.teamABatsmen;
    final bBat = provider.teamBBatsmen.isEmpty
        ? provider.teamABatsmen // agar 2nd innings haji na khelay
        : provider.teamBBatsmen;

    final aBowl = provider.teamABowlers.isEmpty
        ? provider.teamBBowlers
        : provider.teamABowlers;
    final bBowl = provider.teamBBowlers;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Players Scorecard'),
        backgroundColor: Colors.green[800],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${provider.currentMatch?.teamAName ?? "Team A"} Batting',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildBattingTable(aBat),
            const SizedBox(height: 24),
            Text(
              '${provider.currentMatch?.teamBName ?? "Team B"} Batting',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildBattingTable(bBat),
            const SizedBox(height: 24),
            Text(
              '${provider.currentMatch?.teamAName ?? "Team A"} Bowling',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildBowlingTable(aBowl),
            const SizedBox(height: 24),
            Text(
              '${provider.currentMatch?.teamBName ?? "Team B"} Bowling',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildBowlingTable(bBowl),
          ],
        ),
      ),
    );
  }

  Widget _buildBattingTable(List<Player> players) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
      ),
      child: DataTable(
        columnSpacing: 12,
        headingRowColor: MaterialStateProperty.all<Color>(Colors.grey[800]!),
        columns: const [
          DataColumn(label: Text('Player')),
          DataColumn(label: Text('R')),
          DataColumn(label: Text('B')),
          DataColumn(label: Text('4s')),
          DataColumn(label: Text('6s')),
        ],
        rows: players
            .map(
              (p) => DataRow(
                cells: [
                  DataCell(Text(p.name)),
                  DataCell(Text(p.runs.toString())),
                  DataCell(Text(p.balls.toString())),
                  DataCell(Text(p.fours.toString())),
                  DataCell(Text(p.sixes.toString())),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildBowlingTable(List<Player> players) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
      ),
      child: DataTable(
        columnSpacing: 12,
        headingRowColor: MaterialStateProperty.all<Color>(Colors.grey[800]!),
        columns: const [
          DataColumn(label: Text('Player')),
          DataColumn(label: Text('Ov')),
          DataColumn(label: Text('Wkts')),
        ],
        rows: players
            .map(
              (p) => DataRow(
                cells: [
                  DataCell(Text(p.name)),
                  DataCell(Text('${p.overs}.${p.ballsBowled}')),
                  DataCell(Text(p.wickets.toString())),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
