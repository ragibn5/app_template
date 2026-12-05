import 'package:app_database/src/app_database_migration.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the app's SQLite database, migrating it to the latest version,
/// and hands out its handle while it's open.
class AppDatabase {
  final String _filePath;
  final List<AppDatabaseMigration> _migrations;

  Database? _database;

  /// [_migrations] are in order: migration n takes the database from
  /// version n - 1 to version n, so the latest version is their count.
  AppDatabase(this._filePath, this._migrations);

  /// The open database.
  ///
  /// Throws a [StateError] if the database isn't open.
  Database get database {
    final database = _database;
    if (database == null || !database.isOpen) {
      throw StateError('The app database is not open.');
    }
    return database;
  }

  /// Opens the database, running the migrations it hasn't had yet.
  Future<void> open() async {
    _database = await openDatabase(
      _filePath,
      version: _migrations.length,
      onCreate: (database, version) => _migrate(database, 0, version),
      onUpgrade: _migrate,
    );
  }

  Future<void> close() async {
    await _database?.close();
  }

  Future<void> _migrate(Database database, int from, int to) async {
    for (final migration in _migrations.sublist(from, to)) {
      await migration(database);
    }
  }
}
