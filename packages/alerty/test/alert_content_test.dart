import 'package:alerty/alerty.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestAlerty extends Alerty {
  late BuildContext context;

  @override
  BuildContext getCurrentContext() => context;
}

/// Shows [data] as a text alert.
Future<void> _show(WidgetTester tester, AlertData data) async {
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

void main() {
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
}
