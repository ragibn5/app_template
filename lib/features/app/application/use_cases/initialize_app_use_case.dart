import 'package:analykit/analykit.dart';
import 'package:app_template/features/app/application/use_cases/open_app_database_use_case.dart';
import 'package:crashlykit/crashlykit.dart';

/// Initializes the app.
class InitializeAppUseCase {
  final CrashlyticsService _crashlyticsService;
  final AnalyticsService _analyticsService;
  final OpenAppDatabaseUseCase _openAppDatabase;

  InitializeAppUseCase(
    this._crashlyticsService,
    this._analyticsService,
    this._openAppDatabase,
  );

  Future<void> call() async {
    await _crashlyticsService.initialize();
    await _analyticsService.initialize();
    await _openAppDatabase();
  }
}
