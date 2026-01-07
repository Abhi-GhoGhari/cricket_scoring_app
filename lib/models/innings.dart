import 'over.dart';

class Innings {
  final int totalRuns;
  final int wickets;
  final double oversBowled; // eg. 10.3
  final List<Over> overs;

  Innings({
    this.totalRuns = 0,
    this.wickets = 0,
    this.oversBowled = 0.0,
    this.overs = const [],
  });

  Innings copyWith({
    int? totalRuns,
    int? wickets,
    double? oversBowled,
    List<Over>? overs,
  }) {
    return Innings(
      totalRuns: totalRuns ?? this.totalRuns,
      wickets: wickets ?? this.wickets,
      oversBowled: oversBowled ?? this.oversBowled,
      overs: overs ?? this.overs,
    );
  }

  int get totalBalls {
    int balls = 0;
    for (final over in overs) {
      balls += over.balls.length;
    }
    return balls;
  }
}
