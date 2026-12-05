import 'package:alerty/src/models/alert_action.dart';
import 'package:alerty/src/models/alert_data.dart';
import 'package:alerty/src/models/alert_message.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

/// Shows the app's alert dialogs, built from [AlertData], on top of the
/// context a subclass provides.
abstract class Alerty {
  const Alerty();

  /// Shows a text alert.
  ///
  /// Customize the appearance by overriding any of the `build*`
  /// methods (e.g., [buildAlertDialog], [buildAlertTitle] etc.).
  ///
  /// Parameters:
  /// - [dismissWhen]: closes the alert when it completes, if it's still
  ///   open, as if dismissed without an action; such as when what it asks
  ///   about is no longer open.
  Future<T?> showTextAlert<T>(
    AlertData alertData,
    List<AlertAction<T>> actions, {
    Future<void>? dismissWhen,
  }) {
    Route<T>? shownRoute;
    final result = showDialog<T>(
      context: getCurrentContext(),
      builder: (context) {
        shownRoute ??= ModalRoute.of(context) as Route<T>?;
        return buildAlertDialog(
          alertData,
          actions
              .map(
                (e) => buildActionButton(
                  e.title,
                  _handleAction(context, e),
                  isDestructive: e.isDestructive,
                ),
              )
              .toList(),
        );
      },
    );
    dismissWhen?.then((_) {
      final route = shownRoute;
      if (route != null && route.isActive) {
        route.navigator?.removeRoute(route);
      }
    });
    return result;
  }

  /// Provides the current context.
  ///
  /// This is used as the context on top of
  /// which our dialog is shown, or destroyed.
  @visibleForOverriding
  BuildContext getCurrentContext();

  /// Builds the root alert dialog widget.
  ///
  /// Params:
  /// - [alertData]: The data that you should use to build the dialog UI.
  /// - [actionButtons]: The corresponding action buttons for the actions
  ///   you provided with [showTextAlert]. Note that these buttons
  ///   automatically handles closing the dialog, and you don't need to,
  ///   or even shouldn't handle closing the dialog.
  ///
  /// Note:
  /// Override this method if you want to customize the entire dialog UI.
  /// But in case you want to customize only the components, you can do so
  /// by overriding any of the `build*` methods (e.g., [buildAlertDialog],
  /// [buildAlertTitle] etc.).
  @visibleForOverriding
  Widget buildAlertDialog(AlertData alertData, List<Widget> actionButtons) {
    return AlertDialog(
      title: buildAlertTitle(alertData),
      icon: buildAlertIcon(alertData),
      content: buildAlertContent(alertData),
      actionsPadding: getActionsPadding(),
      actions: actionButtons,
    );
  }

  /// Build the alert title widget.
  @visibleForOverriding
  Widget? buildAlertTitle(AlertData alertData) {
    return Text(alertData.title);
  }

  /// Build the alert icon widget: [AlertData.icon] if given, otherwise the
  /// type's own, only where it tells the user something: a caution icon for
  /// warnings and destructive alerts, as it can't know what's destroyed, and
  /// an error icon for errors; info, successes and prompts have none, as
  /// Material keeps a dialog's icon for what needs the user's attention.
  ///
  /// Note:
  /// Errors and destructive alerts draw it in the error colour, the others,
  /// warnings too, in the dialog's own; at 32, a little larger than Material's
  /// 24, so it reads at the top of the dialog.
  @visibleForOverriding
  Widget? buildAlertIcon(AlertData alertData) {
    final icon =
        alertData.icon ??
        switch (alertData.alertType) {
          .INFO || .SUCCESS || .PROMPT => null,
          .WARNING || .DESTRUCTIVE => Icons.warning_amber,
          .ERROR => Icons.error_outline,
        };
    if (icon == null) {
      return null;
    }

    final isAlarming = switch (alertData.alertType) {
      .ERROR || .DESTRUCTIVE => true,
      .INFO || .SUCCESS || .WARNING || .PROMPT => false,
    };
    return Builder(
      builder: (context) => Icon(
        icon,
        size: 32,
        color: isAlarming ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  /// Build the alert content (body) widget: the message as plain text, or,
  /// if it's HTML, as text styled by its tags on the dialog's own text style.
  ///
  /// Note: The HTML is static text: nothing in it can be tapped or loaded.
  @visibleForOverriding
  Widget? buildAlertContent(AlertData alertData) {
    return SingleChildScrollView(
      child: switch (alertData.message) {
        PlainAlertMessage(:final text) => Text(text),
        HtmlAlertMessage(:final html) => HtmlWidget(html),
      },
    );
  }

  /// Build a single action button widget; in the error colour when
  /// [isDestructive].
  ///
  /// Note: [onTap] already handles dialog dismissal —
  /// do not pop the dialog again inside it.
  @visibleForOverriding
  Widget buildActionButton(
    String title,
    void Function() onTap, {
    bool isDestructive = false,
  }) {
    return Builder(
      builder: (context) => TextButton(
        onPressed: onTap,
        style: isDestructive
            ? TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              )
            : null,
        child: Text(title),
      ),
    );
  }

  /// The padding around the action buttons row; `null` for Material's own.
  @visibleForOverriding
  EdgeInsetsGeometry? getActionsPadding() => null;

  void Function() _handleAction<T>(
    BuildContext context,
    AlertAction<T> action,
  ) {
    switch (action) {
      case CloseAction():
        return () => _tryPop(context, action.closingValue);
      case PromptAction():
        return () => _tryPop(context, action.onTap());
    }
  }

  void _tryPop<T>(BuildContext context, T data) {
    final capPop = Navigator.canPop(context);
    if (!capPop) {
      throw StateError(
        'Could not pop the alert due to invalid navigator state, '
        'make sure you are using the same navigator key in your app.',
      );
    }

    Navigator.pop(context, data);
  }
}
