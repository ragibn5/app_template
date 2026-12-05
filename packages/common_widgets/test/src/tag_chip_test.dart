import 'package:common_widgets/common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('buildShouldShowTheLabelInTheSecondaryContainerColors', (
    tester,
  ) async {
    final theme = ThemeData(colorSchemeSeed: Colors.blue);
    // Built at run time, not as a constant, so the constructor itself runs.
    // ignore: prefer_const_constructors
    final chip = TagChip(label: 'Pro');
    await tester.pumpWidget(MaterialApp(theme: theme, home: chip));

    final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox).first);
    expect(
      (box.decoration as BoxDecoration).color,
      theme.colorScheme.secondaryContainer,
    );
    final text = tester.widget<Text>(find.text('Pro'));
    expect(text.style?.color, theme.colorScheme.onSecondaryContainer);
  });
}
