import 'package:flutter/material.dart';

/// Rows that belong together, in a card under an optional label.
///
/// Note:
/// - The label sits above the card, in the primary colour.
/// - Rows are split by dividers that start after the rows' leading avatar.
/// - With no rows, only the label is shown, without an empty card.
class GroupedCard extends StatelessWidget {
  /// The label above the card; `null` for none.
  final String? label;

  final List<Widget> children;

  /// Where the dividers between rows start.
  final double dividerIndent;

  const GroupedCard({
    super.key,
    required this.children,
    this.label,
    this.dividerIndent = 72,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = this.label;
    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        if (children.isNotEmpty)
          Card.filled(
            margin: EdgeInsets.zero,
            color: theme.colorScheme.surfaceContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            // Keeps the rows' tap ripples inside the rounded corners.
            clipBehavior: Clip.antiAlias,
            // Rows reach the card's edges, so their ripples fill it.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) Divider(height: 1, indent: dividerIndent),
                  child,
                ],
              ],
            ),
          ),
      ],
    );
  }
}
