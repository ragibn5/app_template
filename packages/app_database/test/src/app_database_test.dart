import 'dart:io';

import 'package:app_database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory directory;
  late String filePath;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    directory = Directory.systemTemp.createTempSync('app_database_test');
    filePath = '${directory.path}/app.db';
  });

  tearDown(() => directory.deleteSync(recursive: true));

  Future<void> createTable(Database database, String name) =>
      database.execute('CREATE TABLE $name (id INTEGER PRIMARY KEY)');

  Future<List<String>> getTableNames(Database database) async {
    final rows = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    return [for (final row in rows) row['name']! as String];
  }

  test('databaseShouldThrowIfNotOpen', () {
    expect(() => AppDatabase(filePath, const []).database, throwsStateError);
  });

  test('openShouldRunEveryMigrationOnANewDatabase', () async {
    final appDatabase = AppDatabase(filePath, [
      (database) => createTable(database, 'first'),
      (database) => createTable(database, 'second'),
    ]);

    await appDatabase.open();

    expect(await getTableNames(appDatabase.database), ['first', 'second']);
    expect(await appDatabase.database.getVersion(), 2);
    await appDatabase.close();
  });

  test('openShouldRunOnlyTheNewMigrationsOnAnOlderDatabase', () async {
    final oldDatabase = AppDatabase(filePath, [
      (database) => createTable(database, 'first'),
    ]);
    await oldDatabase.open();
    await oldDatabase.close();
    final newDatabase = AppDatabase(filePath, [
      (database) => createTable(database, 'first'),
      (database) => createTable(database, 'second'),
    ]);

    await newDatabase.open();

    expect(await getTableNames(newDatabase.database), ['first', 'second']);
    expect(await newDatabase.database.getVersion(), 2);
    await newDatabase.close();
  });

  test('databaseShouldThrowAfterClose', () async {
    final appDatabase = AppDatabase(filePath, [
      (database) => createTable(database, 'first'),
    ]);
    await appDatabase.open();

    await appDatabase.close();

    expect(() => appDatabase.database, throwsStateError);
  });
}
