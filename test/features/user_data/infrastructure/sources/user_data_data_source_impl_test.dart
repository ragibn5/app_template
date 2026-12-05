import 'package:app_database/app_database.dart';
import 'package:app_template/features/user_data/data/models/user_data_dto.dart';
import 'package:app_template/features/user_data/infrastructure/database/constants/user_data_table_constants.dart';
import 'package:app_template/features/user_data/infrastructure/sources/user_data_data_source_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';

class _MockAppDatabase extends Mock implements AppDatabase {}

class _MockDatabase extends Mock implements Database {}

void main() {
  const uid = 'ragib';
  const dto = UserDataDTO(id: uid, name: 'Ragib');
  const idMatches = '${UserDataTableConstants.COLUMN_ID} = ?';

  late _MockDatabase mockDatabase;
  late _MockAppDatabase mockAppDatabase;

  late UserDataDataSourceImpl sut;

  setUp(() {
    mockDatabase = _MockDatabase();
    mockAppDatabase = _MockAppDatabase();

    when(() => mockAppDatabase.database).thenReturn(mockDatabase);

    sut = UserDataDataSourceImpl(mockAppDatabase);
  });

  void stubQuery(List<Map<String, Object?>> rows) {
    when(
      () => mockDatabase.query(
        UserDataTableConstants.NAME,
        where: idMatches,
        whereArgs: [uid],
      ),
    ).thenAnswer((_) async => rows);
  }

  test('getUserDataShouldReturnTheUsersRecordIfFound', () async {
    stubQuery([dto.toJson()]);

    expect(await sut.getUserData(uid), dto);
  });

  test('getUserDataShouldReturnNullIfNotFound', () async {
    stubQuery([]);

    expect(await sut.getUserData(uid), isNull);
  });

  test('setUserDataShouldInsertOrReplaceTheEncodedRecordIfCalled', () async {
    when(
      () => mockDatabase.insert(
        UserDataTableConstants.NAME,
        dto.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      ),
    ).thenAnswer((_) async => 1);

    await sut.setUserData(dto);

    verify(
      () => mockDatabase.insert(
        UserDataTableConstants.NAME,
        dto.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      ),
    ).called(1);
  });

  test('removeUserDataShouldDeleteTheUsersRecordIfCalled', () async {
    when(
      () => mockDatabase.delete(
        UserDataTableConstants.NAME,
        where: idMatches,
        whereArgs: [uid],
      ),
    ).thenAnswer((_) async => 1);

    await sut.removeUserData(uid);

    verify(
      () => mockDatabase.delete(
        UserDataTableConstants.NAME,
        where: idMatches,
        whereArgs: [uid],
      ),
    ).called(1);
  });
}
