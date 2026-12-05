import 'package:common_widgets/src/list_avatar.dart';
import 'package:flutter/material.dart';

/// A notice in its own card, tinted in a state's colours: an avatar in the
/// state's strong colour, and a [detail] under an optional [title], set in
/// a stronger weight.
///
/// Note:
/// It's shaped as a [ListTile] in a card, as the rows of a grouped card,
/// so it sits among them as one of their kind.
class NoticeCard extends StatelessWidget {
  final IconData icon;
  final String? title;
  final String detail;
  final Color containerColor;
  final Color onContainerColor;
  final Color iconColor;
  final Color iconBackgroundColor;

  const NoticeCard({
    super.key,
    required this.icon,
    required this.detail,
    required this.containerColor,
    required this.onContainerColor,
    required this.iconBackgroundColor,
    required this.iconColor,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    return Card.filled(
      margin: EdgeInsets.zero,
      color: containerColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        // A little more room than a row, as a card on its own.
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 24, 8),
        textColor: onContainerColor,
        // A given title leads, a weight above its detail.
        titleTextStyle: title == null
            ? null
            : titleStyle?.copyWith(fontWeight: FontWeight.w600),
        leading: ListAvatar(
          icon: icon,
          backgroundColor: iconBackgroundColor,
          iconColor: iconColor,
        ),
        title: Text(title ?? detail),
        subtitle: title == null ? null : Text(detail),
      ),
    );
  }
}
