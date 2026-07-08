import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Shared, stateless helpers (navigation, date formatting) available to every
/// feature. Toast helpers live in `common_files/widgets/common_widgets.dart`.
class CommonUtilities {
  /// Current date formatted as the backend expects.
  static String getCurrentDate() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  /// Push [destination] with a right-to-left slide, keeping the back stack.
  static void navigateWithSlideAndPush(
    BuildContext context, {
    required Widget destination,
  }) {
    Navigator.push(context, _slideRoute(destination));
  }

  /// Replace the whole stack with [destination] using a slide transition.
  static void navigateWithSlideAndRemove(
    BuildContext context, {
    required Widget destination,
  }) {
    Navigator.pushAndRemoveUntil(
      context,
      _slideRoute(destination),
      (route) => false,
    );
  }

  static PageRouteBuilder _slideRoute(Widget destination) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => destination,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
        final tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }
}
