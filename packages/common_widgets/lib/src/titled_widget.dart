import 'package:flutter/material.dart';

/// A [child] with a [title] placed beside it.
///
/// Note:
/// [titleAlignment] picks the side the title sits on, and how the two line
/// up:
/// - a top or bottom alignment puts the title above or below the child, and
///   its x lines both up on the left, centre or right;
/// - a centre-left or centre-right alignment puts the title left or right of
///   the child, centred vertically.
class TitledWidget extends StatelessWidget {
  final Widget title;
  final Widget child;

  /// Where the title sits relative to the child; must not be
  /// [Alignment.center], which would put the title on the child.
  final Alignment titleAlignment;

  final double spacing;
  final EdgeInsets titlePadding;
  final EdgeInsets childPadding;

  const TitledWidget({
    super.key,
    required this.title,
    required this.child,
    required this.titleAlignment,
    this.spacing = 8,
    this.titlePadding = EdgeInsets.zero,
    this.childPadding = EdgeInsets.zero,
  });

  const TitledWidget.noSpacing({
    super.key,
    required this.title,
    required this.child,
    required this.titleAlignment,
    this.titlePadding = .zero,
    this.childPadding = .zero,
  }) : spacing = 0;

  @override
  Widget build(BuildContext context) {
    // Checked here: a const constructor can't compare alignments.
    assert(
      titleAlignment.x != 0 || titleAlignment.y != 0,
      'titleAlignment must place the title beside the child',
    );

    final paddedTitle = Padding(padding: titlePadding, child: title);
    final paddedChild = Padding(padding: childPadding, child: child);

    // Alignment is absolute (left and right), not start and end, so both
    // flexes lay out left to right whatever the text direction.
    if (titleAlignment.y != 0) {
      return Column(
        spacing: spacing,
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        crossAxisAlignment: _buildCrossAxisAlignment(titleAlignment.x),
        children: titleAlignment.y < 0
            ? [paddedTitle, paddedChild]
            : [paddedChild, paddedTitle],
      );
    }

    return Row(
      spacing: spacing,
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      children: titleAlignment.x < 0
          ? [paddedTitle, paddedChild]
          : [paddedChild, paddedTitle],
    );
  }

  /// How the title and child line up across a column, from the alignment's
  /// x.
  static CrossAxisAlignment _buildCrossAxisAlignment(double x) {
    if (x < 0) {
      return CrossAxisAlignment.start;
    }
    if (x > 0) {
      return CrossAxisAlignment.end;
    }
    return CrossAxisAlignment.center;
  }
}
