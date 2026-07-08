import 'package:flutter/material.dart';
import 'package:appare/common_files/colors/app_colors.dart';
import 'package:appare/common_files/strings/app_strings.dart';

/// Central application configuration. Mirrors the reference project's build
/// config registry; with a single flavour it simply exposes the app name and
/// theme used to bootstrap [MaterialApp].
class AppConfig {
  static String appName = AppStrings.appName;
  static ThemeData theme = AppTheme.themeData;

  static void load([String flavor = 'default']) {
    switch (flavor) {
      case 'default':
      default:
        appName = AppStrings.appName;
        theme = AppTheme.themeData;
        break;
    }
  }
}
