import 'package:cricket_plus_classes/models/player.dart';

class Team {
  final int? id;
  final String name;
  final String shortName;
  final List<Player> players;

  Team({
    this.id,
    required this.name,
    required this.shortName,
    this.players = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'shortName': shortName,
      };

  factory Team.fromMap(Map<String, dynamic> map) => Team(
        id: map['id'],
        name: map['name'],
        shortName: map['shortName'],
      );
}
