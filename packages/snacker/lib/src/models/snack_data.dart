import 'package:flutter/widgets.dart';
import 'package:snacker/src/enums/snack_type.dart';
import 'package:snacker/src/models/snack_action.dart';

/// What a snack says, and what kind of snack it is.
class SnackData {
  /// The snack's title.
  ///
  /// Note: It's shown on one line, cut off with an ellipsis if longer.
  final String title;

  /// More about the snack, under the title; `null` for the title alone.
  ///
  /// Note: It wraps over as many lines as it needs.
  final String? description;

  /// How long the snack is shown.
  ///
  /// Note: 4 seconds unless a factory is given another, as Flutter's own
  /// snack bars.
  final Duration duration;

  /// The kind of snack, which sets its icon and colour.
  final SnackType snackType;

  /// How the title and description are aligned.
  final TextAlign textAlignment;

  /// A button at the snack's end; `null` for none.
  final SnackAction? action;

  SnackData._({
    required this.title,
    required this.description,
    required this.duration,
    required this.snackType,
    required this.textAlignment,
    required this.action,
  });

  /// Tells the user something.
  factory SnackData.info({
    required String title,
    String? description,
    Duration duration = const Duration(seconds: 4),
    TextAlign textAlignment = TextAlign.start,
    SnackAction? action,
  }) {
    return SnackData._(
      title: title,
      description: description,
      duration: duration,
      snackType: .INFO,
      textAlignment: textAlignment,
      action: action,
    );
  }

  /// Tells the user something worked.
  factory SnackData.success({
    required String title,
    String? description,
    Duration duration = const Duration(seconds: 4),
    TextAlign textAlignment = TextAlign.start,
    SnackAction? action,
  }) {
    return SnackData._(
      title: title,
      description: description,
      duration: duration,
      snackType: .SUCCESS,
      textAlignment: textAlignment,
      action: action,
    );
  }

  /// Cautions the user.
  factory SnackData.warning({
    required String title,
    String? description,
    Duration duration = const Duration(seconds: 4),
    TextAlign textAlignment = TextAlign.start,
    SnackAction? action,
  }) {
    return SnackData._(
      title: title,
      description: description,
      duration: duration,
      snackType: .WARNING,
      textAlignment: textAlignment,
      action: action,
    );
  }

  /// Tells the user something failed.
  factory SnackData.error({
    required String title,
    String? description,
    Duration duration = const Duration(seconds: 4),
    TextAlign textAlignment = TextAlign.start,
    SnackAction? action,
  }) {
    return SnackData._(
      title: title,
      description: description,
      duration: duration,
      snackType: .ERROR,
      textAlignment: textAlignment,
      action: action,
    );
  }
}
