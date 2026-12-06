import 'package:flutter/material.dart';

/// A page for one step or one state: an icon, a title, a description, what
/// the page shows, if anything, and an action at the bottom, if any.
///
/// Note:
/// - Without [content], the icon, title and description sit in the middle of
///   the space above the action. With it, they sit at the top, and the
///   content under them scrolls when it's too tall.
/// - The icon is in the primary colour unless [iconColor] is given.
class StepLayout extends StatelessWidget {
  final IconData icon;

  /// The icon's colour; `null` for the primary colour.
  final Color? iconColor;

  final String title;
  final String description;

  /// What the page shows under its description, such as a list.
  final Widget? content;

  /// The action's label; `null` shows no action.
  final String? actionLabel;

  /// Called when the action is tapped; `null` disables it.
  final VoidCallback? onAction;

  const StepLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.iconColor,
    this.content,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final content = this.content;
    final actionLabel = this.actionLabel;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Expanded(
                child: content == null
                    ? Column(
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .stretch,
                        children: _buildHeader(context),
                      )
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: .stretch,
                          children: [
                            const SizedBox(height: 32),
                            ..._buildHeader(context),
                            const SizedBox(height: 32),
                            content,
                          ],
                        ),
                      ),
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: onAction, child: Text(actionLabel)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return [
      Icon(icon, size: 64, color: iconColor ?? theme.colorScheme.primary),
      const SizedBox(height: 24),
      Text(title, style: theme.textTheme.headlineSmall, textAlign: .center),
      const SizedBox(height: 8),
      Text(
        description,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        textAlign: .center,
      ),
    ];
  }
}
