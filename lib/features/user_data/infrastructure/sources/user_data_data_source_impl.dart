import 'package:app_database/app_database.dart';
import 'package:app_template/features/user_data/data/models/user_data_dto.dart';
import 'package:app_template/features/user_data/data/sources/user_data_data_source.dart';
import 'package:app_template/features/user_data/infrastructure/database/constants/user_data_table_constants.dart';
import 'package:sqflite/sqflite.dart';

class UserDataDataSourceImpl implements UserDataDataSource {
  static const _idMatches = '${UserDataTableConstants.COLUMN_ID} = ?';

  final AppDatabase _appDatabase;

  UserDataDataSourceImpl(this._appDatabase);

  @override
  Future<UserDataDTO?> getUserData(String userId) async {
    final rows = await _appDatabase.database.query(
      UserDataTableConstants.NAME,
      where: _idMatches,
      whereArgs: [userId],
    );
    return rows.isEmpty ? null : UserDataDTO.fromJson(rows.first);
  }

  @override
  Future<void> setUserData(UserDataDTO entity) async {
    await _appDatabase.database.insert(
      UserDataTableConstants.NAME,
      entity.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> removeUserData(String userId) async {
    await _appDatabase.database.delete(
      UserDataTableConstants.NAME,
      where: _idMatches,
      whereArgs: [userId],
    );
  }
}
