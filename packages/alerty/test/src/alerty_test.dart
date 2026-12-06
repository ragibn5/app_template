// Test names read best kept whole on one line.
// ignore_for_file: lines_longer_than_80_chars

import 'dart:async';

import 'package:alerty/alerty.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A concrete [Alerty] that delegates context resolution to a settable
/// field so test code can inject any [BuildContext].
class _TestAlerty extends Alerty {
  BuildContext? _context;

  // A test-only hook, clearer as a method than as a setter.
  // ignore: use_setters_to_change_properties
  void provideContext(BuildContext context) => _context = context;

  @override
  BuildContext getCurrentContext() {
    final ctx = _context;
    if (ctx == null) throw StateError('No context set');
    return ctx;
  }
}

class _CustomTitleAlerty extends _TestAlerty {
  @override
  Widget? buildAlertTitle(AlertData data) {
    return const Text('Overridden Title');
  }
}

class _CustomIconAlerty extends _TestAlerty {
  @override
  Widget? buildAlertIcon(AlertData data) {
    return const Icon(Icons.star);
  }
}

class _CustomContentAlerty extends _TestAlerty {
  @override
  Widget? buildAlertContent(AlertData data) {
    return const Text('Overridden Content');
  }
}

class _CustomButtonAlerty extends _TestAlerty {
  @override
  Widget buildActionButton(
    String title,
    void Function() onTap, {
    bool isDestructive = false,
  }) {
    return TextButton(onPressed: onTap, child: const Text('Custom Button'));
  }
}

class _FullOverrideAlerty extends _TestAlerty {
  @override
  Widget buildAlertDialog(AlertData alertData, List<Widget> actionButtons) {
    return AlertDialog(
      title: const Text('Full Override'),
      content: Text(alertData.message.plainText),
      actions: actionButtons,
    );
  }
}

