import 'package:flutter/material.dart';

import '../models/match.dart';
import '../models/innings.dart';
import '../models/over.dart';
import '../models/ball.dart';
import '../models/player.dart';

class MatchProvider extends ChangeNotifier {
  // Full match stats
  List<Player> teamABatsmen = [];
  List<Player> teamBBatsmen = [];
  List<Player> teamABowlers = [];
  List<Player> teamBBowlers = [];

  MatchModel? currentMatch;
  Innings? currentInnings;
  bool get isSecondInningsCompleted =>
      currentMatch != null &&
      !currentMatch!.isLive &&
      currentMatch!.isSecondInnings;

  // batting team players (current innings)
  List<Player> battingPlayers = [];
  // bowling team players (current innings)
  List<Player> bowlingPlayers = [];
  // 0 = first team, 1 = second team (UI toggle only)
  int selectedTeamIndex = 0;
  Player striker = Player(name: 'Batsman 1');
  Player nonStriker = Player(name: 'Batsman 2');
  Player currentBowler = Player(name: 'Bowler 1');

  // finished matches history
  final List<MatchModel> matchHistory = [];

  void startNewMatch({
    required String teamA,
    required String teamB,
    required int overs,
  }) {
    currentMatch = MatchModel(
      teamAName: teamA,
      teamBName: teamB,
      oversLimit: overs,
      isLive: true,
    );

    currentInnings = Innings(
      totalRuns: 0,
      wickets: 0,
      oversBowled: 0.0,
      overs: [],
    );
    teamABatsmen = battingPlayers; // first innings batsmen
    teamBBowlers = bowlingPlayers; // first innings bowlers
    teamBBatsmen = []; // will fill in 2nd innings
    teamABowlers = []; // will fill in 2nd innings

    // PlayerSetupScreen ma tame battingPlayers / bowlingPlayers set kari didha hoy.
    if (battingPlayers.isEmpty) {
      battingPlayers = [
        Player(name: 'Batsman 1'),
        Player(name: 'Batsman 2'),
      ];
    }
    if (bowlingPlayers.isEmpty) {
      bowlingPlayers = [
        Player(name: 'Bowler 1'),
      ];
    }

    striker = battingPlayers[0];
    nonStriker =
        battingPlayers.length > 1 ? battingPlayers[1] : battingPlayers[0];
    currentBowler = bowlingPlayers[0];

    notifyListeners();
  }

  void _updateOversBowled() {
    if (currentInnings == null) return;

    int balls = 0;
    for (final over in currentInnings!.overs) {
      balls += over.balls.where((b) => b.type == 'normal').length;
    }

    final int fullOvers = balls ~/ 6;
    final int remainingBalls = balls % 6;

    currentInnings = currentInnings!.copyWith(
      oversBowled: double.parse('$fullOvers.$remainingBalls'),
    );
  }

  bool get isFirstInnings =>
      currentMatch != null && !currentMatch!.isSecondInnings;

  void addBall(
    int runs, {
    bool isWicket = false,
    bool isFour = false,
    bool isSix = false,
    String type = 'normal', // <—
    int extraRuns = 0,
  }) {
    if (currentInnings == null || currentMatch == null) return;
    // ---- Batsman stats (only legal & no-ball runs; wides batsman na ganye) ----
    if (type != 'wide') {
      striker.runs += runs + extraRuns;
      striker.balls += (type == 'normal') ? 1 : 0;

      if (isFour) striker.fours++;
      if (isSix) striker.sixes++;
    }

    // ---- Bowler stats ----
    if (type != 'noball' && type != 'wide') {
      currentBowler.ballsBowled++;
      if (currentBowler.ballsBowled == 6) {
        currentBowler.overs++;
        currentBowler.ballsBowled = 0;
      }
    }

    if (isWicket) {
      currentBowler.wickets++;
      // simple: striker out → new batsman name auto
      // striker = Player(name: 'New Batsman');
      final outIndex = battingPlayers.indexWhere((p) => p.name == striker.name);
      if (outIndex != -1) {
        battingPlayers[outIndex].isOut = true;
      }
    }

    if (currentInnings!.overs.isEmpty) {
      currentInnings!.overs.add(
        Over(overNumber: 1, balls: []),
      );
    }

    Over currentOver = currentInnings!.overs.last;
    // legal balls = sirf normal & wicket balls (wide / noball count na thay)
    final int legalBalls =
        currentOver.balls.where((b) => b.type == 'normal').length;

    if (legalBalls >= 6) {
      nextOver();
      currentOver = currentInnings!.overs.last;
    }

    currentOver.balls.add(
      Ball(
        runs: runs + extraRuns,
        isWicket: isWicket,
        isFour: isFour,
        isSix: isSix,
        type: type,
        extraRuns: extraRuns,
      ),
    );

    int newRuns = currentInnings!.totalRuns + runs + extraRuns;
    int newWickets = currentInnings!.wickets + (isWicket ? 1 : 0);
    // basic strike change (only normal balls)
    if (type == 'normal') {
      if (runs.isOdd) {
        final temp = striker;
        striker = nonStriker;
        nonStriker = temp;
      }

      // over khatam thay to strike change
      final int legalBalls =
          currentOver.balls.where((b) => b.type == 'normal').length;
      if (legalBalls % 6 == 0) {
        final temp = striker;
        striker = nonStriker;
        nonStriker = temp;
      }
    }

    currentInnings = currentInnings!.copyWith(
      totalRuns: newRuns,
      wickets: newWickets,
      overs: currentInnings!.overs,
    );
    if (!isFirstInnings) {
      final int target = currentMatch!.teamAScore + 1;
      if (currentInnings!.totalRuns >= target) {
        completeInnings(); // winner decide + history add
        return; // LiveScoring ma popup trigger thase
      }
    }
    _updateOversBowled();
    notifyListeners();
  }

