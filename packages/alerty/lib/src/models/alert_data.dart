import 'package:alerty/src/enums/alert_type.dart';
import 'package:alerty/src/models/alert_message.dart';
import 'package:flutter/widgets.dart';

/// What an alert says, and what kind of alert it is.
class AlertData {
  /// The alert's title.
  final String title;

  /// The message, in plain text or HTML.
  final AlertMessage message;

  /// The icon to show.
  ///
  /// Note: `null` shows the type's own icon, if it has one.
  final IconData? icon;

  /// The kind of alert, which sets its default icon and colour.
  final AlertType alertType;

  AlertData._({
    required this.title,
    required this.message,
    required this.icon,
    required this.alertType,
  });

  /// Tells the user something, needing nothing from them.
  factory AlertData.info({
    required String title,
    required AlertMessage message,
    IconData? icon,
  }) {
    return AlertData._(
      alertType: .INFO,
      title: title,
      message: message,
      icon: icon,
    );
  }

  /// Tells the user something worked.
  factory AlertData.success({
    required String title,
    required AlertMessage message,
    IconData? icon,
  }) {
    return AlertData._(
      alertType: .SUCCESS,
      title: title,
      message: message,
      icon: icon,
    );
  }

  /// Cautions the user, such as before something they may regret.
  factory AlertData.warning({
    required String title,
    required AlertMessage message,
    IconData? icon,
  }) {
    return AlertData._(
      alertType: .WARNING,
      title: title,
      message: message,
      icon: icon,
    );
  }

  /// Tells the user something failed.
  factory AlertData.error({
    required String title,
    required AlertMessage message,
    IconData? icon,
  }) {
    return AlertData._(
      alertType: .ERROR,
      title: title,
      message: message,
      icon: icon,
    );
  }

  /// Asks the user to choose.
  factory AlertData.prompt({
    required String title,
    required AlertMessage message,
    IconData? icon,
  }) {
    return AlertData._(
      alertType: .PROMPT,
      title: title,
      message: message,

      icon: icon,
    );
  }

  /// Asks before something that can't be undone, such as deleting or
  /// replacing.
  ///
  /// Note: Give `icon` to say what's undone, such as a delete icon; without
  /// one, it shows a caution icon.
  factory AlertData.destructive({
    required String title,
    required AlertMessage message,
    IconData? icon,
  }) {
    return AlertData._(
      alertType: .DESTRUCTIVE,
      title: title,
      message: message,
      icon: icon,
    );
  }
}
