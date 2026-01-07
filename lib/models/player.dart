class Player {
  final String name;
  bool isOut;

  int runs;
  int balls;
  int fours;
  int sixes;
  int wickets;
  int overs;
  int ballsBowled;

  Player({
    required this.name,
    this.isOut = false,
    this.runs = 0,
    this.balls = 0,
    this.fours = 0,
    this.sixes = 0,
    this.wickets = 0,
    this.overs = 0,
    this.ballsBowled = 0,
  });
}
