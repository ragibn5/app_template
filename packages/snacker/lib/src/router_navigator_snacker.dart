import 'package:flutter/material.dart';
import 'package:snacker/src/snacker.dart';
import 'package:snacker/src/ui/default_snack_bar_builder.dart';

/// A [Snacker] shown by the scaffold messenger above the navigator behind
/// [_navigatorKey], such as the one `MaterialApp` makes for the app.
class RouterNavigatorSnacker extends Snacker {
  final GlobalKey<NavigatorState> _navigatorKey;

  const RouterNavigatorSnacker(
    this._navigatorKey, {
    super.snackBarBuilder = const DefaultSnackBarBuilder(),
  });

  @override
  BuildContext getCurrentContext() {
    final context = _navigatorKey.currentContext;
    if (context == null) {
      throw StateError(
        'Invalid navigator state, '
        'make sure you are using the same navigator key in your app.',
      );
    }

    return context;
  }
}
