import 'package:common_widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('buildShouldUseTheGivenColorsIfTheyAreGiven', (tester) async {
    // Built at run time, not as a constant, like an app passing colours.
    final avatar = ListAvatar(
      icon: Icons.sd_card,
      backgroundColor: Colors.green.shade500,
      iconColor: Colors.white,
    );
    await tester.pumpWidget(MaterialApp(home: Center(child: avatar)));

    final circle = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(ListAvatar),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = circle.decoration as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, Colors.green.shade500);
    final icon = tester.widget<Icon>(find.byIcon(Icons.sd_card));
    expect(icon.color, Colors.white);
  });

  testWidgets('buildShouldUseTheSchemeGreysIfNeutral', (tester) async {
    final theme = ThemeData(colorSchemeSeed: Colors.blue);
    // Built at run time, not as a constant, so the constructor itself runs.
    // ignore: prefer_const_constructors
    final neutral = ListAvatar.neutral(icon: Icons.photo);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Center(child: neutral),
      ),
    );

    final circle = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(ListAvatar),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(
      (circle.decoration as BoxDecoration).color,
      theme.colorScheme.surfaceContainerHighest,
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.photo));
    expect(icon.color, theme.colorScheme.onSurfaceVariant);
  });

  testWidgets('buildShouldTakeItsSizeFromTheIconAndPadding', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListAvatar.neutral(key: Key('default'), icon: Icons.photo),
              ListAvatar.neutral(
                key: Key('large'),
                icon: Icons.photo,
                padding: 12,
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('default'))),
      const Size(40, 40),
    );
    expect(tester.getSize(find.byKey(const Key('large'))), const Size(48, 48));
  });
}
