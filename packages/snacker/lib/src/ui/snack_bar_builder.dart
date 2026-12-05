import 'package:flutter/material.dart';
import 'package:snacker/src/enums/snack_type.dart';
import 'package:snacker/src/models/snack_data.dart';

/// Builds the [SnackBar] UI for a given [SnackData].
///
/// This separates the *appearance* of a snack from the *presentation* logic
/// (handled by a presenter such as `RouterNavigatorSnacker`). Subclass and
/// override any of the hook methods to customize the look.
abstract class SnackBarBuilder {
  const SnackBarBuilder();

  /// Build the root [SnackBar] instance.
  ///
  /// Override this method if you want to customize the entire snack UI.
  /// But in case you want to customize only the components, you can do so
  /// by overriding any of the hook methods (e.g., [buildSnackContent],
  /// [getSnackBarBackgroundColor] etc.).
  SnackBar buildSnackBar(SnackData data) {
    return SnackBar(
      duration: data.duration,
      backgroundColor: getSnackBarBackgroundColor(data.snackType),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      action: buildSnackAction(data),
      content: Row(
        children: [
          buildSnackIcon(data),
          const SizedBox(width: 12),
          Expanded(child: buildSnackContent(data)),
        ],
      ),
    );
  }

  /// Build the button at the snack's end, in white; `null` when the snack
  /// has no action.
  SnackBarAction? buildSnackAction(SnackData data) {
    final action = data.action;
    if (action == null) {
      return null;
    }

    return SnackBarAction(
      label: action.label,
      textColor: Colors.white,
      onPressed: action.onPressed,
    );
  }

  /// Build the icon before the message: a filled one for the snack's
  /// type, in white, a little larger than the usual 24.
  Icon buildSnackIcon(SnackData data) {
    return Icon(
      switch (data.snackType) {
        .INFO => Icons.info,
        .SUCCESS => Icons.check_circle,
        .WARNING => Icons.warning,
        .ERROR => Icons.error,
      },
      size: 28,
      color: Colors.white,
    );
  }

  /// Build the snack content (body) widget: the title, and the description
  /// under it, if any.
  Widget buildSnackContent(SnackData data) {
    final description = data.description;
    return Column(
      spacing: 4,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildSnackTitle(data),
        if (description != null) buildSnackDescription(data, description),
      ],
    );
  }

  /// Build the title: one line, in white, in the theme's title text, a
  /// size above the description, cut off with an ellipsis if longer.
  Widget buildSnackTitle(SnackData data) {
    return Builder(
      builder: (context) => Text(
        data.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: data.textAlignment,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(color: Colors.white),
      ),
    );
  }

  /// Build the [description] under the title, in white, over as many lines
  /// as it needs.
  Text buildSnackDescription(SnackData data, String description) {
    return Text(
      description,
      textAlign: data.textAlignment,
      style: const TextStyle(color: Colors.white),
    );
  }

  /// Get the background color of the snack.
  Color getSnackBarBackgroundColor(SnackType type) {
    switch (type) {
      case SnackType.INFO:
        return const Color(0xFF2196F3);
      case SnackType.SUCCESS:
        return const Color(0xFF4CAF50);
      case SnackType.WARNING:
        return const Color(0xFFFF9800);
      case SnackType.ERROR:
        return const Color(0xFFF44336);
    }
  }
}
