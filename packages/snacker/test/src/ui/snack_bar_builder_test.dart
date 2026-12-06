import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snacker/snacker.dart';

void main() {
  const builder = DefaultSnackBarBuilder();

  /// Shows [data]'s snack bar on a page.
  Future<void> show(WidgetTester tester, SnackData data) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .showSnackBar(builder.buildSnackBar(data));
    await tester.pump();
  }

  test('buildSnackBarShouldTakeTheDurationAndPaddingAndTypesColor', () {
    final snackBar = builder.buildSnackBar(
      SnackData.error(title: 'T', duration: const Duration(seconds: 5)),
    );

    expect(snackBar.duration, const Duration(seconds: 5));
    expect(snackBar.backgroundColor, const Color(0xFFF44336));
    expect(snackBar.padding, const EdgeInsets.all(16));
  });

  test('buildSnackBarShouldPutTheIconBeforeTheContent', () {
    final row =
        builder.buildSnackBar(SnackData.info(title: 'T')).content as Row;

    expect(row.children.first, isA<Icon>());
    expect(row.children.last, isA<Expanded>());
  });

  test('buildSnackActionShouldReturnNullIfTheSnackHasNoAction', () {
    expect(builder.buildSnackAction(SnackData.info(title: 'T')), isNull);
  });

  test('buildSnackActionShouldBeAWhiteButtonCallingTheActionIfGiven', () {
    var pressed = 0;
    final action = builder.buildSnackAction(
      SnackData.warning(
        title: 'T',
        action: SnackAction(label: 'Undo', onPressed: () => pressed++),
      ),
    )!;

    action.onPressed();

    expect(action.label, 'Undo');
    expect(action.textColor, Colors.white);
    expect(pressed, 1);
  });

  test('buildSnackIconShouldBeAWhiteFilledIconOfEachType', () {
    final icons = {
      SnackData.info(title: ''): Icons.info,
      SnackData.success(title: ''): Icons.check_circle,
      SnackData.warning(title: ''): Icons.warning,
      SnackData.error(title: ''): Icons.error,
    };
    for (final MapEntry(key: data, value: icon) in icons.entries) {
      final built = builder.buildSnackIcon(data);

      expect(built.icon, icon);
      expect(built.size, 28);
      expect(built.color, Colors.white);
    }
  });

  testWidgets('buildSnackContentShouldShowTheTitleOnOneLineIfAlone', (
    tester,
  ) async {
    await show(tester, SnackData.info(title: 'Title'));

    final title = tester.widget<Text>(find.text('Title'));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(title.style?.color, Colors.white);
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('buildSnackContentShouldShowTheDescriptionUnderTheTitle', (
    tester,
  ) async {
    await show(
      tester,
      SnackData.info(title: 'Title', description: 'More about it'),
    );

    final description = tester.widget<Text>(find.text('More about it'));
    expect(description.maxLines, isNull);
    expect(description.style?.color, Colors.white);
    expect(
      tester.getTopLeft(find.text('More about it')).dy,
      greaterThan(tester.getTopLeft(find.text('Title')).dy),
    );
  });

  test('getSnackBarBackgroundColorShouldReturnTheColorOfEachType', () {
    expect(
      builder.getSnackBarBackgroundColor(SnackType.INFO),
      const Color(0xFF2196F3),
    );
    expect(
      builder.getSnackBarBackgroundColor(SnackType.SUCCESS),
      const Color(0xFF4CAF50),
    );
    expect(
      builder.getSnackBarBackgroundColor(SnackType.WARNING),
      const Color(0xFFFF9800),
    );
    expect(
      builder.getSnackBarBackgroundColor(SnackType.ERROR),
      const Color(0xFFF44336),
    );
  });
}
