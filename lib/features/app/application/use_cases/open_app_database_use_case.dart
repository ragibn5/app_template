/// Opens the app's database, migrating it to the latest version.
abstract interface class OpenAppDatabaseUseCase {
  Future<void> call();
}