/// Shows [data] as a text alert, and gives its dialog.
Future<AlertDialog> _show(WidgetTester tester, AlertData data) async {
  final alerty = _TestAlerty();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          alerty.provideContext(context);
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

/// The message's text in the dialog: the rich text that holds [text].
Finder _messageText(String text) => find.descendant(
  of: find.byType(AlertDialog),
  matching: find.byWidgetPredicate(
    (widget) => widget is RichText && widget.text.toPlainText().contains(text),
  ),
);

/// The style each piece of text in the dialog's message ends up with, from
/// the dialog's own text style down through the message's spans.
Map<String, TextStyle> _effectiveStyles(WidgetTester tester) {
  final content = _messageText('Plain');
  final styles = <String, TextStyle>{};
  for (final element in content.evaluate()) {
    final richText = element.widget as RichText;
    final base = DefaultTextStyle.of(element).style;
    void visit(InlineSpan span, TextStyle inherited) {
      final style = inherited.merge(span.style);
      if (span is TextSpan) {
        final text = span.text?.trim();
        if (text != null && text.isNotEmpty) {
          styles[text] = style;
        }
        for (final child in span.children ?? const <InlineSpan>[]) {
          visit(child, style);
        }
      }
    }

    visit(richText.text, base);
  }
  return styles;
}

Color? _iconColor(WidgetTester tester, IconData icon) =>
    tester.widget<Icon>(find.byIcon(icon)).color;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('showTextAlert', () {
    testWidgets('Throws StateError when no context is available', (
      tester,
    ) async {
      final alerty = _TestAlerty();

      expect(
        () => alerty.showTextAlert(
          AlertData.error(title: 'Title', message: const .plain('Message')),
          [],
        ),
        throwsA(isA<StateError>()),
      );
    });

    testWidgets('Displays default AlertDialog with all components', (
      tester,
    ) async {
      final alerty = _TestAlerty();
      final data = AlertData.error(
        title: 'Test Title',
        message: const .plain('Test Message'),
      );
      final actions = <AlertAction<Object?>>[
        CloseAction<Object?>(title: 'Close'),
        PromptAction<Object?>(title: 'Continue', onTap: () => true),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, actions),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('Test Title'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Test Message'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('Tapping CloseAction dismisses the dialog', (tester) async {
      final alerty = _TestAlerty();
      final data = AlertData.error(
        title: 'Title',
        message: const .plain('Message'),
      );
      final actions = [CloseAction<Never>(title: 'Dismiss')];

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, actions),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Completing dismissWhen closes the open dialog with no value', (
      tester,
    ) async {
      final alerty = _TestAlerty();
      final data = AlertData.info(
        title: 'Title',
        message: const .plain('Message'),
      );
      final dismiss = Completer<void>();
      Future<bool?>? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => result = alerty.showTextAlert(data, [
                  CloseAction(title: 'Yes', closingValue: true),
                ], dismissWhen: dismiss.future),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      dismiss.complete();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(await result, isNull);
    });

    testWidgets('Completing dismissWhen after an action changes nothing', (
      tester,
    ) async {
      final alerty = _TestAlerty();
      final data = AlertData.info(
        title: 'Title',
        message: const .plain('Message'),
      );
      final dismiss = Completer<void>();
      Future<bool?>? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => result = alerty.showTextAlert(data, [
                  CloseAction(title: 'Yes', closingValue: true),
                ], dismissWhen: dismiss.future),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();
      dismiss.complete();
      await tester.pumpAndSettle();

      expect(find.text('Show'), findsOneWidget);
      expect(await result, isTrue);
    });

    testWidgets('PromptAction fires onTap callback', (tester) async {
      final alerty = _TestAlerty();
      var tapped = false;
      final data = AlertData.prompt(
        title: 'Prompt',
        message: const .plain('Continue?'),
      );
      final actions = [
        PromptAction<Object?>(
          title: 'Yes',
          onTap: () {
            tapped = true;
            return null;
          },
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, actions),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });
  });

  group('Alert type icons', () {
    testWidgets('INFO shows no icon', (tester) async {
      final alerty = _TestAlerty();
      final data = AlertData.info(
        title: 'Info',
        message: const .plain('Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
    });

    testWidgets('SUCCESS shows no icon', (tester) async {
      final alerty = _TestAlerty();
      final data = AlertData.success(
        title: 'Success',
        message: const .plain('Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
    });

    testWidgets('WARNING shows warning icon', (tester) async {
      final alerty = _TestAlerty();
      final data = AlertData.warning(
        title: 'Warning',
        message: const .plain('Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.warning_amber), findsOneWidget);
    });

    testWidgets('ERROR shows error icon', (tester) async {
      final alerty = _TestAlerty();
      final data = AlertData.error(
        title: 'Error',
        message: const .plain('Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('PROMPT shows no icon', (tester) async {
      final alerty = _TestAlerty();
      final data = AlertData.prompt(
        title: 'Prompt',
        message: const .plain('Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
    });
  });

  group('Component overrides', () {
    testWidgets('buildAlertTitle override replaces title widget', (
      tester,
    ) async {
      final alerty = _CustomTitleAlerty();
      final data = AlertData.info(
        title: 'Original Title',
        message: const .plain('Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('Overridden Title'), findsOneWidget);
      expect(find.text('Original Title'), findsNothing);
    });

    testWidgets('buildAlertIcon override replaces icon widget', (tester) async {
      final alerty = _CustomIconAlerty();
      final data = AlertData.info(
        title: 'Title',
        message: const .plain('Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsNothing);
    });

    testWidgets('buildAlertContent override replaces content widget', (
      tester,
    ) async {
      final alerty = _CustomContentAlerty();
      final data = AlertData.info(
        title: 'Title',
        message: const .plain('Original Message'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, []),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('Overridden Content'), findsOneWidget);
      expect(find.text('Original Message'), findsNothing);
    });

    testWidgets('buildActionButton override replaces button widget', (
      tester,
    ) async {
      final alerty = _CustomButtonAlerty();
      final data = AlertData.info(
        title: 'Title',
        message: const .plain('Message'),
      );
      final actions = [CloseAction<Never>(title: 'Close')];

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, actions),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('Custom Button'), findsOneWidget);
      expect(find.text('Close'), findsNothing);
    });
  });

  group('Full dialog override', () {
    testWidgets('buildAlertDialog override replaces entire dialog', (
      tester,
    ) async {
      final alerty = _FullOverrideAlerty();
      final data = AlertData.error(
        title: 'Original Title',
        message: const .plain('Original Message'),
      );
      final actions = [CloseAction<Never>(title: 'Close')];

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              alerty.provideContext(context);
              return ElevatedButton(
                onPressed: () => alerty.showTextAlert(data, actions),
                child: const Text('Show'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(find.text('Full Override'), findsOneWidget);
      expect(find.text('Original Message'), findsOneWidget);
      expect(find.text('Original Title'), findsNothing);
    });
  });

  testWidgets('actionShouldThrowStateErrorIfTheNavigatorCannotPopTheAlert', (
    tester,
  ) async {
    final alerty = _TestAlerty();
    final data = AlertData.error(
      title: 'Title',
      message: const .plain('Message'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            alerty.provideContext(context);
            return ElevatedButton(
              onPressed: () => alerty.showTextAlert(data, [
                CloseAction<Never>(title: 'Dismiss'),
              ]),
              child: const Text('Show'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();

    // Close the alert some other way, then run the action while the alert is
    // still animating out: the navigator has nothing left to pop.
    final dismiss = tester
        .widget<TextButton>(find.widgetWithText(TextButton, 'Dismiss'))
        .onPressed!;
    Navigator.of(tester.element(find.byType(AlertDialog))).pop();
    await tester.pump();

    expect(dismiss, throwsA(isA<StateError>()));
  });

  group('buildAlertContent', () {
    testWidgets('showTextAlertShouldShowAPlainMessageAsItIs', (tester) async {
      await _show(
        tester,
        AlertData.info(title: 'T', message: const .plain('<b>not bold</b>')),
      );

      expect(find.text('<b>not bold</b>'), findsOneWidget);
    });

    testWidgets('showTextAlertShouldStyleOnlyTheTaggedPartsOfAnHtmlMessage', (
      tester,
    ) async {
      await _show(
        tester,
        AlertData.info(
          title: 'T',
          message: const .html(
            'Plain <span style="color: #00FF00; font-style: italic">'
            'green</span> end',
          ),
        ),
      );
      final dialogStyle = DefaultTextStyle.of(
        tester.element(_messageText('Plain')),
      ).style;

      final styles = _effectiveStyles(tester);

      expect(styles['green']?.color, const Color(0xFF00FF00));
      expect(styles['green']?.fontStyle, FontStyle.italic);
      expect(styles['green']?.fontSize, dialogStyle.fontSize);
      expect(styles['Plain']?.color, dialogStyle.color);
      expect(styles['Plain']?.fontStyle, isNot(FontStyle.italic));
    });

    testWidgets('showTextAlertShouldAddNoPaddingAroundAnHtmlMessage', (
      tester,
    ) async {
      await _show(
        tester,
        AlertData.info(title: 'T', message: const .plain('Plain end')),
      );
      final plainRect = tester.getRect(_messageText('Plain end'));
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await _show(
        tester,
        AlertData.info(title: 'T', message: const .html('Plain <b></b>end')),
      );

      expect(tester.getRect(_messageText('Plain')), plainRect);
    });
  });

  group('buildAlertIcon', () {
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

    testWidgets(
      'showTextAlertShouldKeepMaterialsActionsPaddingIfNotOverridden',
      (tester) async {
        final dialog = await _show(
          tester,
          AlertData.info(title: 'T', message: const .plain('M')),
        );

        expect(dialog.actionsPadding, isNull);
      },
    );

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
              alerty.provideContext(context);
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
  });
}
