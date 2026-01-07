class Ball {
  final int runs; // scoreboard ma add thava vala total runs
  final bool isWicket;
  final bool isFour;
  final bool isSix;
  final String type; // normal, wide, noball
  final int extraRuns; // wides / no-balls extra

  Ball({
    this.runs = 0,
    this.isWicket = false,
    this.isFour = false,
    this.isSix = false,
    this.type = 'normal',
    this.extraRuns = 0,
  });
}
