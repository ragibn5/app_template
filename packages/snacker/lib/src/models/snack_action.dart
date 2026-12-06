import 'package:flutter/foundation.dart';

/// A button at a snack's end, such as Undo.
class SnackAction {
  final String label;

  /// Called when the button is tapped; the snack then closes.
  final VoidCallback onPressed;

  const SnackAction({required this.label, required this.onPressed});
}
