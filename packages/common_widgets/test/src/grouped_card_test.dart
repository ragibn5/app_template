import 'package:common_widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('buildShouldShowTheLabelAndSplitRowsIfALabelIsGiven', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const GroupedCard(
          label: 'Privacy',
          dividerIndent: 56,
          children: [Text('One'), Text('Two'), Text('Three')],
        ),
      ),
    );

    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Three'), findsOneWidget);
    final dividers = tester.widgetList<Divider>(find.byType(Divider));
    expect(dividers.length, 2);
    expect(dividers.first.indent, 56);
  });

  testWidgets('buildShouldShowOnlyTheCardIfNoLabelIsGiven', (tester) async {
    // Not const, so the constructor runs and counts for coverage.
    // ignore: prefer_const_constructors
    await tester.pumpWidget(_wrap(GroupedCard(children: const [Text('One')])));

    expect(find.byType(Text), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('buildShouldShowOnlyTheLabelIfThereAreNoRows', (tester) async {
    await tester.pumpWidget(
      _wrap(const GroupedCard(label: 'Folders', children: [])),
    );

    expect(find.text('Folders'), findsOneWidget);
    expect(find.byType(Card), findsNothing);
  });
}
