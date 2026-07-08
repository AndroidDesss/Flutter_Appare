import 'package:flutter/material.dart';
import 'package:appare/common_files/colors/app_colors.dart';

/// Global overlay loader shared across features. Reference-counted so nested
/// show/hide calls behave correctly.
class CustomLoader {
  static OverlayEntry? _overlayEntry;
  static int _loaderCount = 0;

  static void showLoader(BuildContext context) {
    if (_loaderCount == 0) {
      final overlay = Overlay.of(context);
      _overlayEntry = OverlayEntry(
        builder: (context) => Stack(
          children: [
            const ModalBarrier(color: Colors.black38, dismissible: false),
            const Center(
              child: CircularProgressIndicator(color: AppColors.goldish),
            ),
          ],
        ),
      );
      overlay.insert(_overlayEntry!);
    }
    _loaderCount++;
  }

  static void hideLoader() {
    _loaderCount--;
    if (_loaderCount <= 0) {
      _loaderCount = 0;
      _overlayEntry?.remove();
      _overlayEntry = null;
    }
  }
}
