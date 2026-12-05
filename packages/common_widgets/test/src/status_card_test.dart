import 'package:common_widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

StatusCard _card({String? detail, Widget? note, Widget? action}) {
  return StatusCard(
    icon: Icons.check,
    title: 'Protected',
    detail: detail,
    containerColor: Colors.green.shade50,
    onContainerColor: Colors.green.shade900,
    iconBackgroundColor: Colors.green,
    iconColor: Colors.white,
    note: note,
    action: action,
  );
}

void main() {
  testWidgets('buildShouldShowTheIconTitleAndDetailIfAllAreGiven', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(_card(detail: 'Up to date')));

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Protected'), findsOneWidget);
    expect(find.text('Up to date'), findsOneWidget);
    final card = tester.widget<Card>(find.byType(Card));
    expect(card.color, Colors.green.shade50);
    final avatar = tester.widget<ListAvatar>(find.byType(ListAvatar));
    expect(avatar.backgroundColor, Colors.green);
    expect(avatar.iconColor, Colors.white);
  });

  testWidgets('buildShouldLeaveOutTheDetailAndFooterIfNoneIsGiven', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(_card()));

    expect(find.byType(Text), findsOneWidget);
    expect(find.byType(Expanded), findsOneWidget);
  });

  testWidgets('buildShouldShowTheNoteAndActionIfGiven', (tester) async {
    await tester.pumpWidget(
      _wrap(_card(note: const Text('Next run'), action: const Text('Act'))),
    );

    expect(find.text('Next run'), findsOneWidget);
    expect(find.text('Act'), findsOneWidget);
    final noteStyle = DefaultTextStyle.of(
      tester.element(find.text('Next run')),
    ).style;
    expect(noteStyle.color, Colors.green.shade900);
  });

  testWidgets('buildShouldKeepTheFooterIfOnlyAnActionIsGiven', (tester) async {
    await tester.pumpWidget(_wrap(_card(action: const Text('Act'))));

    expect(find.text('Act'), findsOneWidget);
  });

  testWidgets('actionShouldDrawAnIconButtonInTheColorIfAnIconIsGiven', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        StatusCardAction(
          label: 'Sync now',
          icon: Icons.sync,
          color: Colors.brown,
          onPressed: () => taps++,
        ),
      ),
    );

    await tester.tap(find.text('Sync now'));
    expect(taps, 1);
    expect(find.byIcon(Icons.sync), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(button.style!.foregroundColor!.resolve({}), Colors.brown);
    expect(button.style!.side!.resolve({})!.color, Colors.brown);
  });

  testWidgets('actionShouldDrawATextOnlyButtonIfNoIconIsGiven', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const StatusCardAction(
          label: 'Choose',
          color: Colors.red,
          onPressed: null,
        ),
      ),
    );

    expect(find.text('Choose'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(button.onPressed, isNull);
  });
}
