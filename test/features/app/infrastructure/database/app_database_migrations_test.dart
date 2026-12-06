import 'package:app_database/app_database.dart';
import 'package:app_template/features/app/infrastructure/database/app_database_migrations.dart';
import 'package:app_template/features/user_data/infrastructure/database/constants/user_data_table_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late AppDatabase appDatabase;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    appDatabase = AppDatabase(inMemoryDatabasePath, appDatabaseMigrations);
    await appDatabase.open();
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test('openShouldCreateTheUserDataTableWithItsIdAsPrimaryKey', () async {
    final columns = await appDatabase.database.rawQuery(
      'PRAGMA table_info(${UserDataTableConstants.NAME})',
    );

    expect(
      {for (final column in columns) column['name']: column['pk']},
      {
        UserDataTableConstants.COLUMN_ID: 1,
        UserDataTableConstants.COLUMN_NAME: 0,
      },
    );
  });
}
