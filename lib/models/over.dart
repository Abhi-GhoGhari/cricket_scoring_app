import 'ball.dart';

class Over {
  final int overNumber;
  final List<Ball> balls;
  int fours;
  int sixes;

  Over({
    required this.overNumber,
    required this.balls,
    this.fours = 0,
    this.sixes = 0,
  });
}
