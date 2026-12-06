import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:snacker/snacker.dart';

class _MockNavigatorKey extends Mock implements GlobalKey<NavigatorState> {}

void main() {
  test('showTextSnackShouldThrowIfTheNavigatorIsNotBuilt', () {
    final mockKey = _MockNavigatorKey();
    when(() => mockKey.currentContext).thenReturn(null);

    expect(
      () => RouterNavigatorSnacker(
        mockKey,
      ).showTextSnack(SnackData.info(title: 'test')),
      throwsStateError,
    );
  });

  testWidgets('showTextSnackShouldShowTheSnackIfTheAppUsesTheKey', (
    tester,
  ) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const Scaffold()),
    );

    RouterNavigatorSnacker(
      navigatorKey,
    ).showTextSnack(SnackData.info(title: 'Hello'));
    await tester.pump();

    expect(find.text('Hello'), findsOneWidget);
  });
}