  void nextOver() {
    if (currentInnings == null || currentMatch == null) return;

    // jo last ball pan 6 thai gai ane total overs limit equal hoy
    if (currentInnings!.overs.length >= currentMatch!.oversLimit &&
        currentInnings!.overs.last.balls.length == 6) {
      completeInnings();
      return;
    }

    final int next = currentInnings!.overs.length + 1;
    currentInnings!.overs.add(
      Over(overNumber: next, balls: []),
    );
    _updateOversBowled();
    notifyListeners();
  }

  void completeInnings() {
    if (currentMatch == null || currentInnings == null) return;
    // Swap roles for second innings
    final List<Player> prevBatting = battingPlayers;
    final List<Player> prevBowling = bowlingPlayers;

    battingPlayers = prevBowling;
    bowlingPlayers = prevBatting;

    // Save for full scorecard
    teamBBatsmen = battingPlayers; // now second-innings batsmen
    teamABowlers = bowlingPlayers; // now second-innings bowlers

    // ---------- FIRST INNINGS FINISH ----------

    if (isFirstInnings) {
      // Team 1 batting result save
      currentMatch = currentMatch!.copyWith(
        isSecondInnings: true,
        teamAScore: currentInnings!.totalRuns,
        teamAWickets: currentInnings!.wickets,
      );

      // Second innings navi innings
      currentInnings = Innings(
        totalRuns: 0,
        wickets: 0,
        oversBowled: 0.0,
        overs: [],
      );

      // ***** IMPORTANT: players swap *****
      // 1st innings batting team -> now bowlers
      // 1st innings bowling team -> now batsmen
      final List<Player> prevBatting = battingPlayers;
      final List<Player> prevBowling = bowlingPlayers;

      battingPlayers = prevBowling; // Team 2 now batting
      bowlingPlayers = prevBatting; // Team 1 now bowling

      // batting stats reset
      for (final p in battingPlayers) {
        p.isOut = false;
        p.runs = 0;
        p.balls = 0;
        p.fours = 0;
        p.sixes = 0;
      }

      // bowling stats reset
      for (final p in bowlingPlayers) {
        p.wickets = 0;
        p.overs = 0;
        p.ballsBowled = 0;
      }

      // new striker / non-striker / bowler for 2nd innings
      striker = battingPlayers[0];
      nonStriker =
          battingPlayers.length > 1 ? battingPlayers[1] : battingPlayers[0];
      currentBowler = bowlingPlayers[0];

      selectedTeamIndex = 1; // UI ma Team B batave
      _updateOversBowled();
      notifyListeners();
      return;
    }

    // ---------- SECOND INNINGS FINISH (RESULT) ----------
    final int aRuns = currentMatch!.teamAScore;
    final int bRuns = currentInnings!.totalRuns;

    String winner;
    if (aRuns > bRuns) {
      winner = currentMatch!.teamAName;
    } else if (bRuns > aRuns) {
      winner = currentMatch!.teamBName;
    } else {
      winner = 'Tie';
    }

    currentMatch = currentMatch!.copyWith(
      isLive: false,
      teamBScore: bRuns,
      teamBWickets: currentInnings!.wickets,
      winner: winner,
      startTime: currentMatch!.startTime ?? DateTime.now(),
    );

    matchHistory.insert(0, currentMatch!);

    _updateOversBowled();
    notifyListeners();
  }

  void selectNewBatsman(Player newBatsman) {
    // make sure marked not out
    newBatsman.isOut = false;

    // update list reference
    final index = battingPlayers.indexWhere((p) => p.name == newBatsman.name);
    if (index != -1) {
      battingPlayers[index] = newBatsman;
    }

    striker = newBatsman;
    notifyListeners();
  }

  void selectNewBowler(Player newBowler) {
    final index = bowlingPlayers.indexWhere((p) => p.name == newBowler.name);
    if (index != -1) {
      bowlingPlayers[index] = newBowler;
    }

    currentBowler = newBowler;
    notifyListeners();
  }

  void toggleSelectedTeam(int index) {
    selectedTeamIndex = index;
    notifyListeners();
  }

  void resetForSuperOver() {
    if (currentMatch == null) return;

    // Match history ma original tied match already add thay gayu hase,
    // have same teams sathe navi 1-over match start kariye.
    currentMatch = MatchModel(
      teamAName: currentMatch!.teamAName,
      teamBName: currentMatch!.teamBName,
      oversLimit: 1, // 1 over super over
      isLive: true,
    );

    currentInnings = Innings(
      totalRuns: 0,
      wickets: 0,
      oversBowled: 0.0,
      overs: [],
    );

    striker = Player(name: 'Batsman 1');
    nonStriker = Player(name: 'Batsman 2');
    currentBowler = Player(name: 'Bowler 1');

    notifyListeners();
  }

  void clearHistory() {
    matchHistory.clear();
    notifyListeners();
  }
}
