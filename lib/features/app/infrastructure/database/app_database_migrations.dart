import 'package:app_database/app_database.dart';
import 'package:app_template/features/user_data/infrastructure/database/constants/user_data_table_constants.dart';
import 'package:sqflite/sqflite.dart';

/// The app database's migrations, in order: migration n takes the database
/// from version n - 1 to version n.
///
/// Add new migrations at the end, and never change one that has shipped.
const List<AppDatabaseMigration> appDatabaseMigrations = [_createUserDataTable];

Future<void> _createUserDataTable(Database database) {
  return database.execute('''
    CREATE TABLE ${UserDataTableConstants.NAME} (
      ${UserDataTableConstants.COLUMN_ID} TEXT NOT NULL UNIQUE,
      ${UserDataTableConstants.COLUMN_NAME} TEXT NOT NULL,
      PRIMARY KEY(${UserDataTableConstants.COLUMN_ID})
    );
  ''');
}
