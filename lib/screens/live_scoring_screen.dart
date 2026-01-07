import 'package:cricket_plus_classes/screens/player_scorecard_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/player.dart';
import '../providers/match_provider.dart';

class LiveScoringScreen extends StatelessWidget {
  const LiveScoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MatchProvider>(
      builder: (context, provider, _) {
        if (provider.currentMatch == null || provider.currentInnings == null) {
          return Scaffold(
            backgroundColor: Colors.grey[900],
            appBar: AppBar(
              backgroundColor: Colors.green[800],
              title: const Text(
                'Live Scoring',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            body: const Center(
              child: Text('Pehla "New Match" thi match start karo.'),
            ),
          );
        }

        final match = provider.currentMatch!;
        final innings = provider.currentInnings!;
        final overs = innings.overs;
        int legalBallsInCurrentOver = 0;
        if (overs.isNotEmpty) {
          legalBallsInCurrentOver =
              overs.last.balls.where((b) => b.type == 'normal').length;
        }
        final bool overFinished =
            overs.isNotEmpty && legalBallsInCurrentOver == 6;
        final bool firstInningsCompleted = !provider.isFirstInnings;
        final bool secondInningsCompleted = provider.isSecondInningsCompleted;
        final int maxOvers = match.oversLimit;
        // first innings finished? (badhij overs )
        final bool firstInningsAllOversDone = provider.isFirstInnings &&
            innings.overs.length == maxOvers &&
            legalBallsInCurrentOver == 6;
        final bool allOversDone = overs.length == maxOvers && overFinished;

        // 2nd innings complete thai gayi che ane winner available che
        if (provider.isSecondInningsCompleted && match.winner != null) {
          Future.microtask(() {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (ctx) {
                final aRuns = match.teamAScore;
                final aWkts = match.teamAWickets;
                final bRuns = match.teamBScore;
                final bWkts = match.teamBWickets;

                String resultText;
                if (match.winner == 'Tie') {
                  resultText = 'Match tied!\nBoth teams scored $aRuns runs.';
                } else if (match.winner == match.teamAName) {
                  resultText =
                      '${match.teamAName} won by ${aRuns - bRuns} runs.';
                } else {
                  resultText =
                      '${match.teamBName} won by ${10 - bWkts} wickets.';
                }

                return AlertDialog(
                  title: const Text('Match Result'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${match.teamAName}: $aRuns/$aWkts',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${match.teamBName}: $bRuns/$bWkts',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(resultText),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        // tie hoy to super over reset
                        if (match.winner == 'Tie') {
                          Provider.of<MatchProvider>(context, listen: false)
                              .resetForSuperOver();
                        }
                      },
                      child: const Text('OK'),
                    ),
                  ],
                );
              },
            );
          });
        }

        return Scaffold(
          backgroundColor: Colors.grey[900],
          appBar: AppBar(
            backgroundColor: Colors.green[800],
            title: const Text(
              'Live Scoring',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // -------- TOP: Title + score ----------
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green[800],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // SCORE TITLE
                      Text(
                        '${match.teamAName} vs ${match.teamBName}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // MAIN SCORE
                      Text(
                        '${innings.totalRuns}/${innings.wickets}',
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Overs: ${innings.oversBowled.toStringAsFixed(1)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (!provider.isFirstInnings && match.teamAScore > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            'Target: ${match.teamAScore + 1}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                    ],
                  ),
                ),

                // -------- CURRENT OVER BALLS ----------
                if (overs.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[850],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Over: ${overs.last.overNumber}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: overs.last.balls.map((ball) {
                            Color color;
                            String label;

                            if (ball.type == 'wide') {
                              color = Colors.teal;
                              label = 'Wd';
                            } else if (ball.type == 'noball') {
                              color = const Color(0xFFFFC300);
                              label = 'Nb';
                            } else if (ball.isWicket) {
                              color = Colors.red;
                              label = 'W';
                            } else if (ball.isSix) {
                              color = Colors.deepPurple;
                              label = '6';
                            } else if (ball.isFour) {
                              color = Colors.blueAccent;
                              label = '4';
                            } else {
                              color = Colors.grey;
                              label = ball.runs.toString();
                            }

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                // -------- OVER FINISH CARD ----------
                // OVER FINISH CARD
                if (overFinished)
                  Column(
                    children: [
                      // -------- OVER FINISH CARD ----------
                      if (overFinished)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.orange[700],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Over ${overs.last.overNumber} Finish',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Runs: ${overs.last.balls.fold<int>(
                                  0,
                                  (sum, b) => sum + b.runs,
                                )}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                      // ONLY AFTER FULL FIRST INNINGS
                      if (provider.isFirstInnings && allOversDone)
                        Padding(
                          padding: const EdgeInsets.only(top: 12.0),
                          child: ElevatedButton(
                            onPressed: () {
                              Provider.of<MatchProvider>(context, listen: false)
                                  .completeInnings();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[600],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              'Next Team (${match.teamBName})',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                const SizedBox(height: 20),

                // -------- RUN BUTTONS ----------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add Runs',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          _runButton(
                            context,
                            provider,
                            0,
                            'Dot',
                            Colors.grey[700]!,
                            disabled: firstInningsAllOversDone,
                          ),

                          _runButton(context, provider, 1, '1 Run',
                              Colors.green[600]!),
                          _runButton(context, provider, 2, '2 Runs',
                              Colors.green[600]!),
                          _runButton(context, provider, 3, '3 Runs',
                              Colors.green[600]!),
                          _runButton(
                              context, provider, 4, 'FOUR', Colors.blueAccent,
                              isFour: true),
                          _runButton(
                              context, provider, 6, 'SIX', Colors.deepPurple,
                              isSix: true),

                          // WIDE
                          ElevatedButton(
                            onPressed: firstInningsAllOversDone
                                ? null
                                : () {
                                    provider.addBall(
                                      0,
                                      type: 'wide',
                                      extraRuns: 1,
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 22, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: const Text(
                              'WIDE',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          // NO BALL
                          ElevatedButton(
                            onPressed: () async {
                              final runs = await _pickNoBallRuns(context);
                              if (runs == null) return;
                              provider.addBall(
                                runs,
                                type: 'noball',
                                extraRuns: 1, // no-ball extra run
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFFFC300), // golden
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 22, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: const Text(
                              'NO BALL',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          _wicketButton(
                            context,
                            provider,
                            disabled: firstInningsAllOversDone,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // -------- BATSMAN & BOWLER STATS ----------
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[850],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Batsmen',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _playerRow('• ${provider.striker.name}',
                          '${provider.striker.runs} (${provider.striker.balls})  4s: ${provider.striker.fours}  6s: ${provider.striker.sixes}'),
                      _playerRow('  ${provider.nonStriker.name}',
                          '${provider.nonStriker.runs} (${provider.nonStriker.balls})  4s: ${provider.nonStriker.fours}  6s: ${provider.nonStriker.sixes}'),
                      const SizedBox(height: 12),
                      const Text(
                        'Current Bowler',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _playerRow(
                        '• ${provider.currentBowler.name}',
                        '${provider.currentBowler.overs}.${provider.currentBowler.ballsBowled} overs  '
                            'Wkts: ${provider.currentBowler.wickets}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ----- CHANGE BOWLER BUTTON (BOTTOM) -----
                Align(
                  alignment: Alignment.center,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final Player? newBowler =
                          await _showBowlerPicker(context);
                      if (newBowler != null) {
                        Provider.of<MatchProvider>(context, listen: false)
                            .selectNewBowler(newBowler);
                      }
                    },
                    icon: const Icon(
                      Icons.swap_horiz,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Change Bowler',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[700],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PlayerScorecardScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'View Full Scorecard',
                      style: TextStyle(
                        color: Colors.lightBlueAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<int?> _pickNoBallRuns(BuildContext context) async {
    return showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('No ball runs'),
          content: const Text('How many runs did the batsman score? (0-6)'),
          actions: [
            for (int i = 0; i <= 6; i++)
              TextButton(
                onPressed: () => Navigator.pop(ctx, i),
                child: Text('$i'),
              ),
          ],
        );
      },
    );
  }

  Widget _runButton(
    BuildContext context,
    MatchProvider provider,
    int runs,
    String label,
    Color color, {
    bool isFour = false,
    bool isSix = false,
    bool disabled = false,
  }) {
    return ElevatedButton(
      onPressed: disabled
          ? null
          : () {
              provider.addBall(
                runs,
                isFour: isFour,
                isSix: isSix,
              );
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: disabled ? Colors.grey[800] : color,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _wicketButton(
    BuildContext context,
    MatchProvider provider, {
    bool disabled = false,
  }) {
    return ElevatedButton(
      onPressed: disabled
          ? null
          : () async {
              // add wicket ball
              provider.addBall(0, isWicket: true);

              // select new batsman
              final Player? selected = await _showBatsmanPicker(context);
              if (selected != null) {
                Provider.of<MatchProvider>(context, listen: false)
                    .selectNewBatsman(selected);
              }
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: disabled ? Colors.grey[800] : Colors.red,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      child: const Text(
        'WICKET',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Future<Player?> _showBatsmanPicker(BuildContext context) async {
    final provider = Provider.of<MatchProvider>(context, listen: false);
    final String currentStrikerName = provider.striker.name;
    final String currentNonStrikerName = provider.nonStriker.name;

    return showDialog<Player>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Select new batsman'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: provider.battingPlayers.length,
              itemBuilder: (context, index) {
                final p = provider.battingPlayers[index];

                final bool disabled = p.isOut ||
                    p.name == currentStrikerName ||
                    p.name == currentNonStrikerName;

                return ListTile(
                  title: Text(p.name),
                  enabled: !disabled,
                  onTap: disabled ? null : () => Navigator.pop(ctx, p),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<Player?> _showBowlerPicker(BuildContext context) async {
    final provider = Provider.of<MatchProvider>(context, listen: false);
    final String currentBowlerName = provider.currentBowler.name;

    return showDialog<Player>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Select bowler'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: provider.bowlingPlayers.length,
              itemBuilder: (context, index) {
                final p = provider.bowlingPlayers[index];

                final bool disabled = p.name == currentBowlerName;

                return ListTile(
                  title: Text(p.name),
                  enabled: !disabled,
                  onTap: disabled ? null : () => Navigator.pop(ctx, p),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _playerRow(String left, String right) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              left,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            right,
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
