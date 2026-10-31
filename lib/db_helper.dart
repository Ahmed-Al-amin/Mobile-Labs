import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'models/destination.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) {
      return _db!;
    }

    _db = await openDatabase(
      join(await getDatabasesPath(), 'destinations.db'),
      version: 1,
      onCreate: (database, version) async {
        await database.execute(
          'CREATE TABLE destinations('
          'name TEXT PRIMARY KEY, '
          'capital TEXT, '
          'region TEXT, '
          'population INTEGER, '
          'flagUrl TEXT)',
        );
      },
    );
    return _db!;
  }

  static Future<void> cacheDestinations(
    List<Destination> destinations,
  ) async {
    final database = await db;
    final batch = database.batch();

    for (final destination in destinations) {
      batch.insert(
        'destinations',
        destination.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  static Future<List<Destination>> getCachedDestinations() async {
    final database = await db;
    final maps = await database.query('destinations');
    return maps.map((map) => Destination.fromMap(map)).toList();
  }
}
