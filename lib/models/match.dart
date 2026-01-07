class MatchModel {
  final String teamAName;
  final String teamBName;
  final int oversLimit;
  final bool isLive;
  final bool isSecondInnings; // true = 2nd innings
  final int teamAScore; // total runs in match (agg)
  final int teamAWickets;
  final int teamBScore;
  final int teamBWickets;
  final String? winner; // "Team A", "Team B", "Tie", null
  final DateTime? startTime;
  final DateTime? endTime;

  MatchModel({
    required this.teamAName,
    required this.teamBName,
    required this.oversLimit,
    this.isLive = true,
    this.isSecondInnings = false,
    this.teamAScore = 0,
    this.teamAWickets = 0,
    this.teamBScore = 0,
    this.teamBWickets = 0,
    this.winner,
    this.startTime,
    this.endTime,
  });

  MatchModel copyWith({
    bool? isLive,
    bool? isSecondInnings,
    int? teamAScore,
    int? teamAWickets,
    int? teamBScore,
    int? teamBWickets,
    String? winner,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return MatchModel(
      teamAName: teamAName,
      teamBName: teamBName,
      oversLimit: oversLimit,
      isLive: isLive ?? this.isLive,
      isSecondInnings: isSecondInnings ?? this.isSecondInnings,
      teamAScore: teamAScore ?? this.teamAScore,
      teamAWickets: teamAWickets ?? this.teamAWickets,
      teamBScore: teamBScore ?? this.teamBScore,
      teamBWickets: teamBWickets ?? this.teamBWickets,
      winner: winner ?? this.winner,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}
