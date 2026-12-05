import 'package:alerty/alerty.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestAlerty extends Alerty {
  late BuildContext context;

  @override
  BuildContext getCurrentContext() => context;
}

/// Shows [data] as a text alert, and gives its dialog.
Future<AlertDialog> _show(WidgetTester tester, AlertData data) async {
  final alerty = _TestAlerty();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          alerty.context = context;
          return ElevatedButton(
            onPressed: () => alerty.showTextAlert<void>(data, []),
            child: const Text('Show'),
          );
        },
      ),
    ),
  );
  await tester.tap(find.text('Show'));
  await tester.pumpAndSettle();
  return tester.widget<AlertDialog>(find.byType(AlertDialog));
}

Color? _iconColor(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color;

void main() {
  final scheme = ThemeData().colorScheme;

  testWidgets('showTextAlertShouldDrawWarningsInTheDialogsColorIfAWarning', (
    tester,
  ) async {
    await _show(
      tester,
      AlertData.warning(title: 'T', message: const .plain('M')),
    );

    expect(_iconColor(tester, Icons.warning_amber), isNull);
  });

  testWidgets('showTextAlertShouldDrawErrorsInTheErrorColorIfAnError', (
    tester,
  ) async {
    await _show(
      tester,
      AlertData.error(title: 'T', message: const .plain('M')),
    );

    expect(_iconColor(tester, Icons.error_outline), scheme.error);
    expect(tester.widget<Icon>(find.byIcon(Icons.error_outline)).size, 32);
  });

  testWidgets('showTextAlertShouldDrawAGivenIconInTheDialogsColorIfInfo', (
    tester,
  ) async {
    await _show(
      tester,
      AlertData.info(
        title: 'T',
        message: const .plain('M'),
        icon: Icons.lock_outline,
      ),
    );

    expect(_iconColor(tester, Icons.lock_outline), isNull);
  });

  testWidgets('showTextAlertShouldKeepMaterialsActionsPaddingIfNotOverridden', (
    tester,
  ) async {
    final dialog = await _show(
      tester,
      AlertData.info(title: 'T', message: const .plain('M')),
    );

    expect(dialog.actionsPadding, isNull);
  });

  testWidgets(
    'showTextAlertShouldDrawTheWarningIconInTheErrorColorIfDestructive',
    (tester) async {
      await _show(
        tester,
        AlertData.destructive(title: 'T', message: const .plain('M')),
      );

      expect(_iconColor(tester, Icons.warning_amber), scheme.error);
    },
  );

  testWidgets('showTextAlertShouldDrawTheGivenIconIfTheAlertHasOne', (
    tester,
  ) async {
    await _show(
      tester,
      AlertData.destructive(
        title: 'T',
        message: const .plain('M'),
        icon: Icons.delete_forever_outlined,
      ),
    );

    expect(_iconColor(tester, Icons.delete_forever_outlined), scheme.error);
  });

  testWidgets('actionShouldBeDrawnInTheErrorColorIfDestructive', (
    tester,
  ) async {
    final alerty = _TestAlerty();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            alerty.context = context;
            return ElevatedButton(
              onPressed: () => alerty.showTextAlert<void>(
                AlertData.destructive(title: 'T', message: const .plain('M')),
                [
                  CloseAction(title: 'Cancel'),
                  CloseAction(title: 'Delete', isDestructive: true),
                ],
              ),
              child: const Text('Show'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    Color? colorOf(String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.color;
    expect(colorOf('Delete'), scheme.error);
    expect(colorOf('Cancel'), isNot(scheme.error));
  });
}
