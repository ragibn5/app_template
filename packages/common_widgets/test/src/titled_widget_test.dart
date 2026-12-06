import 'package:common_widgets/src/titled_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets('Renders title above child', (tester) async {
    await tester.pumpWidget(
      wrap(
        // Not const, so the constructor runs and counts for coverage.
        // ignore: prefer_const_constructors
        TitledWidget(
          title: const Text('Title'),
          titleAlignment: Alignment.topLeft,
          child: const Text('Child'),
        ),
      ),
    );

    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Child'), findsOneWidget);
  });

  testWidgets('Uses default spacing', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TitledWidget(
          title: Text('Title'),
          titleAlignment: Alignment.topLeft,
          child: Text('Child'),
        ),
      ),
    );

    final column = tester.widget<Column>(find.byType(Column));
    expect(column.spacing, 8);
  });

  testWidgets('noSpacing constructor sets spacing to 0', (tester) async {
    await tester.pumpWidget(
      wrap(
        // Not const, so the constructor runs and counts for coverage.
        // ignore: prefer_const_constructors
        TitledWidget.noSpacing(
          title: const Text('Title'),
          titleAlignment: Alignment.topLeft,
          child: const Text('Child'),
        ),
      ),
    );

    final column = tester.widget<Column>(find.byType(Column));
    expect(column.spacing, 0);
  });

  testWidgets('Applies titlePadding and childPadding', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TitledWidget(
          title: Text('Title'),
          titleAlignment: Alignment.topLeft,
          titlePadding: EdgeInsets.all(16),
          childPadding: EdgeInsets.all(8),
          child: Text('Child'),
        ),
      ),
    );

    final paddings = tester.widgetList<Padding>(find.byType(Padding)).toList();
    expect(paddings, hasLength(2));

    expect(paddings[0].padding, const EdgeInsets.all(16));
    expect(paddings[1].padding, const EdgeInsets.all(8));
  });

  testWidgets('buildShouldPutTheTitleBelowAtTheEndIfBottomRight', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const TitledWidget(
          title: Text('Title'),
          titleAlignment: Alignment.bottomRight,
          child: Text('Child'),
        ),
      ),
    );

    final column = tester.widget<Column>(find.byType(Column));
    expect(column.crossAxisAlignment, CrossAxisAlignment.end);
    expect(
      tester.getTopLeft(find.text('Title')).dy,
      greaterThan(tester.getTopLeft(find.text('Child')).dy),
    );
  });

  testWidgets('buildShouldCentreTheTitleAboveIfTopCenter', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TitledWidget(
          title: Text('Title'),
          titleAlignment: Alignment.topCenter,
          child: Text('Child'),
        ),
      ),
    );

    final column = tester.widget<Column>(find.byType(Column));
    expect(column.crossAxisAlignment, CrossAxisAlignment.center);
  });

  testWidgets('buildShouldPutTheTitleOnTheLeftIfCenterLeft', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TitledWidget(
          title: Text('Title'),
          titleAlignment: Alignment.centerLeft,
          child: Text('Child'),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Title')).dx,
      lessThan(tester.getTopLeft(find.text('Child')).dx),
    );
  });

  testWidgets('buildShouldPutTheTitleOnTheRightIfCenterRight', (tester) async {
    await tester.pumpWidget(
      wrap(
        const TitledWidget(
          title: Text('Title'),
          titleAlignment: Alignment.centerRight,
          child: Text('Child'),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.text('Title')).dx,
      greaterThan(tester.getTopLeft(find.text('Child')).dx),
    );
  });
}
