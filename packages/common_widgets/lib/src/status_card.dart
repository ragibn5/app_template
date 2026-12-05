import 'package:common_widgets/src/list_avatar.dart';
import 'package:flutter/material.dart';

/// A card telling a state: a large icon, a title and a detail, with an
/// optional footer holding a note and one action.
///
/// Note:
/// - The card takes its colours from the caller, as a state's container and
///   its on-colour, plus a strong colour for the icon's circle.
/// - The title takes one line and the detail at most two, cut with an
///   ellipsis.
/// - Every part takes the height its contents need.
class StatusCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? detail;

  /// The card's background.
  final Color containerColor;

  /// The text and outline colour on [containerColor].
  final Color onContainerColor;

  /// The icon circle's colour, and the icon's colour on it.
  final Color iconBackgroundColor;
  final Color iconColor;

  /// Shown at the start of the footer, such as when the next run is, or a
  /// progress bar.
  final Widget? note;

  /// Shown at the end of the footer, usually a [StatusCardAction].
  final Widget? action;

  const StatusCard({
    super.key,
    required this.icon,
    required this.title,
    required this.containerColor,
    required this.onContainerColor,
    required this.iconBackgroundColor,
    required this.iconColor,
    this.detail,
    this.note,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final detail = this.detail;
    final note = this.note;
    final action = this.action;
    return Card.filled(
      margin: EdgeInsets.zero,
      color: containerColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 16,
              children: [
                ListAvatar(
                  icon: icon,
                  backgroundColor: iconBackgroundColor,
                  iconColor: iconColor,
                  padding: 12,
                ),
                Expanded(
                  child: Column(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.headlineSmall?.copyWith(
                          color: onContainerColor,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: onContainerColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (note != null || action != null)
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: textTheme.labelLarge?.copyWith(
                        color: onContainerColor,
                      ),
                      child: IconTheme.merge(
                        data: IconThemeData(color: onContainerColor, size: 18),
                        child: note ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  ?action,
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// A [StatusCard]'s action: an outlined button drawn in the card's
/// on-colour.
class StatusCardAction extends StatelessWidget {
  final String label;
  final IconData? icon;

  /// The card's on-colour, for the label, icon and outline.
  final Color color;

  /// Called when tapped; `null` shows the button disabled.
  final VoidCallback? onPressed;

  const StatusCardAction({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: color,
      side: BorderSide(color: color),
    );
    final icon = this.icon;
    if (icon == null) {
      return OutlinedButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
