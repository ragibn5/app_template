import 'package:app_database/app_database.dart';
import 'package:app_template/features/app/application/use_cases/open_app_database_use_case.dart';

class OpenAppDatabaseUseCaseImpl implements OpenAppDatabaseUseCase {
  final AppDatabase _appDatabase;

  OpenAppDatabaseUseCaseImpl(this._appDatabase);

  @override
  Future<void> call() {
    return _appDatabase.open();
  }
}
