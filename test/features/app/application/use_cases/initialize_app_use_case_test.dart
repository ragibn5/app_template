import 'package:analykit/analykit.dart';
import 'package:app_template/features/app/application/use_cases/initialize_app_use_case.dart';
import 'package:app_template/features/app/application/use_cases/open_app_database_use_case.dart';
import 'package:crashlykit/crashlykit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCrashlyticsService extends Mock implements CrashlyticsService {}

class _MockAnalyticsService extends Mock implements AnalyticsService {}

class _MockOpenAppDatabaseUseCase extends Mock
    implements OpenAppDatabaseUseCase {}

void main() {
  late _MockCrashlyticsService mockCrashlytics;
  late _MockAnalyticsService mockAnalytics;
  late _MockOpenAppDatabaseUseCase mockOpenAppDatabase;

  late InitializeAppUseCase sut;

  setUp(() {
    mockCrashlytics = _MockCrashlyticsService();
    mockAnalytics = _MockAnalyticsService();
    mockOpenAppDatabase = _MockOpenAppDatabaseUseCase();

    when(() => mockCrashlytics.initialize()).thenAnswer((_) async {});
    when(() => mockAnalytics.initialize()).thenAnswer((_) async {});
    when(() => mockOpenAppDatabase()).thenAnswer((_) async {});

    sut = InitializeAppUseCase(
      mockCrashlytics,
      mockAnalytics,
      mockOpenAppDatabase,
    );
  });

  test('Should initialize all services in order', () async {
    await sut();

    verifyInOrder([
      () => mockCrashlytics.initialize(),
      () => mockAnalytics.initialize(),
      () => mockOpenAppDatabase(),
    ]);
  });
}
