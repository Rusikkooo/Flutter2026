import 'package:flutter/material.dart';

/// `showDialog` without the new multi-window branch.
///
/// Flutter 3.47.9's `showDialog` goes through `showRawDialog`, which also
/// references the experimental macOS window code (`_window_macos.dart`).
/// The AOT compiler crashes on it ("Class with illegal cid ... _Rect"), so
/// `flutter build macos --release` fails. Pushing a [DialogRoute] directly
/// shows the same Material dialog (barrier, themes, Esc/back to close) and
/// keeps that code out of the release build.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push<T>(
    DialogRoute<T>(
      context: context,
      builder: builder,
      barrierColor:
          Theme.of(context).dialogTheme.barrierColor ?? Colors.black54,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
    ),
  );
}
