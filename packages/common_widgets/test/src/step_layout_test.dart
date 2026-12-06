import 'package:common_widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final theme = ThemeData(colorSchemeSeed: Colors.blue);

  Future<void> pump(WidgetTester tester, StepLayout layout) {
    return tester.pumpWidget(MaterialApp(theme: theme, home: layout));
  }

  testWidgets('buildShouldShowTheIconInPrimaryIfNoColorIsGiven', (
    tester,
  ) async {
    // Built at run time, not as a constant, so the constructor itself runs.
    // ignore: prefer_const_constructors
    final layout = StepLayout(
      icon: Icons.verified_user,
      title: 'Permissions',
      description: 'Needed to sync.',
    );
    await pump(tester, layout);

    final icon = tester.widget<Icon>(find.byIcon(Icons.verified_user));
    expect(icon.color, theme.colorScheme.primary);
    expect(icon.size, 64);
    expect(find.text('Permissions'), findsOneWidget);
    expect(find.text('Needed to sync.'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('buildShouldShowTheIconInTheGivenColorIfOneIsGiven', (
    tester,
  ) async {
    await pump(
      tester,
      StepLayout(
        icon: Icons.error_outline,
        iconColor: theme.colorScheme.error,
        title: 'Failed',
        description: 'Something went wrong.',
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(Icons.error_outline));
    expect(icon.color, theme.colorScheme.error);
  });

  testWidgets('buildShouldShowTheContentUnderTheDescriptionIfItIsGiven', (
    tester,
  ) async {
    await pump(
      tester,
      const StepLayout(
        icon: Icons.verified_user,
        title: 'Permissions',
        description: 'Needed to sync.',
        content: Text('Rows'),
      ),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Rows')).dy,
      greaterThan(tester.getBottomLeft(find.text('Needed to sync.')).dy),
    );
  });

  testWidgets('actionShouldCallOnActionIfItIsTapped', (tester) async {
    var taps = 0;
    await pump(
      tester,
      StepLayout(
        icon: Icons.verified_user,
        title: 'Permissions',
        description: 'Needed to sync.',
        actionLabel: 'Continue',
        onAction: () => taps++,
      ),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));

    expect(taps, 1);
  });

  testWidgets('actionShouldBeDisabledIfOnActionIsNull', (tester) async {
    await pump(
      tester,
      const StepLayout(
        icon: Icons.verified_user,
        title: 'Permissions',
        description: 'Needed to sync.',
        actionLabel: 'Continue',
      ),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
