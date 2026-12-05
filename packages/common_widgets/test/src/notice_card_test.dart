import 'package:common_widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('buildShouldShowTheTitleAndDetailInTheGivenColors', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const NoticeCard(
          icon: Icons.warning_amber,
          title: 'Nothing is backed up',
          detail: 'Add a folder to start.',
          containerColor: Colors.amber,
          onContainerColor: Colors.brown,
          iconBackgroundColor: Colors.orange,
          iconColor: Colors.white,
        ),
      ),
    );

    final card = tester.widget<Card>(find.byType(Card));
    expect(card.color, Colors.amber);
    final tile = tester.widget<ListTile>(find.byType(ListTile));
    expect(tile.textColor, Colors.brown);
    expect(find.text('Nothing is backed up'), findsOneWidget);
    expect(find.text('Add a folder to start.'), findsOneWidget);
    expect(tile.titleTextStyle?.fontWeight, FontWeight.w600);
    final avatar = tester.widget<ListAvatar>(find.byType(ListAvatar));
    expect(avatar.backgroundColor, Colors.orange);
    expect(avatar.iconColor, Colors.white);
  });

  testWidgets('buildShouldShowTheDetailAsTheTitleIfNoTitleIsGiven', (
    tester,
  ) async {
    // Built at run time, not as a constant, so the constructor itself runs.
    // ignore: prefer_const_constructors
    final card = NoticeCard(
      icon: Icons.info_outline,
      detail: 'Only these folders are backed up.',
      containerColor: Colors.blue.shade50,
      onContainerColor: Colors.blue.shade900,
      iconBackgroundColor: Colors.blue,
      iconColor: Colors.white,
    );
    await tester.pumpWidget(_wrap(card));

    final tile = tester.widget<ListTile>(find.byType(ListTile));
    expect((tile.title! as Text).data, 'Only these folders are backed up.');
    expect(tile.subtitle, isNull);
    expect(tile.titleTextStyle, isNull);
  });
}
