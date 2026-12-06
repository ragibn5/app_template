import 'package:flutter/material.dart';

/// An icon in a filled circle, such as a list row's leading icon.
///
/// Note:
/// - The circle takes its size from the icon and [padding]: 40 px with the
///   default padding, as in a list row.
/// - A row that shows no state uses [ListAvatar.neutral]: a grey circle. A
///   row that shows a state uses a solid circle in the state's colour, with
///   the icon in its on-colour.
class ListAvatar extends StatelessWidget {
  final IconData icon;

  /// The circle's colour; `null` for the neutral grey.
  final Color? backgroundColor;

  /// The icon's colour; `null` for the neutral one.
  final Color? iconColor;

  /// The space between the icon and the circle's edge.
  final double padding;

  const ListAvatar({
    super.key,
    required this.icon,
    required Color this.backgroundColor,
    required Color this.iconColor,
    this.padding = 8,
  });

  const ListAvatar.neutral({super.key, required this.icon, this.padding = 8})
    : backgroundColor = null,
      iconColor = null;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? scheme.surfaceContainerHighest,
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Icon(
          icon,
          size: 24,
          color: iconColor ?? scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
