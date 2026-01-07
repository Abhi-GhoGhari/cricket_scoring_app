import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/team.dart';
import '../models/player.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'cricket.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE teams(id INTEGER PRIMARY KEY, name TEXT, shortName TEXT)
    ''');
    await db.execute('''
      CREATE TABLE players(id INTEGER PRIMARY KEY, teamId INTEGER, name TEXT, role TEXT)
    ''');
  }

  static Future<int> insertTeam(Team team) async {
    final db = await database;
    return await db.insert('teams', team.toMap());
  }

  static Future<List<Team>> getTeams() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('teams');
    return List.generate(maps.length, (i) => Team.fromMap(maps[i]));
  }
}
