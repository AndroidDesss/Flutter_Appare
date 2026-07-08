import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:appare/build_config_utils/app_config.dart';
import 'package:appare/build_config_utils/shared_pref.dart';
import 'package:appare/authentication/view_model/auth_view_model.dart';
import 'package:appare/inventory/view_model/inventory_view_model.dart';
import 'package:appare/fridge/view_model/fridge_view_model.dart';
import 'package:appare/profile/view_model/profile_view_model.dart';
import 'package:appare/categories/view_model/catalog_view_model.dart';
import 'package:appare/authentication/view/dynamic_login_screen.dart';
import 'package:appare/home/view/dynamic_main_screen.dart';
import 'package:appare/intro/view/dynamic_sliding_splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.load();
  await SharedPrefsHelper.init();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init skipped: $e');
  }
  final startScreen = await _resolveStartScreen();

  runApp(AppareApp(home: startScreen));
}

/// Restores any saved session and routes to Main / Onboarding / Login.
Future<Widget> _resolveStartScreen() async {
  final isFirstRun = SharedPrefsHelper.getBool('isFirstRun') ?? true;
  final loggedIn = await AuthViewModel().restoreSession();

  if (loggedIn) {
    return const DynamicMainScreen();
  }
  if (isFirstRun) {
    await SharedPrefsHelper.setBool('isFirstRun', false);
    return const DynamicSlidingSplashScreen();
  }
  return const DynamicLoginScreen();
}

class AppareApp extends StatelessWidget {
  final Widget home;
  const AppareApp({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => InventoryViewModel()),
        ChangeNotifierProvider(create: (_) => FridgeViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => CatalogViewModel()),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppConfig.theme,
        home: home,
        builder: (context, child) => ToastificationWrapper(
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
