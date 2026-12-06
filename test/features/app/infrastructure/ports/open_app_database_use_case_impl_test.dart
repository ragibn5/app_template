import 'package:app_database/app_database.dart';
import 'package:app_template/features/app/infrastructure/ports/open_app_database_use_case_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppDatabase extends Mock implements AppDatabase {}

void main() {
  test('callShouldOpenTheAppDatabase', () async {
    final mockAppDatabase = _MockAppDatabase();
    when(mockAppDatabase.open).thenAnswer((_) async {});

    await OpenAppDatabaseUseCaseImpl(mockAppDatabase)();

    verify(mockAppDatabase.open).called(1);
  });
}
