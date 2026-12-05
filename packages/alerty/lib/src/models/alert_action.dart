sealed class AlertAction<T> {
  final String title;

  /// Whether the action can't be undone, such as deleting; drawn in the
  /// error colour.
  final bool isDestructive;

  AlertAction({required this.title, this.isDestructive = false});
}

class CloseAction<T> extends AlertAction<T> {
  final T? closingValue;

  CloseAction({required super.title, this.closingValue, super.isDestructive});
}

class PromptAction<T> extends AlertAction<T> {
  final T Function() onTap;

  PromptAction({
    required super.title,
    required this.onTap,
    super.isDestructive,
  });
}
